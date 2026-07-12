-- 用户表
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT '用户表';

-- 用户地址表
CREATE TABLE user_address (
    id           BIGINT NOT NULL AUTO_INCREMENT,
    user_id      BIGINT NOT NULL,
    receiver     VARCHAR(50) NOT NULL COMMENT '收货人',
    phone        VARCHAR(20) NOT NULL,
    province     VARCHAR(50) NOT NULL,
    city         VARCHAR(50) NOT NULL,
    district     VARCHAR(50) NOT NULL,
    detail       VARCHAR(200) NOT NULL COMMENT '详细地址',
    is_default   TINYINT NOT NULL DEFAULT 0 COMMENT '0-否 1-默认地址',
    created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    KEY idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT '用户地址表';


-- 商品分类表
CREATE TABLE category (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '商品分类ID',
    `name` VARCHAR(50) NOT NULL COMMENT '商品分类名称',
    `parent_id` BIGINT DEFAULT NULL COMMENT '父分类ID',
    `sort_order` INT NOT NULL COMMENT '排序序号',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT '商品分类表';

-- 商品 SPU 表
CREATE TABLE product (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '商品ID',
    `name` VARCHAR(200) NOT NULL COMMENT '商品名称',
    `description` TEXT COMMENT '商品描述',
    `category_id` BIGINT NOT NULL COMMENT '商品分类ID',
    `main_image` VARCHAR(500) DEFAULT NULL COMMENT '商品主图',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '商品状态（1-上架，2-下架）',   
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_category_id (category_id),
    KEY idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT '商品SPU表';

-- 规格定义表
CREATE TABLE `product_spec` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '规格定义ID',
    `product_id` BIGINT NOT NULL COMMENT '商品ID',
    `name` VARCHAR(50) NOT NULL COMMENT '规格名：颜色、尺寸、容量',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_product_id (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT '规格定义表';


-- 规格值表
CREATE TABLE `product_spec_value` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '规格值ID',
    `spec_id` BIGINT NOT NULL COMMENT '规格ID',
    `value` VARCHAR(100) NOT NULL COMMENT '规格值：黑色、128GB',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (id),
    KEY idx_spec_id (spec_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT '规格值表';

-- SKU 表：这才是真正卖的东西
CREATE TABLE `product_sku` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT 'sku ID',
    `product_id` BIGINT NOT NULL COMMENT '商品ID',
    `sku_code` VARCHAR(100) NOT NULL COMMENT 'sku编码',
    `spec_value_ids` VARCHAR(500) NOT NULL COMMENT '规格值ID组合: "1,4"',
    `price` DECIMAL(10,2) NOT NULL COMMENT 'sku价格',
    `stock` INT DEFAULT 0 COMMENT '库存',
    `image` VARCHAR(500) DEFAULT NULL COMMENT 'SKU图片',
    `status`  TINYINT NOT NULL DEFAULT 1 COMMENT '1-正常 2-停售',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_sku_code` (`sku_code`),
    KEY idx_product_id (product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT 'SKU表';


-- 购物车 表
CREATE TABLE `cart_item` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '购物车 ID',
    `user_id` BIGINT NOT NULL COMMENT '用户ID',
    `sku_id` BIGINT NOT NULL COMMENT 'sku ID',
    `quantity` INT NOT NULL DEFAULT 1 COMMENT '数量',
    `selected` TINYINT NOT NULL DEFAULT 1 COMMENT '0-未选中 1-已选中（下单时只结算选中的）',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_sku` (`user_id`, `sku_id`),
    KEY idx_user_selected (`user_id`, `selected`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT '购物车表';

-- 订单主表
CREATE TABLE `order` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '订单ID',
    `order_no` VARCHAR(32) NOT NULL COMMENT '订单编号（对外）',
    `user_id` BIGINT NOT NULL COMMENT '用户ID',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '1-待支付 2-已支付 3-已发货 4-已完成 5-已关闭',
    `total_amount` DECIMAL(12,2) NOT NULL COMMENT '订单总金额',
    `discount_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.0 COMMENT '折扣金额',
    `freight_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.0 COMMENT '运费',
    `payment_amount` DECIMAL(12,2) NOT NULL DEFAULT 0.0 COMMENT '支付金额',
    `receiver_name` VARCHAR(50) NOT NULL COMMENT '收货人（下单快照）',
    `receiver_phone` VARCHAR(20) NOT NULL COMMENT '收货人电话（下单快照）',
    `receiver_address` VARCHAR(500) NOT NULL COMMENT '收货人地址（下单快照）',
    `paid_at` DATETIME DEFAULT NULL COMMENT '支付时间',
    `shipped_at` DATETIME DEFAULT NULL COMMENT '打包时间',
    `finished_at` DATETIME DEFAULT NULL COMMENT '订单完成时间',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_order_no` (`order_no`),
    KEY idx_user_id (user_id),
    KEY idx_user_status (user_id, status),
    KEY idx_status_created (status, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT '订单主表';


-- 订单商品明细
CREATE TABLE order_item (
    id            BIGINT NOT NULL AUTO_INCREMENT,
    order_id      BIGINT NOT NULL COMMENT '订单id',
    sku_id        BIGINT NOT NULL COMMENT 'sku id',
    product_name  VARCHAR(200) NOT NULL COMMENT '商品名（快照）',
    sku_spec      VARCHAR(500) NOT NULL COMMENT '规格描述（快照）: "黑色/256GB"',
    unit_price    DECIMAL(10,2) NOT NULL COMMENT '单价（快照）',
    quantity      INT NOT NULL COMMENT '数量（快照）',
    total_price   DECIMAL(10,2) NOT NULL COMMENT '总价（快照）',
    PRIMARY KEY (id),
    KEY idx_order_id (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT '订单商品明细表';

-- 支付记录
CREATE TABLE payment (
    id              BIGINT NOT NULL AUTO_INCREMENT,
    order_id        BIGINT NOT NULL COMMENT '订单id',
    payment_no      VARCHAR(64) NOT NULL COMMENT '支付流水号（第三方返回）',
    method          TINYINT NOT NULL COMMENT '支付方式：1-微信 2-支付宝 3-银行卡',
    amount          DECIMAL(12,2) NOT NULL COMMENT '支付金额',
    status          TINYINT NOT NULL DEFAULT 1 COMMENT '1-待支付 2-支付成功 3-支付失败',
    paid_at         DATETIME DEFAULT NULL COMMENT '支付时间',
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_payment_no (payment_no),
    KEY idx_order_id (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT '支付记录表';

-- 退款/退货表
CREATE TABLE refund (
    id              BIGINT NOT NULL AUTO_INCREMENT,
    order_id        BIGINT NOT NULL,
    order_item_id   BIGINT NOT NULL COMMENT '退哪个商品（支持部分退款）',
    refund_no       VARCHAR(64) NOT NULL COMMENT '退款单编号',
    type            TINYINT NOT NULL COMMENT '1-仅退款 2-退货退款',
    reason          VARCHAR(500) NOT NULL COMMENT '退款理由',
    amount          DECIMAL(12,2) NOT NULL COMMENT '退款金额',
    status          TINYINT NOT NULL DEFAULT 1 COMMENT '1-待审核 2-已同意 3-已拒绝 4-退款中 5-已退款',
    refunded_at     DATETIME DEFAULT NULL COMMENT '退款时间',
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_refund_no (refund_no),
    KEY idx_order_id (order_id),
    KEY idx_order_item_id (order_item_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT '退款/退货表';