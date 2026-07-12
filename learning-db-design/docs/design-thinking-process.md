# 综合实战：我的完整思考过程

> 这不是一份参考答案，而是模拟一位资深后端在拿到产品需求后的真实思考路径。

---

## 第一步：通读需求，识别实体（5 分钟）

我拿到需求文档后的第一步是**圈名词**——所有名词都是潜在的实体候选。

### 圈出来的名词：

```
企业任务管理系统、部门、员工、项目、任务、标签、
任务日志、评论、@提醒、点赞
```

### 快速筛掉不是实体的：

| 名词 | 判断 | 理由 |
|------|------|------|
| 企业任务管理系统 | ❌ 系统名 | 不是数据实体 |
| 员工 | ✅ 实体 | = user 表，独立的"人" |
| 部门 | ✅ 实体 | 独立存在，有自己的属性 |
| 项目 | ✅ 实体 | 核心业务对象 |
| 任务 | ✅ 实体 | 核心业务对象 |
| 标签 | ✅ 实体 | 可以被多任务共享 |
| 任务日志 | ✅ 实体 | 记录状态的变更历史 |
| 评论 | ✅ 实体 | 独立的内容 |
| @提醒 | ⚠️ 关系 | 评论@用户 → 多对多关系，中间表 |
| 点赞 | ⚠️ 关系 | 评论←→用户 → 多对多关系，中间表 |

> **核心思维：** 名词不都是实体。如果一个名词描述的是"两个实体之间的关联动作"（@、点赞、分配），它就是关系，不是实体。

### 实体清单（7 个）：

```
department、user、project、task、tag、task_log、task_comment
```

---

## 第二步：画关系图（10 分钟）

不急着写 SQL。先在脑子里（或纸上）把实体连起来。

### 思维方式：从"核心实体"出发，逐个问"它和谁有关系"

**以 user 为中心：**

```
user ←(N:1)→ department      "多个用户属于一个部门"
user ←(1:N)→ task_log         "一个用户可以操作多条日志"
user ←(1:N)→ task_comment     "一个用户可以发多条评论"
user ←(M:N)→ task             "一个用户参与多个任务，一个任务被多人参与"
                                 → 需要中间表 task_assignee
user ←(M:N)→ project          "一个用户参与多个项目"
                                 → 需要中间表 project_user
```

**停下来想：user 和 task 的关系是否只有一种？**

仔细看需求——任务有"创建人"和"负责人"。这是两种不同的关系：

```
user(创建人) ←(1:N)→ task     "一个用户创建多个任务" → task.creator_id
user(负责人) ←(1:N)→ task     "一个用户负责多个任务" → task.assignee_id
```

> **关键判断：** 同一个实体对之间可能存在多种关系，每种关系需要独立的字段表示。

**以 task 为中心：**

```
task ←(N:1)→ project         "多个任务属于一个项目" → task.project_id
task ←(1:N)→ task_log         "一个任务有多条日志"
task ←(1:N)→ task_comment     "一个任务有多条评论"
task ←(M:N)→ tag              "一个任务有多个标签，一个标签属于多个任务"
                                 → 中间表 task_tag
```

**以 comment 为中心：**

```
comment ←(M:N)→ user          "一条评论@多个用户，一个用户被多条评论@"
                                 → 中间表 comment_mention
comment ←(M:N)→ user          "一条评论被多个用户点赞，一个用户点赞多条评论"
                                 → 中间表 comment_like
```

> **又出现了同一对实体的两种关系！** comment-user 之间有"评论人"（task_comment.user_id）、"@提醒"（comment_mention）、"点赞"（comment_like）三种关系。

### 最终关系图：

```
department ──(1:N)──> user
department ──(1:N)──> project
user ──(M:N)──> project      [中间表 project_user]
user ──(1:N)──> task          [作为 creator]
user ──(1:N)──> task          [作为 assignee]
user ──(1:N)──> task_log      [作为 operator]
user ──(1:N)──> task_comment  [作为评论人]
user ──(M:N)──> comment       [@提醒, comment_mention]
user ──(M:N)──> comment       [点赞, comment_like]
project ──(1:N)──> task
task ──(1:N)──> task_log
task ──(1:N)──> task_comment
task ──(M:N)──> tag           [中间表 task_tag]
```

**共 10 张表：7 实体 + 3 中间表**

---

## 第三步：逐表设计字段（20 分钟）

### 3.1 department 表

**从需求推字段：**

需求说"部门有名称、编号、负责人"→ 三个业务字段。

```
id, name, serial_number, manager_id
```

**manager_id 的类型思考：**

部门一定有负责人吗？初创公司可能还没任命。所以：
- 如果业务允许"部门无负责人" → `DEFAULT NULL`
- 如果必须指定 → `NOT NULL`

我选 NULL——给业务留弹性。

**索引思考：**

