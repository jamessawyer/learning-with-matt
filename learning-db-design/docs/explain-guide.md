# EXPLAIN 实操手册

> 基于你的 task 表，6 个场景全覆盖。复制 SQL 到 mysql 终端即可复现。

---

## 场景 1：全表扫描（最差）

```sql
EXPLAIN SELECT * FROM task WHERE description LIKE '%数据库%';
```

| 字段 | 值 | 含义 |
|------|------|------|
| type | ALL | 🔴 全表扫描 |
| key | NULL | 无索引可用 |
| rows | 500 | 扫描所有行 |

> LIKE '%xxx%' 无法用 B+Tree 索引。

---

## 场景 2：单列索引查找

```sql
EXPLAIN SELECT * FROM task WHERE project_id = 3;
```

| 字段 | 值 | 含义 |
|------|------|------|
| type | ref | 🟢 非唯一索引查找 |
| key | idx_project_status | 使用了索引 |
| key_len | 8 | 用了第一列（BIGINT=8字节） |
| rows | 50 | 只扫索引命中的行 |

---

## 场景 3：联合索引 + 最左前缀验证

```sql
-- ✅ 两列全用
EXPLAIN SELECT * FROM task WHERE project_id = 3 AND status = 1;

-- 🔴 跳过最左列 → 全表扫描
EXPLAIN SELECT * FROM task WHERE status = 1;
```

| 查询 | type | key | key_len | rows |
|------|------|------|------|------|
| project_id + status | ref | idx_project_status | **9** (8+1) | 25 |
| 只有 status | **ALL** | NULL | NULL | 500 |

> **key_len 9 说明两列全用了，key_len 8 说明只用了一列。NULL 说明索引完全没用。**

---

## 场景 4：ORDER BY → Using filesort

```sql
-- 先加索引
CREATE INDEX idx_proj_status_deadline ON task (project_id, status, deadline);

-- ✅ deadline 在索引第三列 → 无 filesort
EXPLAIN SELECT * FROM task 
WHERE project_id = 3 AND status = 1 ORDER BY deadline ASC LIMIT 20;

-- 🔴 priority 不在索引里 → filesort
EXPLAIN SELECT * FROM task WHERE project_id = 3 ORDER BY priority ASC LIMIT 20;
```

| 查询 | Extra |
|------|------|
| ORDER BY deadline | NULL ✅ |
| ORDER BY priority | **Using filesort** 🔴 |

---

## 场景 5：覆盖索引

```sql
-- 先加索引
CREATE INDEX idx_proj_status_cover ON task (project_id, status, priority, title, deadline);

-- ❌ SELECT * → 回表查其他列
EXPLAIN SELECT * FROM task WHERE project_id=3 AND status=1 LIMIT 20;

-- ✅ 只取索引里的列 → Using index
EXPLAIN SELECT project_id, status, priority, title, deadline 
FROM task WHERE project_id=3 AND status=1 LIMIT 20;
```

| 查询 | Extra |
|------|------|
| SELECT * | NULL（要回表） |
| SELECT 索引列 | **Using index** 🟢 |

---

## 场景 6：JOIN 执行计划

```sql
EXPLAIN SELECT t.title, t.status, u.nickname
FROM task t JOIN user u ON t.assignee_id = u.id
WHERE t.project_id = 3 AND t.status = 1 LIMIT 20;
```

| 行 | table | type | key | rows | 解释 |
|------|------|------|------|------|------|
| 1 | t (task) | ref | idx_project_status | 25 | 驱动表，先过滤 |
| 2 | u (user) | eq_ref | PRIMARY | 1 | 被驱动表，主键精确匹配 |

---

## 关键字段速记

| 字段 | 好信号 | 坏信号 | 怎么看 |
|------|------|------|------|
| type | const, eq_ref, ref, range | ALL, index | ALL = 全表扫描 = 赶紧加索引 |
| key | 你建的索引名 | NULL | NULL = 索引没用到 |
| key_len | 数值 | 比预期小 | 数字 = 用了几列的字节和 |
| rows | 越小越好 | 接近总行数 | 扫描行数越少越快 |
| Extra | Using index | Using filesort, Using temporary | filesort = ORDER BY 没走索引 |

---

## 实操方法

```sql
-- 1. 在查询前加 EXPLAIN
EXPLAIN SELECT ...;

-- 2. 看实际执行（MySQL 8.0.18+，更精确）
EXPLAIN ANALYZE SELECT ...;

-- 3. 连起来格式化看
EXPLAIN SELECT ...\G

-- 4. 查看表有哪些索引
SHOW INDEX FROM task;

-- 5. 强制使用某个索引测试对比
EXPLAIN SELECT * FROM task FORCE INDEX(idx_project_id) WHERE project_id=3\G
```
