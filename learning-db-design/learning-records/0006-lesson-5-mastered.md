# 学习记录：第 5 课 — 综合实战

**日期：** 2026-06-24
**状态：** ✅ 通过

## 学习内容
完整设计一个企业任务管理系统的数据库，包含 10 张表。

## 设计成果

### 最终表清单（10 张）

| 表 | 类型 | 关系 |
|----|------|------|
| department | 实体表 | user(1:N), project(1:N) |
| user | 实体表 | department(N:1) |
| project | 实体表 | department(N:1), user(N:1 负责人) |
| project_user | 中间表 | project↔user M:N, 含 role 字段 |
| task | 实体表 | project(N:1), user(N:1 creator), user(N:1 assignee) |
| tag | 实体表 | — |
| task_tag | 中间表 | task↔tag M:N |
| task_log | 日志表 | task(1:N), user(1:N) |
| task_comment | 实体表 | task(1:N), user(1:N) |
| comment_mention | 中间表 | comment↔user M:N |
| comment_like | 中间表 | comment↔user M:N |

### 迭代过程

| 版本 | 主要问题 | 得分 |
|------|------|------|
| v1 | task 缺核心字段，user 缺字段，注释混乱，缺 3 张表 | 60 |
| v2 | 4 处语法错误，10 个索引遗漏 | 72 |
| v3 | 列改名后 UNIQUE KEY 未同步 | 92 |
| v4 | 全部通过 | ✅ |

## 关键收获

1. **外键必加索引** — 经过三次迭代才刻入肌肉记忆
2. **写完后自检清单**：语法逗号 → 外键索引 → 注释 → 列名一致性
3. **中间表可以带业务字段**（如 project_user.role）
4. **复制粘贴后必须改注释** — v1 犯的错误，v3 还有残留

## 教师评语

三次迭代从 60 分到 92 分，这个过程本身就是最好的学习。每次改的都是真问题。综合实战展现了完整的表设计能力：实体识别、关系建模、范式应用、索引设计、命名规范全部到位。
