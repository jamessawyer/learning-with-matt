## 问题1 下单流程

```sql
START TRANSACTION;

-- 1. 假设前端/后端已计算好各项金额，生成订单主表记录
INSERT INTO `order` (
    order_no, user_id, status, total_amount, discount_amount, 
    freight_amount, payment_amount, receiver_name, receiver_phone, receiver_address
) VALUES (
    'ORD202606290001', 1001, 1, 3198.00, 200.00, 0.00, 2998.00, 
    '张三', '13800138000', '北京市朝阳区XX路XX小区'
);

-- 获取刚刚生成的订单ID（假设为 5001）
SET @new_order_id = LAST_INSERT_ID();

-- 2. 将购物车中已选中的商品复制到订单明细表（这里以用户1001为例）
-- 实际关联了 sku 表和 product 表来获取快照信息
INSERT INTO order_item (order_id, sku_id, product_name, sku_spec, unit_price, quantity, total_price)
SELECT 
    @new_order_id, 
    c.sku_id, 
    p.name, 
    '黑色/256GB', -- 实际业务中由程序拼接好规格字串传入，或从规格表关联查出
    s.price, 
    c.quantity, 
    (s.price * c.quantity)
FROM cart_item c
JOIN product_sku s ON c.sku_id = s.id
JOIN product p ON s.product_id = p.id
WHERE c.user_id = 1001 AND c.selected = 1;

-- 3. 扣减库存（关键：必须加上 stock >= c.quantity 防止超卖，若受影响行数为0则应回滚）
-- 实际运行中，应用层会循环对购物车里的每个 sku_id 执行以下更新：
UPDATE product_sku s
JOIN order_item oi ON s.id = oi.sku_id AND oi.order_id = @new_order_id
SET s.stock = s.stock - oi.quantity
WHERE s.stock >= oi.quantity;

-- 4. 清理购物车中已选中的商品
DELETE FROM cart_item 
WHERE user_id = 1001 AND selected = 1;

COMMIT;
```

## 问题2 支付成功回调

```sql
START TRANSACTION;

-- 1. 更新支付记录状态（使用 payment_no 幂等校验，防止重复回调）
UPDATE payment 
SET status = 2, paid_at = NOW(), payment_no = 'WXPAY_123456789'
WHERE order_id = 5001 AND status = 1;

-- 2. 更新订单主表状态为“已支付”（status: 1->2）
UPDATE `order` 
SET status = 2, paid_at = NOW() 
WHERE id = 5001 AND status = 1;

COMMIT;
```

## 问题3 取消超时订单

```sql
-- 1. 找出所有超过 30 分钟未支付的订单 ID (通常由定时任务查出 ID 列表，再循环或批量处理)
-- 假设查出来超时订单 ID 是 (5002, 5003)

START TRANSACTION;

-- 2. 批量将订单状态改为“已关闭”（status=5）
-- 限制条件：必须是待支付状态(1)，且创建时间在 30 分钟前
UPDATE `order` 
SET status = 5, updated_at = NOW()
WHERE id IN (5002, 5003) AND status = 1 AND created_at < DATE_SUB(NOW(), INTERVAL 30 MINUTE);

-- 3. 返还库存（应用层遍历这批订单的 order_item，将库存加回）
-- 示例：对 5002 和 5003 订单下的各个商品回滚库存
UPDATE product_sku s
JOIN order_item oi ON s.id = oi.sku_id
SET s.stock = s.stock + oi.quantity
WHERE WHERE oi.order_id IN (5002, 5003);;

COMMIT;
```

## 问题4 查看订单详情

```sql
-- 1. 查询订单基础信息、收货信息
SELECT 
    o.id AS order_id, o.order_no, o.status, o.total_amount, o.discount_amount, 
    o.freight_amount, o.payment_amount, o.receiver_name, o.receiver_phone, o.receiver_address,
    o.created_at, o.paid_at
FROM `order` o
WHERE o.id = 5001 AND o.user_id = 1001; -- 带上 user_id 安全鉴权

-- 2. 查询该订单下的商品明细
SELECT 
    oi.id AS item_id, oi.sku_id, oi.product_name, oi.sku_spec, oi.unit_price, oi.quantity, oi.total_price
FROM order_item oi
WHERE oi.order_id = 5001;

-- 3. 查询该订单的支付记录（如果有）
SELECT 
    p.payment_no, p.method, p.amount, p.status, p.paid_at
FROM payment p
WHERE p.order_id = 5001;
```

## 问题5 申请退款

```sql
START TRANSACTION;

-- 1. 安全且防并发的校验：直接利用带有 WHERE 条件的 INSERT INTO ... SELECT 结构
-- 如果订单不满足“status = 2”，则无法查出数据，INSERT 就会失败（受影响行数为 0）
INSERT INTO refund (order_id, order_item_id, refund_no, type, reason, amount, status)
SELECT 
    o.id, 
    6001, -- 假设要退的 order_item_id
    'REF202606290001', 
    1, -- 1-仅退款
    '不想要了，拍错了', 
    oi.total_price, -- 退款金额（直接用该商品明细的总价快照）
    1  -- 1-待审核
FROM `order` o
JOIN order_item oi ON o.id = oi.order_id
WHERE o.id = 5001 
  AND o.user_id = 1001 -- 鉴权
  AND o.status = 2     -- 核心校验：必须是已支付（且未发货）状态
  AND oi.id = 6001;

-- 2. 应用层判断上面的 INSERT 是否成功。若成功，说明校验通过，则可选择性地锁定该订单状态（例如将订单状态改为“退款处理中”，如果业务需要的话）
-- 你的状态机里没有“退款中”的订单状态，通常在审核通过后，调通第三方退款成功，再将订单 status 改为 5(已关闭)。

COMMIT;
```