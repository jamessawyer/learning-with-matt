# FilterChain 三层委托与请求追踪

通过第 3 课，用户理解了 FilterChain 的三层委托结构：DelegatingFilterProxy（Servlet 桥梁）→ FilterChainProxy（chain 管理器）→ SecurityFilterChain（具体 Filter 序列）。关键认知：HttpSecurity 的每个 DSL 方法本质上是在链中添加或移除一个 Filter；BasicAuthenticationFilter 在没有凭据时不会拒绝请求，真正拦截的是 AuthorizationFilter；ExceptionTranslationFilter 负责将 AccessDeniedException 转为 403。这为第 4 课深入 AuthenticationManager 的认证流程打下了基础。
