第5课

习题1:

Q1: ALTER TABLE task ADD INDEX idx_project_status_prority (project_id, status, prority);
  - project_id 和 status是等值条件
  - priority 避免 Using filesort


Q2: ALTER TABLE task ADD INDEX idx_assignee_status_deadline (assignee_id, status, deadline);
  - assignee_id 和 status是等值条件
  - deadline 避免 Using filesort

Q3: ALTER TABLE task ADD INDEX idx_creator_created (creator_id, created_at);
  - creator_id是等值条件
  - created_at 避免 Using filesort

Q4: ALTER TABLE task ADD INDEX idx_status_created (status, created_at);
  - status范围比较小，不需要建立索引
  - created_at 避免 Using filesort

习题2:

a: 3列， 使用 `project_id - status - priority` 索引
b: 1列， 使用 `project_id` 索引
c: 没有使用索引
d: 1列，使用 `project_id` 范围索引
e: 1列，使用 `project_id` 等值索引
f: 3列表，使用 `project_id - status - priority` 索引

习题3：

- idx_a和idx_c冗余了，直接复用 idx_b即可
- idx_f冗余了，直接复用 idx_e即可

