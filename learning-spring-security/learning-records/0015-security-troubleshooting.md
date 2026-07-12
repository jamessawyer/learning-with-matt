# 第 15 课 · 常见安全问题排查

## 学了什么

实战排查手册。覆盖 Spring Security 开发中最常见的 7 类问题：401（token 过期/Secret 不匹配/Bearer 前缀缺失）、403（ROLE_ 前缀不一致/hasRole vs hasAuthority 混用/URL 规则顺序/权限未加载）、CORS（OPTIONS 预检被 Security 拦截）、SecurityContext 为 null（三种场景）、@PreAuthorize 失效（忘记 @EnableMethodSecurity/SpEL 属性名不匹配）、异常响应格式不统一（两个战场只配一个）、登录接口 403（permitAll 白名单遗漏/CSRF 未关闭）。

## 核心收获

### 三个调试手段

1. 开启 Security 调试日志（logging.level.org.springframework.security=DEBUG）
2. 在自定义 Filter 中打防御性日志（token 解析、权限信息）
3. 用 curl/Postman 隔离问题（排除浏览器额外请求头的干扰）

### 七大常见问题

1. 401 — 90% 是 token 过期或 Secret 不匹配，在 JWT Filter 加日志即可定位
2. 403 — 最高频是 ROLE_ 前缀不一致，统一约定后不再踩
3. CORS — 浏览器特有，Postman 正常但浏览器报错是关键线索
4. SecurityContext null — 先确定是哪种 null（Controller/@Async/@Scheduled）
5. @PreAuthorize 失效 — 先查 @EnableMethodSecurity，再查 SpEL 属性名
6. 异常响应不统一 — 两个战场都要配 JSON 处理器
7. 登录接口 403 — permitAll 白名单 + csrf.disable()

### 排查决策树

从 HTTP 状态码出发：401 → token 相关；403 → 权限相关；CORS → 浏览器特有。逐步缩小范围，90% 问题可定位。

### 安全配置 Checklist

上线前逐项检查：Secret 环境变量管理、Token 有效期、BCrypt、CSRF、CORS、permitAll、异常处理统一、ROLE_ 前缀一致、@EnableMethodSecurity、Filter 中 setAuthentication 顺序。

## 关键概念

- Security 调试日志
- ROLE_ 前缀约定
- CORS 预检与 Security FilterChain
- 安全配置 Checklist
- 排查决策树

## 动手挑战

- 在 security-lab 中故意制造 7 种问题并排查修复
- 建立项目的安全配置 Checklist

## 疑问

无。
