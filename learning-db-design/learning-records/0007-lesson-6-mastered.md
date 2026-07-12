# 学习记录：第 6 课 — 索引设计与查询优化

**日期：** 2026-06-25
**状态：** ✅ 通过（88 分）

## 学习内容
联合索引、最左前缀原则、覆盖索引、EXPLAIN 分析、索引冗余识别。

## 练习成绩

| 练习 | 主题 | 得分 | 关键问题 |
|------|------|:--:|------|
| 1 | 为 4 种查询设计联合索引 | 85 | Q4 应用 (status, created_at) 而非单独的 created_at |
| 2 | 判断索引是否生效（6 题） | 80 | d 误判范围不能用索引；a 漏算排序列 |
| 3 | 删除冗余索引 | 100 | 前缀冗余识别全对 |

## 纠正的知识点

1. **范围条件也能用索引** — 更正了"范围条件不用索引"的错误记忆
   - 正确：范围之后不用索引，范围本身能用
   - 例：`WHERE project_id > 5` 能定位到 B+Tree 的起始位置

2. **ORDER BY 列也是索引的一部分** — 虽然 EXPLAIN key_len 不体现，但功能在
   - 例：`(project_id, status, priority)` 中，前 2 列过滤 + priority 排序

2. **低选择性列在联合索引中有用** — status 单独建索引无用，但在联合中作为第一列实现分组

## 设计的索引方案

```sql
-- 看板查询
ALTER TABLE task ADD INDEX idx_project_status_priority (project_id, status, priority);

-- 我的任务
ALTER TABLE task ADD INDEX idx_assignee_status_deadline (assignee_id, status, deadline);

-- 我创建的任务
ALTER TABLE task ADD INDEX idx_creator_created (creator_id, created_at);

-- 管理员搜索（改进方案）
ALTER TABLE task ADD INDEX idx_status_created (status, created_at);
```

## 删除的冗余索引

- `idx(project_id)` 和 `idx(project_id, status)` → 被 `idx(project_id, status, priority, created_at)` 覆盖
- `idx(creator_id)` → 被 `idx(creator_id, created_at)` 覆盖

## 教师评语

联合索引的核心思想（等值在前、范围在后、排序在末尾）和冗余识别能力已到位。需强化：范围条件不是不能用索引，而是"范围之后的列失效"。这是面试高频考点。
