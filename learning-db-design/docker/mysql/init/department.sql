CREATE TABLE `department` (
  `id` bigint NOT NULL auto_increment COMMENT '部门id',
  `name` varchar(50) NOT NULL COMMENT '部门名称',
  `serial_number` CHAR(4) NOT NULL COMMENT '部门编号',
  `manager_id` bigint DEFAULT NULL COMMENT '部门负责人ID，关联user表',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_serial_number` (`serial_number`)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '部门表';

-- 练习题2我发现的问题：
-- 1. id最好设置为 BIGINT 类型
-- 2. name应该添加约束 NOT NULL
-- 3. password 长度设置为255比较合适
-- 4. phone类型应该为 VARCHAR(20)，不应该为INT类型
-- 5. table的名字最好为单数，而不是复数，即 `users` table name更改为 `user`
-- 6. 没有指定引擎类型，字符集
-- 7. 没有添加注释