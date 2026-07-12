# JWT 认证 Filter：完成无状态认证闭环

通过第 7 课，用户完成了 JWT 认证的完整闭环。核心认知：JWT Filter 的职责是「翻译」而非「审判」——从请求头提取 Bearer token，验证后写入 SecurityContext，权限判断交给 AuthorizationFilter。OncePerRequestFilter 保证每个请求只执行一次，是自定义安全 Filter 的首选基类。token 无效时不返回 401 也不抛异常，而是不设置 SecurityContext 直接放行，让公开接口不受影响。每次请求仍需调用 UserDetailsService 查数据库加载最新权限，因为 JWT payload 中的角色可能已过期（管理员修改了权限/禁用了用户）。addFilterBefore 将 JWT Filter 插入到 AnonymousAuthenticationFilter 之前，确保有效 token 不被匿名用户覆盖。至此认证（Authentication）主线全部完成：第 4 课认证流程 → 第 5 课 SecurityContext 传递 → 第 6 课登录签发 JWT → 第 7 课 JWT Filter 解析。下一阶段进入授权（Authorization）：RBAC 数据库设计。
