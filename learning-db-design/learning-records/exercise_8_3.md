

### 1. 为什么 product_name 和 sku_spec 要存在 order_item 里，而不是 JOIN 获取？这是什么设计模式？

#### 为什么不 JOIN？

如果采用 JOIN 去关联 `product` 和 `product_spec_value` 表，会带来致命的业务灾难：

* **商品被修改/删除**：商家在三个月后把商品名称从“iPhone 14”改成了“iPhone 14 (老款降价)”，或者由于下架直接删除了规格值。此时用户去查看历史订单，会发现老订单的商品名也变了，甚至直接报错找不到商品。
* **对账与法律纠纷**：订单是具有法律效应的**交易契约**。用户下单那一刻的商品标题、颜色、配置是什么，订单明细里就必须永远定格在那一刻，不能受后续商家修改商品信息的影响。

#### 对应的设计模式/概念

* **数据快照模式（Snapshot Pattern）**：通过冗余字段，在特定时间点将动态数据“固化”下来。
* **反范式设计（Denormalization）**：故意违反数据库第三范式（减少不必要的 JOIN，提升查询效率，并保证历史数据的独立性）。
* **DDD（领域驱动设计）中的值对象（Value Object）**：订单明细里的商品信息在下单后就失去了生命周期，它不再是动态的“商品聚合”，而是作为订单的一个只读属性（值对象）存在。

---

### 2. order 表的 receiver_address 为什么做快照，而不是存 address_id 关联 user_address？

原因与问题 1 完全一致，主要是为了**防止用户信息变更导致的历史数据失真**：

* **地址修改或删除**：用户下单后，可能去个人中心修改了该地址（比如把“12号楼”改成了“15号楼”），或者直接删除了这个收货地址。如果存的是 `address_id`，快递员打印电子面单或客服核对纠纷时，就会看到修改后的地址或根本找不到地址，导致货送错地方。
* **绝对可追溯性**：发货、售后、财务审计，全部依赖下单那一瞬间用户确认的文本信息。

---

### 3. payment 和 order 为什么是 1:N 而不是 1:1？

在严格的电商设计中，`payment`（支付记录）和 `order`（订单）确实应该是 **1 对多（1:N）** 的关系。原因如下：

* **重复发起支付**：用户下了订单，调用微信支付，到了输密码阶段用户取消了（此时生成了一条支付记录，状态为“待支付”或“已取消”）。5 分钟后，用户在订单中心点击“重新支付”，选择了支付宝，系统会生成第二条支付记录。两笔支付记录对应同一个订单。
* **部分支付（组合支付）**：有些业务支持“购物卡/预存款 + 微信支付”的组合渠道，一个订单会同时产生多条不同支付方式的流水。
* **防止掉单与对账**：每一笔去第三方支付机构（微信/支付宝）创单的操作，都必须有一个唯一的商户支付流水号（`payment_no`）。如果 1:1，反复支付就会覆盖流水，导致后续无法与银行/第三方渠道进行精确对账。

---

### 4. 如果你要支持"优惠券"，需要新增哪几张表？order 表需要加什么字段？

支持优惠券（营销域）需要打通“券的定义”、“用户的券”、“券的适用范围”以及“券的核销”。

#### A. 新增的 4 张核心表

##### 1. 优惠券定义表（coupon）

运营人员在后台配置的优惠券母版。

```sql
CREATE TABLE `coupon` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `title` VARCHAR(100) NOT NULL COMMENT '优惠券名称',
    `type` TINYINT NOT NULL COMMENT '1-满减券 2-折扣券 3-无门槛券',
    `condition_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '满减门槛金额（0表示无门槛）',
    `discount_amount` DECIMAL(10,2) NOT NULL DEFAULT 0.00 COMMENT '减免金额',
    `discount_rate` DECIMAL(3,2) DEFAULT NULL COMMENT '折扣比例（如0.85表示85折）',
    `quota` INT NOT NULL COMMENT '总发行量',
    `take_count` INT NOT NULL DEFAULT 0 COMMENT '已领数量',
    `start_time` DATETIME NOT NULL COMMENT '有效开始时间',
    `end_time` DATETIME NOT NULL COMMENT '有效结束时间',
    `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (`id`)
) COMMENT '优惠券定义表';

```

##### 2. 优惠券商品范围表（coupon_range）

定义这张券是全场通用，还是只能特定分类、特定商品使用。

```sql
CREATE TABLE `coupon_range` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `coupon_id` BIGINT NOT NULL,
    `range_type` TINYINT NOT NULL COMMENT '1-全场通用 2-指定分类 3-指定SPU',
    `target_id` BIGINT NOT NULL DEFAULT 0 COMMENT '对应category_id或product_id（全场通用则为0）',
    PRIMARY KEY (`id`),
    KEY `idx_coupon_id` (`coupon_id`)
) COMMENT '优惠券适用范围表';

```

##### 3. 用户优惠券领用表（user_coupon）

记录用户手里有哪些券，以及券的状态。

```sql
CREATE TABLE `user_coupon` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `user_id` BIGINT NOT NULL,
    `coupon_id` BIGINT NOT NULL,
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '1-未使用 2-已使用 3-已过期',
    `received_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '领取时间',
    `used_at` DATETIME DEFAULT NULL COMMENT '使用时间',
    `order_id` BIGINT DEFAULT NULL COMMENT '用在了哪个订单上',
    PRIMARY KEY (`id`),
    KEY `idx_user_status` (`user_id`, `status`),
    KEY `idx_order_id` (`order_id`)
) COMMENT '用户优惠券表';

```

##### 4. 订单优惠明细表（order_promotion_detail）—— *可选扩展*

如果一笔订单同时使用了优惠券、满减活动、积分抵扣，需要这张表拆解优惠详情。

```sql
CREATE TABLE `order_promotion_detail` (
    `id` BIGINT NOT NULL AUTO_INCREMENT,
    `order_id` BIGINT NOT NULL,
    `promotion_type` TINYINT NOT NULL COMMENT '1-优惠券 2-满减活动 3-积分抵扣',
    `promotion_id` BIGINT NOT NULL COMMENT '对应user_coupon_id或活动ID',
    `promotion_amount` DECIMAL(10,2) NOT NULL COMMENT '该项优惠抵扣的金额',
    PRIMARY KEY (`id`),
    KEY `idx_order_id` (`order_id`)
) COMMENT '订单优惠明细表';

```

#### B. `order` 表需要追加的字段

为了在订单主表体现优惠券的影响，原有的 `order` 表建议丰富或追加以下字段：

* `coupon_id` (BIGINT)：记录该订单使用的 `user_coupon_id`（便于反查和退款时返还优惠券）。
* `coupon_amount` (DECIMAL(10,2))：明确写出优惠券减免了多少钱（原表中的 `discount_amount` 通常指代所有折扣的总和，单列出来更清晰）。

有了这些字段，金额的扣减链条就会非常清晰：


$$\text{payment\_amount (实付)} = \text{total\_amount (商品总价)} + \text{freight\_amount (运费)} - \text{coupon\_amount (券减免)} - \text{other\_discount (其他优惠)}$$