- serial_number 是唯一的 → UNIQUE KEY
- manager_id 是外键 → 必须加索引
- name 不需要索引（除非有"按名称搜索"的需求）

### 3.2 user 表

**字段推导：**

```
需求说"登录" → username + password_hash
需求说"手机号、邮箱" → phone + email
需求说"属于部门" → department_id
需求说"有状态" → status
需求说"显示名称" → nickname
```

**命名决策（新手容易忽略）：**

| 我要存的 | 不能叫 | 应该叫 | 理由 |
|------|------|------|------|
| 登录账号 | name | username | name 太模糊，到底是真名还是账号？ |
| 显示名 | name | nickname | 和 username 区分开 |
| 密码 | password | password_hash | 自文档化：存的是哈希不是明文 |

**字段类型决策：**

```
email: VARCHAR(100) — RFC 规定最长 254，100 够用
password_hash: VARCHAR(255) — bcrypt 输出 60 字符，255 有余量
phone: VARCHAR(20) — 含国际区号和分隔符
status: TINYINT — 枚举值用数字，程序里定义常量
```

**为什么要存 email 和 phone 两个联系方式？**

这涉及到"登录方式"的设计。如果只允许用户名登录，email/phone 就是联系方式。如果允许邮箱登录，email 要加 UNIQUE KEY。

当前设计假设是后者——常见的做法。但如果产品需求没明确，**先不加 UNIQUE，等需求澄清。**

### 3.3 project 表

**字段推导：**

```
需求：名称、描述、开始日期、结束日期、所属部门、负责人、状态
```

**start_date/end_date 默认值陷阱：**

```sql
-- ❌ 错误思维
`start_date` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
-- "项目开始日期 = 记录创建时间"？这不是同一个概念！
```

> **判断原则：** 如果字段的值由用户行为决定，不要用 DEFAULT；如果字段的值等于"何时插入这条记录"（如 created_at），才用 DEFAULT CURRENT_TIMESTAMP。

**status 字段设计：**

我习惯给 status 配 COMMENT 时把枚举值写全：

```sql
`status` TINYINT NOT NULL DEFAULT 1 COMMENT '项目状态：1-进行中 2-已完成 3-已归档'
```

DEFAULT 1 意味着"新建项目默认进行中"——这符合直觉。

### 3.4 project_user（中间表）

**需求说"参与人的角色有：开发、测试、产品、设计"**

这个信息该放哪里？

❌ 放 user 表 → 一个人在不同项目可能不同角色
❌ 放 project 表 → 一个项目有多个参与人，没法存
✅ 放中间表 → 角色是"关联关系上的属性"

```sql
`role` TINYINT COMMENT '1-开发 2-测试 3-产品 4-设计'
```

> **设计原则：** 当一个属性不属于任何一方实体，而是描述"它们之间的关系"时，放在中间表。

**中间表需要 updated_at 吗？**

不需要。project_user 记录的是"某人在某项目中的角色"。要么存在，要么删除后重建，不存在"修改"这个操作。不加 updated_at。

**中间表需要 created_at 吗？**

需要。可能以后有"最近一个月加入项目的人员"这种查询。

### 3.5 task 表

**最核心的表，字段最多：**

```
标题、描述、优先级、状态、截止日期、
所属项目(project_id)、创建人(creator_id)、负责人(assignee_id)
```

**priority 的取值范围设计：**

需求说"P0/P1/P2/P3"。用 TINYINT：

```sql
`priority` TINYINT NOT NULL DEFAULT 1 COMMENT '优先级：0-P0 1-P1 2-P2 3-P3'
```

为什么 0 是 P0？因为 P0 最高优先级，直觉上数字最小 = 最重要。但这也看你用的排序方式——ORDER BY priority ASC 把 P0 排最前。

**deadline 可为 NULL：**

不是所有任务都有截止日期。

```sql
`deadline` DATETIME DEFAULT NULL COMMENT '截止日期，NULL表示无截止日期'
```

**assignee_id 该 NOT NULL 吗？**

新建任务可能还没分配负责人。这里有两个选择：
- `NOT NULL DEFAULT 0`（0 表示未分配） — 不推荐，0 不是合法外键
- `DEFAULT NULL` — 推荐，NULL 语义是"未分配"

我选 NULL。

**索引设计（重中之重）：**

task 表会有大量查询，索引不能随便加。

```
查"某项目下的所有任务"     → WHERE project_id = ?     → idx_project_id
查"我创建的任务"            → WHERE creator_id = ?     → idx_creator_id
查"分配给我的任务"          → WHERE assignee_id = ?    → idx_assignee_id
查"某个项目+某个状态"       → WHERE project_id + status → 联合索引？
```

第四个是否建联合索引取决于数据量和查询频率。当前阶段先不加——**不要过早优化。**

> **索引原则：** 先覆盖所有单列外键，联合索引等上线后有慢查询数据再补。

### 3.6 tag 表

最简单的一张表：id + name + 时间戳。

