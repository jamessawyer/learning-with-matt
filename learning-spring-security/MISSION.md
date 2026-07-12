# Mission: Spring Security 深入掌握

## Why
你是一名高级前端工程师，正在转型全栈。你已经能用 Spring Boot 写增删改查，但后台管理系统中的认证（你是谁）和鉴权（你能干什么）一直是黑盒。你的目标是彻底搞懂 Spring Security 的内部机制——FilterChain 怎么运转、SecurityContext 怎么传递、RBAC 模型怎么落地——从而能独立设计和实现企业级权限系统，也能在面试中讲清楚原理。

## Success looks like
- 能画出 Spring Security 一次请求从进入 Tomcat 到到达 Controller 的完整过滤链路
- 能独立搭建含用户/角色/权限三级 RBAC 模型的后台系统，数据存 MySQL，ORM 用 MyBatis-Plus
- 能解释 Authentication vs Authorization、SecurityContext vs SecurityContextHolder 的区别
- 能自定义 Filter 实现 JWT 无状态认证，理解 Session 与 Stateless 的取舍
- 能排查常见的 401/403 问题，知道请求是在哪个 Filter 被拦截的

## Constraints
- 每课 30 分钟，共 10-15 课，循序渐进
- 技术栈：Spring Boot 3.x + Spring Security 6.x + MySQL + MyBatis-Plus
- 教学策略：用前端概念类比后端（Router Guard → Filter、localStorage token → SecurityContext）
- 每周 3-5 小时学习时间，不追求速成
- 实战驱动：每课都要有可运行的代码，不是纯理论

## Out of scope
- OAuth2 / SSO 单点登录（后续课程再展开）
- WebFlux 响应式安全（当前只关注 Servlet 栈）
- Spring Security 与微服务 Gateway 的整合（属于微服务课程内容）
- 前端 Vue/React 的登录页面开发（聚焦后端）
