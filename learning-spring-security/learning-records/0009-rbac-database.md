# RBAC 数据库设计：五张表撑起权限系统

通过第 8 课，用户掌握了 RBAC 权限模型的数据库设计。核心认知：RBAC 通过角色间接分配权限，权限变更时只需修改角色，关联用户自动生效。三实体（sys_user、sys_role、sys_permission）加两关系表（sys_user_role、sys_role_permission）实现多对多映射。role_code 必须以 ROLE_ 前缀命名，与 Spring Security 的 hasRole() 约定一致；perm_code 用 资源:操作 格式（如 user:read）。MyBatis-Plus 实体类通过 @TableName 映射表结构，Mapper 中用 @Select 写自定义多表关联 SQL。关键改造：CustomUserDetailsService 从硬编码权限改为从数据库动态加载角色和权限，合并为 GrantedAuthority 列表。Spring Security 不严格区分角色和权限，都以 GrantedAuthority 存储，区分靠 ROLE_ 前缀约定。hasRole("ADMIN") 自动加 ROLE_ 前缀匹配，hasAuthority("user:read") 精确匹配。下一阶段：URL 级和方法级鉴权。
