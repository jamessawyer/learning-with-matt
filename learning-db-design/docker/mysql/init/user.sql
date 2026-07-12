CREATE TABLE `user` (
    `id`            BIGINT       NOT NULL AUTO_INCREMENT  COMMENT '用户ID',
    `username`      VARCHAR(50)  NOT NULL                 COMMENT '登录账号',
    `nickname`      VARCHAR(50)  NOT NULL                 COMMENT '显示昵称',
    `phone`         VARCHAR(20)  NOT NULL DEFAULT ''      COMMENT '手机号',
    `email`         VARCHAR(100) NOT NULL DEFAULT ''      COMMENT '邮箱',
    `password_hash` VARCHAR(255) NOT NULL                 COMMENT '密码哈希值',
    `status`        TINYINT      NOT NULL DEFAULT 1       COMMENT '状态：1-正常 2-禁用',
    `created_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at`    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';
