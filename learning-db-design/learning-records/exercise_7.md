## 习题1

```sql
CREATE TABLE `task_comment` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT  COMMENT '评论ID',
    `content`      TEXT              COMMENT '评论内容',
    `user_id`    BIGINT NOT NULL   COMMENT '评论人id，关联用户表',
    `task_id`            BIGINT  NOT NULL COMMENT '评论所属任务id（关联task表）',
    `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY idx_user_id (user_id),
    KEY idx_task_id (task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='任务评论表';
```

1. 使用邻接表
2. ALTER TABLE task_comment
  ADD COLUMN parent_id BIGINT DEFAULT NULL,
  ADD KEY idx_parent_id (parent_id);
3.

```sql
WITH RECURSIVE comment_tree AS (
    -- 起点
    SELECT id, content, user_id, parent_id, created_at, 0 AS depth
    FROM task_comment
    WHERE task_id = ? AND parent_id IS NULL

    UNION ALL

    -- 递归：找子节点
    SELECT tc.id, tc.content, tc.user_id, tc.parent_id, tc.created_at, ct.depth + 1
    FROM task_comment tc
    JOIN comment_tree ct ON d.parent_id = ct.id
)
SELECT * FROM comment_tree;
ORDER BY depth, created_at
```



## 习题2

```sql
CREATE TABLE `project` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT  COMMENT '项目ID',
    `name`      VARCHAR(255)  NOT NULL                 COMMENT '项目名称',
    `description`      TEXT              COMMENT '项目描述',
    `start_date`         DATETIME          NOT NULL COMMENT '项目开始日期',
    `end_date`         DATETIME          NOT NULL  COMMENT '项目结束日期',
    `status`      TINYINT  NOT NULL   DEFAULT 1 COMMENT '项目状态：1-进行中 2-已完成 3-已关闭',
    `department_id`  BIGINT NOT NULL COMMENT '项目所属部门id，关联department表',
    `manager_id`  BIGINT NOT NULL COMMENT '项目负责人id，关联user表',
    `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_name` (`name`),
    KEY idx_department_id (department_id),
    KEY idx_manager_id (manager_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='项目表';
```

1. ALTER TABLE `project` 
MODIFY COLUMN `status` TINYINT NOT NULL DEFAULT 1 COMMENT '项目状态：1-规划中 2-进行中 3-已暂停 4-已完成 5-已关闭';
2. 使用 '代码层状态机'，流转规则比较简单，规则写在代码里，清晰、可测试、可版本控制
3. 状态转移逻辑： (1, 2)规划中→进行中, (2, 3)进行中→已暂停, (4, 5)已完成→已关闭, (3, 2)已暂停→进行中, (2, 4)进行中→已完成


## 习题3

旧的 `task` 表
```sql
CREATE TABLE `task` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT  COMMENT '任务ID',
    `title`      VARCHAR(255)  NOT NULL                 COMMENT '任务标题',
    `description`      TEXT              COMMENT '详细描述',
    `priority`        TINYINT      NOT NULL DEFAULT 1       COMMENT '优先级：0-P0 1-p1 2-p2 3-p3',
    `status`        TINYINT      NOT NULL DEFAULT 1       COMMENT '任务状态 1-待处理 2-进行中 3-已完成 4-已关闭',
    `deadline`    DATETIME   COMMENT '任务截止日期',
    `project_id`    BIGINT NOT NULL   COMMENT '项目id',
    `creator_id`    BIGINT NOT NULL   COMMENT '创建人id',
    `assignee_id`    BIGINT NOT NULL   COMMENT '负责人id',
    `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY idx_project_status (project_id, status)
    KEY idx_project_id (project_id),
    KEY idx_creator_id (creator_id),
    KEY idx_assignee_id (assignee_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='任务表';
```

1. 添加新的数据列
```sql
ALTER TABLE task 
  ADD COLUMN tenant_id BIGINT NOT NULL COMMENT '租户ID' AFTER id,
  ADD COLUMN deleted_at DATETIME DEFAULT NULL COMMENT '删除时间';
```

2. 新的索引设计: 不清楚
```sql
-- Q1: 项目看板
KEY idx_tenant_del_project_status_pri (tenant_id, deleted_at, project_id, status, priority)

-- Q2: 我的任务
KEY idx_tenant_del_assignee_status_deadline (tenant_id, deleted_at, assignee_id, status, deadline)

-- Q3: 我创建的
KEY idx_tenant_del_creator_created (tenant_id, deleted_at, creator_id, created_at)

-- Q4: 跨项目搜索
KEY idx_tenant_del_status_created (tenant_id, deleted_at, status, created_at)

-- 并且要删掉旧索引，否则 8 个索引在 INSERT 时维护成本翻倍
ALTER TABLE task 
  DROP KEY idx_project_status,
  DROP KEY idx_project_id,
  DROP KEY idx_creator_id,
  DROP KEY idx_assignee_id;
```

3. tenant_id 和 deleted_at 哪个索引优先需要根据谁的选择性更高，如果一个租户内已删除的远少于未删除的，则tanant_id 放前面；如果租户很少但每个租户数据量极大，则将 deleted_at 放前面

4. 使用 tenant_username 多个字段建立唯一约束
```sql

-- 1. 删掉旧的单列唯一约束
ALTER TABLE user DROP KEY uk_username;

-- 2. 重建：租户内唯一
ALTER TABLE user ADD UNIQUE KEY uk_tenant_username (tenant_id, username);

```