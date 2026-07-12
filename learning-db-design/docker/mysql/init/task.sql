CREATE TABLE `task` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '任务ID',
    `title` VARCHAR(50) NOT NULL COMMENT '任务标题',
    `description` TEXT NOT NULL COMMENT '任务详细描述',
    `level` INT NOT NULL DEFAULT 1 COMMENT '优先级：1-高，2-中，3-低',
    `deadline` DATETIME DEFAULT NULL COMMENT '截止日期，NULL表示无截止日期',
    `creator_id` BIGINT NOT NULL COMMENT '创建人id',
    `assignee_id` BIGINT DEFAULT NULL COMMENT '负责人ID，关联user表',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_creator_id` (`creator_id`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '任务表';
