# 第 14 课 · 课程回顾与路线图

## 学了什么

14 节课的最后一课，不写新代码，做三件事：回顾知识链路、固化前端→后端概念映射、规划下一步学习路线。

## 核心收获

### 知识全景

五个阶段的学习路径：
1. 建立全局视图（第 1-3 课）：FilterChain 的核心地位、HttpSecurity DSL、三层代理结构
2. 认证机制（第 4-6 课）：AuthenticationManager 全链路、SecurityContext ThreadLocal 存储、JWT 无状态认证
3. 授权机制（第 7-10 课）：JWT Filter、RBAC 数据库、URL 鉴权、@PreAuthorize 方法级鉴权
4. 实战整合（第 11-12 课）：两个异常战场、SecurityUtils、CustomUserDetails、CORS
5. 进阶（第 13-14 课）：SecurityContext 线程传递、课程总结与路线图

### 知识地图的核心洞察

SecurityContext 是认证和授权之间的数据纽带。JWT Filter 把认证结果写入 SecurityContext，AuthorizationFilter 和 @PreAuthorize 从 SecurityContext 读取权限做决策。理解了 SecurityContext 的生命周期，就理解了整个安全框架的运转逻辑。

### 五个必须带走的理解

1. FilterChain 是安全的中枢——所有请求都经过它，认证和授权都是链上的 Filter
2. SecurityContext 是数据纽带——认证结果写入，授权决策读取，生命周期决定行为模式
3. 认证和授权是两个独立阶段——Authentication 回答「你是谁」，Authorization 回答「你能干什么」
4. 异常处理有两个战场——FilterChain 层用 EntryPoint/Handler，Controller 层用 @RestControllerAdvice
5. 安全是增量工程——从 HttpBasic 开始逐步叠加，每步都是添加或替换 Filter

### 前端→后端完整映射

- Router Guard → FilterChain + AuthorizationFilter
- localStorage 存 token → JWT 无状态认证
- Pinia store → SecurityContext
- provide/inject → SecurityContextHolder.getContext()
- app.config.errorHandler → @RestControllerAdvice
- setTimeout 拿不到上下文 → @Async 拿不到 SecurityContext
- v-permission → @PreAuthorize

### 三条进阶路径

1. 微服务安全整合（最优先）：Gateway + JWT 中继、Nacos 管理安全配置
2. Spring Security 深度进阶：OAuth2/OIDC、Reactive Security、安全审计、Refresh Token
3. 全栈项目实战：前端登录流程、动态权限菜单、RBAC 管理界面

## 关键概念

- FilterChain 作为安全中枢
- SecurityContext 作为数据纽带
- 两个异常战场
- 前端→后端概念映射
- Gateway JWT 中继模式

## 动手挑战

- 回顾 security-lab 项目，画完整的 FilterChain 图
- 用 Postman 测试完整认证鉴权流程
- 选择进阶方向开始下一步学习

## 疑问

无——课程完结。后续方向：微服务安全整合（Gateway + JWT）、OAuth2、全栈项目实战。
