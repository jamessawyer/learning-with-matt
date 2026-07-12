# 学习记录：第 7 课 — 复杂场景设计

**日期：** 2026-06-27
**状态：** ✅ 通过（79 分）
**备注：** ⚠️ 难度较大，计划后续复习

## 学习内容

四种企业级复杂场景的设计模式：树形结构（邻接表/路径枚举/闭包表）、状态机（代码层 vs 数据库驱动）、软删除（deleted_at）、多租户（共享表 + tenant_id）。

## 练习成绩

| 练习 | 主题 | 得分 | 关键问题 |
|------|------|:--:|------|
| 1 | 评论树形结构 | 90 | CTE 列名写错（comment→content），起点条件和表名复制粘贴后遗症 |
| 2 | 项目状态机 | 87 | 漏了转移规则 (2,4)，多写了 (3,4) — 读图错误 |
| 3 | task 表 SaaS 化 | 60 | 新索引没做（不理解题意）、deleted_at 拼错为 deketed_at |

## 纠正的知识点

1. **树形方案选择** — 邻接表覆盖 80% 场景，不要过度设计
   - 层级 ≤ 3 + 不常移动 → 邻接表就够了
   - 需要频繁查子树 + 频繁移动 → 才上闭包表

2. **状态转移规则** — 从同一节点分叉出去的路径是并列的，不是链
   - 错误理解：进行中→已暂停→已完成
   - 正确理解：进行中→已暂停（可恢复）、进行中→已完成（不可逆）
   - 正确转移：(1,2)(2,3)(2,4)(3,2)(4,5)

3. **多租户改造后原索引全部要重建** — 因为旧索引第一列不是 tenant_id
   - 加 tenant_id 不是"额外加一列"就完事，是"所有索引重建"
   - tenant_id 放第一列是因安全性（防跨租户），不只因选择性

4. **deleted_at 拼写** — 来自 delete + ed，不是 deketed

## 保留的设计方案

### 评论树（邻接表）
```sql
ALTER TABLE task_comment
  ADD COLUMN parent_id BIGINT DEFAULT NULL,
  ADD KEY idx_parent_id (parent_id);

-- 查询：递归 CTE
WITH RECURSIVE comment_tree AS (
    SELECT id, content, user_id, parent_id, created_at, 0 AS depth
    FROM task_comment
    WHERE task_id = ? AND parent_id IS NULL
    UNION ALL
    SELECT tc.id, tc.content, tc.user_id, tc.parent_id, tc.created_at, ct.depth + 1
    FROM task_comment tc
    JOIN comment_tree ct ON tc.parent_id = ct.id
)
SELECT * FROM comment_tree
ORDER BY depth, created_at;
```

### 项目状态机（代码层）
```sql
ALTER TABLE project 
MODIFY COLUMN status TINYINT NOT NULL DEFAULT 1 
COMMENT '项目状态：1-规划中 2-进行中 3-已暂停 4-已完成 5-已关闭';

-- 合法转移：(1,2)(2,3)(2,4)(3,2)(4,5)
```

### task 表 SaaS 化改造

```sql
-- 加列
ALTER TABLE task 
  ADD COLUMN tenant_id BIGINT NOT NULL COMMENT '租户ID' AFTER id,
  ADD COLUMN deleted_at DATETIME DEFAULT NULL COMMENT '删除时间';

-- 删旧索引
ALTER TABLE task 
  DROP KEY idx_project_status,
  DROP KEY idx_project_id,
  DROP KEY idx_creator_id,
  DROP KEY idx_assignee_id;

-- 重建索引：tenant_id + deleted_at 在前
ALTER TABLE task ADD KEY idx_t_del_proj_status_pri (tenant_id, deleted_at, project_id, status, priority);
ALTER TABLE task ADD KEY idx_t_del_assignee_status_dl (tenant_id, deleted_at, assignee_id, status, deadline);
ALTER TABLE task ADD KEY idx_t_del_creator_created (tenant_id, deleted_at, creator_id, created_at);
ALTER TABLE task ADD KEY idx_t_del_status_created (tenant_id, deleted_at, status, created_at);

-- 唯一约束改造
ALTER TABLE user DROP KEY uk_username;
ALTER TABLE user ADD UNIQUE KEY uk_tenant_username (tenant_id, username);
```

## 教师评语

四种复杂场景的核心决策框架已建立。树形和状态机掌握较好，多租户+软删除的索引改造是薄弱点——这本质上是第 6 课（索引）和第 7 课（场景）的交叉应用，需要同时理解"最左前缀"和"tenant_id 安全隔离"才能做对。建议复习时重点关注：加 tenant_id 后，索引如何"平移重建"。

## 复习计划

- [ ] 重新理解多租户改造后索引重建的全流程（第 6 课 + 第 7 课交叉）
- [ ] 练习：给 user 表也做同样的 SaaS 化改造（加 tenant_id、deleted_at，重建索引和唯一约束）
- [ ] 练习：给 project 表做 SaaS 化改造
