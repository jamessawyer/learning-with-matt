CREATE TABLE `department` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '部门ID',
    `name` VARCHAR(50) NOT NULL COMMENT '部门名称',
    `serial_number` CHAR(4) NOT NULL COMMENT '部门唯一编号',
    `manager_id` BIGINT NOT NULL COMMENT '部门负责人id',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_serial_number` (`serial_number`),
    KEY idx_manager_id (manager_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '部门表';


CREATE TABLE `user` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT  COMMENT '用户ID',
    `username`      VARCHAR(50)  NOT NULL                 COMMENT '登录账号',
    `nickname`      VARCHAR(50)  NOT NULL                 COMMENT '显示昵称',
    `phone`         VARCHAR(20)  NOT NULL DEFAULT ''      COMMENT '手机号',
    `email`         VARCHAR(100) NOT NULL DEFAULT ''      COMMENT '邮箱',
    `password_hash` VARCHAR(255) NOT NULL                 COMMENT '密码哈希值',
    `department_id` BIGINT NOT NULL COMMENT '用户所属部门ID',
    `status`        TINYINT      NOT NULL DEFAULT 1       COMMENT '员工状态：1-正常 2-禁用',
    `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_username` (`username`),
    KEY idx_department_id (department_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';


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

CREATE TABLE `project_user` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT  COMMENT '关联ID',
    `project_id`    BIGINT NOT NULL   COMMENT '项目id',
    `user_id`    BIGINT NOT NULL   COMMENT '用户id',
    `role`      TINYINT        COMMENT '项目用户角色：1-开发 2-测试 3-产品 4-设计',
    `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_project_user` (`project_id`, `user_id`),
    KEY idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='项目员工表（多对多中间表）';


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


CREATE TABLE `tag` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT  COMMENT '标签ID',
    `name`      VARCHAR(50)  NOT NULL                 COMMENT '标签名',
    `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='标签表';


CREATE TABLE `task_tag` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT  COMMENT '任务标签ID',
    `task_id`    BIGINT NOT NULL   COMMENT '任务id',
    `tag_id`    BIGINT NOT NULL   COMMENT '标签id',
    `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_task_tag` (`task_id`, `tag_id`),
    KEY idx_tag_id (tag_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='任务标签表（多对多中间表）';

CREATE TABLE `task_log` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT  COMMENT '日志ID',
    `operator_id`            BIGINT  NOT NULL COMMENT '日志操作人（对应user表）',
    `task_id`            BIGINT  NOT NULL COMMENT '日志所属任务id（对应task表）',
    `task_start_status`    TINYINT  COMMENT '任务开始状态',
    `task_end_status`    TINYINT  COMMENT '任务结束状态',
    `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`),
    KEY idx_operator_id (operator_id),
    KEY idx_task_id (task_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='任务日志表';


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

CREATE TABLE comment_mention (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `comment_id` BIGINT NOT NULL COMMENT '评论ID',
    `user_id` BIGINT NOT NULL COMMENT '被@的用户ID',
    `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_comment_user (comment_id, user_id),
    KEY idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='评论提醒表';


CREATE TABLE comment_like (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `comment_id` BIGINT NOT NULL COMMENT '评论ID',
    `user_id` BIGINT NOT NULL COMMENT '点赞用户ID',
    `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (id),
    UNIQUE KEY uk_comment_user (comment_id, user_id),
    KEY idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='评论点赞表';