```sql
`name` VARCHAR(50) NOT NULL
UNIQUE KEY uk_name (name)  -- 标签名全局唯一
```

### 3.7 task_tag（中间表）

标准的多对多中间表。两个外键 + 联合唯一索引 + 反向索引。

**这里不留坑：**

```sql
UNIQUE KEY uk_task_tag (task_id, tag_id),  -- 防止同一个任务重复打同一个标签
KEY idx_tag_id (tag_id)                    -- 查询"打了某标签的所有任务"
```

**不加 updated_at** — 标签关联要么存在要么删除，不存在修改。

### 3.8 task_log

**字段推导：**

日志需要记录"谁、对哪个任务、做了什么操作"（需求里主要是状态变更）。

```sql
operator_id   — 谁操作的
task_id       — 操作哪个任务
task_start_status — 变更前的状态
task_end_status   — 变更后的状态
```

**两个状态字段的设计思考：**

为什么存两个状态而不是只存"新状态"？

> 如果只存新状态，要还原"从什么变到什么"需要查前一条日志。存 start+end 让每条日志自包含。

**日志需要 updated_at 吗？**

**不需要。** 日志是 append-only——创建后永不修改。加了 updated_at 反而误导维护者以为日志会被修改。

> **判断原则：** 如果一条记录创建后永远不会被 UPDATE，就不要加 updated_at。它不报错，但它说了谎。

### 3.9 task_comment

**字段推导：**

```
content    — 内容
user_id    — 谁发的
task_id    — 属于哪个任务
```

**comment 需要 updated_at 吗？**

可能需要。评论是否允许编辑？如果允许 → 需要 updated_at。如果不允许 → 不需要。

我先加上，因为多数系统允许编辑评论。

### 3.10 comment_mention 和 comment_like

两张表结构几乎一样：

```sql
comment_id + user_id + UNIQUE(comment_id, user_id) + KEY(user_id)
```

它们都属于"多对多关系"的中间表。

---

## 第四步：自检清单（5 分钟）

写完所有表后，我会逐表过一遍：

### 语法检查

```
□ 每个 CREATE TABLE 最后没有多余逗号
□ 每个 KEY/UNIQUE KEY 之间有逗号
□ 所有引用到的列名都存在
```

### 字段检查

```
□ 每张表有 id（主键）
□ 所有业务字段有 COMMENT
□ 列名和 COMMENT 一致（复制粘贴后改了吗？）
□ VARCHAR 长度合理（不是全部 255）
□ 定长用 CHAR，变长用 VARCHAR
```

### 关系检查

```
□ 所有外键字段加了索引
□ 所有多对多有中间表
□ 中间表有联合唯一索引（防重复）
□ 中间表有反向索引（加速反向查询）
```

### 需求对照

```
□ 回到需求文档，逐条确认没有遗漏
□ "评论可以@多人" → 有 comment_mention 表
□ "评论可以有标签" → 没有！需求没提，不加！（YAGNI）
```

---

## 第五步：我可能会和你设计不一样的地方

回顾你的最终版本，以下几个点可能值得讨论：

### 1. 我会给 comment_mention 和 comment_like 加 created_at

虽然逻辑上不需要，但实际运维中排查问题时（"这个 @ 什么时候发的？""这个人什么时候点的赞？"），created_at 会很有用。

### 2. 我会给 task 表加一个 idx_project_status

```
KEY idx_project_status (project_id, status)
```

这是看板视图最常用的查询——"某项目下所有待处理的任务"。

### 3. project_user 的 role 我会考虑用 VARCHAR

```sql
`role` VARCHAR(20) NOT NULL COMMENT '角色：developer, tester, product, designer'
```

而不是 TINYINT。原因：角色类型未来可能扩展（运维、运营、外部顾问），用字符串更灵活，且角色数量极少（<10 种），ENUM 或字符串的性能差异可忽略。

但这不是对错问题——TINYINT 在程序中定义常量也是一种常见做法。关键是**团队统一。**

### 4. 你删掉的 project.status 其实该保留

项目有生命周期（进行中→已完成→已归档），这是一个独立的状态维度，和"每个任务有 status"不冲突。

---

## 总结：资深设计者的思维习惯

| 新手 | 资深 |
|------|------|
| 看到需求直接写 SQL | 先画实体关系图 |
| 列名随意起（name, status） | 列名自文档化（username, task_status） |
| 所有表都加 updated_at | 判断记录是否会被修改 |
| 外键不加索引 | 外键必加索引，联合索引等数据说话 |
| 复制粘贴不改注释 | 写完一张表检查注释一致性 |
| VARCHAR 全部 255 | 按实际语义选长度和类型（CHAR/TEXT/TINYINT） |

数据库设计不是一次写对的——是反复质疑自己、反复对照需求、反复检查细节的过程。你在第 5 课的三次迭代，其实就是这个真实过程的缩影。
