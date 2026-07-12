# Teaching Notes

## 学习者画像
- 高级前端工程师，正在学习后端，目标全栈
- 已有 Spring Boot 增删改查能力，但认证鉴权是盲区
- 擅长前端概念，可以用 Router Guard、localStorage、EventEmitter 等做类比
- 偏好实战驱动，不喜欢纯理论灌输

## 教学策略
- 每课以「前端类比」开场，降低认知门槛
- 知识讲解控制在 10 分钟内，剩余时间写代码
- 代码示例全部基于 MySQL + MyBatis-Plus，不用 JPA
- 用 Tufte 风格 HTML 输出课程，与之前的微服务课程保持一致
- 每课结尾留一个「动手挑战」，下节课开头回顾

## 课程编排思路
- 第 1-3 课：建立全局视图（Security 是什么、FilterChain 怎么运转、第一个安全配置）
- 第 4-6 课：认证机制（Authentication 流程、自定义 UserDetailsService、JWT 无状态认证）
- 第 7-9 课：授权机制（Authorization 原理、RBAC 数据库模型、@PreAuthorize 方法级鉴权）
- 第 10-12 课：实战整合（完整登录流程、异常处理、接口权限测试）
- 第 13-15 课：进阶（SecurityContext 线程传递、常见安全问题排查、课程回顾与路线图）

## 技术约定
- Spring Boot 3.x + Spring Security 6.x
- MySQL 8.x + MyBatis-Plus
- 项目名：security-lab
- 每课代码在同一个项目中增量开发，不是独立 demo
