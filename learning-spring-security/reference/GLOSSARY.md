# Spring Security 术语表

Spring Security 认证与授权机制的核心术语。所有课程和学习记录统一使用这里的定义。

## Terms

### 核心概念

**Authentication（认证）**:
验证「你是谁」的过程——用户提供凭据（用户名密码、JWT 等），系统确认其身份。
_Avoid_: 登录、验证身份（太模糊）

**Authorization（授权/鉴权）**:
验证「你能干什么」的过程——已认证的用户是否有权访问某个资源或执行某个操作。
_Avid_: 权限检查、访问控制

**SecurityContext**:
存放当前请求认证信息的容器，通过 `SecurityContextHolder.getContext()` 获取。每个请求独立持有一份。
_Avoid_: 安全上下文、用户信息存储

**SecurityContextHolder**:
持有 SecurityContext 的静态工具类。支持三种策略：MODE_THREADLOCAL（默认，每个线程独立）、MODE_INHERITABLETHREADLOCAL（子线程可继承）、MODE_GLOBAL（全应用共享）。Web 应用使用默认的 ThreadLocal 策略。
_Avoid_: 安全容器

### Filter 链

**FilterChain（过滤器链）**:
由多个 Filter 组成的执行序列。请求依次经过每个 Filter，每个 Filter 可以检查、修改或拒绝请求。
_Avoid_: 拦截器链（那是 Spring MVC 的概念）

**DelegatingFilterProxy**:
Servlet 容器注册的入口 Filter，将请求委托给 Spring 管理的 FilterChainProxy。它是 Servlet 世界和 Spring 世界的桥梁。

**FilterChainProxy**:
Spring Security 的核心代理，负责创建和管理一条或多条 SecurityFilterChain。根据请求 URL 匹配对应的 chain。

**SecurityFilterChain**:
一条具体的 Filter 链，包含按顺序排列的 Filter。由 HttpSecurity 配置构建。一个应用可以有多条 chain，匹配不同的 URL 模式。

**BasicAuthenticationFilter**:
解析 HTTP Basic 认证头（`Authorization: Basic ...`），提取用户名密码后调用 AuthenticationManager 验证。没有凭据时不拒绝，只是放行。

**AuthorizationFilter**:
FilterChain 的最后一道门。读取 `.authorizeHttpRequests()` 中定义的 URL-权限规则，不匹配则抛出 AccessDeniedException。

**ExceptionTranslationFilter**:
捕获 AuthorizationFilter 等后续 Filter 抛出的安全异常，将 AuthenticationException 转为 401，AccessDeniedException 转为 403。

**AnonymousAuthenticationFilter**:
当 SecurityContext 为空（无认证信息）时，设置一个匿名用户身份（ROLE_ANONYMOUS），避免后续代码判空。

**SecurityContextPersistenceFilter**:
管理 SecurityContext 的生命周期。请求开始时恢复 SecurityContext（从 Session 或创建新的），请求结束时持久化并清除线程上的 SecurityContext。无状态模式（STATELESS）下跳过持久化。

**OncePerRequestFilter**:
Spring 提供的 Filter 基类，保证每个请求只执行一次 doFilterInternal()。即使请求被 forward 或 include，也不会重复执行。编写自定义安全 Filter 的首选基类。
_Avoid_: 直接实现 javax.servlet.Filter（需要自己处理重复执行问题）

**addFilterBefore / addFilterAfter / addFilterAt**:
HttpSecurity 提供的三个方法，用于将自定义 Filter 插入到 FilterChain 的指定位置。addFilterBefore(filter, X.class) 把 filter 放在 X 之前；addFilterAfter 放在 X 之后；addFilterAt 放在 X 的位置（同一阶段）。JWT Filter 通常用 addFilterBefore 插入到 UsernamePasswordAuthenticationFilter 之前。

**HttpSecurity**:
Spring Security 的 DSL 构建器。每个配置方法（.csrf()、.httpBasic()、.authorizeHttpRequests()）对应向 FilterChain 添加或移除特定的 Filter。build() 时组装为 SecurityFilterChain。

### 认证组件

**AuthenticationManager**:
认证入口接口，接收 Authentication 对象（含凭据），返回认证成功的 Authentication（含权限信息）。通常实现是 ProviderManager。

**AuthenticationProvider**:
AuthenticationManager 的实际执行者。DaoAuthenticationProvider 是最常用的实现，调用 UserDetailsService 加载用户、用 PasswordEncoder 比对密码。

**UserDetailsService**:
从数据库加载用户信息的接口。只有一个方法：`loadUserByUsername(String)`，返回 UserDetails 对象。

**UserDetails**:
Spring Security 对用户信息的抽象，包含用户名、密码、权限集合。可以理解为「数据库用户表的一行记录的安全视图」。

**Authentication（认证对象）**:
Spring Security 的核心数据对象，承载一次认证的全部信息。认证前包含 principal（用户名）、credentials（密码）、authenticated=false；认证后包含 principal（UserDetails）、credentials=null（已清除）、authorities（权限集合）、authenticated=true。
_Avoid_: 认证信息、用户凭证

**ProviderManager**:
AuthenticationManager 的默认实现。内部维护一个 AuthenticationProvider 列表，逐个尝试认证，第一个成功即返回。支持多种认证方式共存（用户名密码 + JWT + LDAP）。

**DaoAuthenticationProvider**:
AuthenticationProvider 最常用的实现。认证流程：调用 UserDetailsService 加载用户 → 调用 PasswordEncoder 比对密码 → 成功则构建已认证的 Authentication。

**PasswordEncoder**:
密码编码与比对接口。`encode(明文)` 生成哈希，`matches(明文, 哈希)` 验证密码。生产环境使用 BCryptPasswordEncoder。
_Avoid_: 加密器（BCrypt 是哈希，不是加密，不可逆）

**BCryptPasswordEncoder**:
PasswordEncoder 的 BCrypt 实现。每次 encode 结果不同（随机 salt），但 matches 能正确比对。内置 cost factor 控制计算成本，防暴力破解。

**UsernameNotFoundException**:
UserDetailsService.loadUserByUsername() 找不到用户时抛出的异常。DaoAuthenticationProvider 会将其包装为 BadCredentialsException，对外统一返回「用户名或密码错误」。

**BadCredentialsException**:
密码不匹配或用户名不存在时抛出的异常。最终被 ExceptionTranslationFilter 捕获，转为 401 响应。

### MVC 集成

**@AuthenticationPrincipal**:
Spring MVC 注解，用于 Controller 方法参数。自动从 SecurityContext 中提取 Authentication.principal 并注入。比手动调用 SecurityContextHolder 更简洁。

### 授权组件

**AuthorizationManager**:
授权决策接口，判断已认证的 Authentication 是否有权限访问某个受保护的资源。

**RBAC（Role-Based Access Control）**:
基于角色的访问控制模型。核心思想：权限不直接分配给用户，而是分配给角色，角色再分配给用户。三个实体（用户、角色、权限）通过两个关系表（用户-角色、角色-权限）实现多对多映射。
_Avoid_: 权限管理（太模糊）

**GrantedAuthority**:
Spring Security 对「权限」的抽象接口，只有一个方法 `getAuthority()` 返回字符串。角色（ROLE_ADMIN）和权限（user:read）都是 GrantedAuthority。Spring Security 不严格区分两者，区分方式是约定：以 ROLE_ 开头的视为角色。

**SimpleGrantedAuthority**:
GrantedAuthority 的最常用实现。构造时传入一个字符串（如 "ROLE_ADMIN" 或 "user:read"），getAuthority() 直接返回该字符串。

**hasRole() vs hasAuthority()**:
HttpSecurity 和 @PreAuthorize 中的两种权限检查方式。hasRole("ADMIN") 底层自动加 ROLE_ 前缀去匹配；hasAuthority("user:read") 精确匹配字符串。角色用 hasRole，细粒度权限用 hasAuthority。

**authorizeHttpRequests()**:
HttpSecurity 的 DSL 方法，用于声明 URL 级访问控制规则。内部维护一个规则列表（RequestMatcher + AuthorizationManager），请求按顺序匹配，第一条命中的规则决定放行或拒绝。规则按书写顺序匹配，先匹配的优先。

**requestMatchers()**:
authorizeHttpRequests() 内的 URL 匹配方法。支持路径模式（如 /api/users/**）和 HTTP 方法（如 HttpMethod.GET）。匹配的请求应用后续的访问条件（permitAll、hasRole 等）。

**AuthenticationEntryPoint**:
处理未认证请求（401）的接口。当 SecurityContext 为空且请求受保护资源时触发。前后端分离项目通常实现为返回 JSON 格式的 401 响应。

**AccessDeniedHandler**:
处理已认证但权限不足（403）的接口。当用户已登录但 AuthorizationFilter 拒绝时触发。前后端分离项目通常实现为返回 JSON 格式的 403 响应。

**AccessDeniedException**:
AuthorizationFilter 判定权限不足时抛出的异常。被 ExceptionTranslationFilter 捕获后，根据 Authentication 是否存在，分别调用 AccessDeniedHandler（403）或 AuthenticationEntryPoint（401）。

### 方法级安全

**@EnableMethodSecurity**:
开启方法级鉴权的注解。加在 SecurityConfig 类上后，Spring 会创建 MethodSecurityInterceptor（Spring Security 6.x 中为 MethodAuthorizationInterceptor），拦截所有被 @PreAuthorize / @PostAuthorize 标注的方法。不加这个注解，方法上的安全注解不生效。

**@PreAuthorize**:
方法执行前的鉴权注解。接收一个 SpEL 表达式，方法调用前先评估表达式，结果为 false 则抛出 AccessDeniedException。支持 hasRole()、hasAuthority()、#参数名 引用方法参数、authentication 引用当前用户。比 URL 级鉴权更精细——可以控制到「哪个用户能操作哪条数据」。

**@PostAuthorize**:
方法执行后的鉴权注解。方法正常执行完毕后评估 SpEL 表达式，结果为 false 则抛出 AccessDeniedException。特殊之处：可以访问 returnObject 变量（方法的返回值），用于「根据返回结果决定是否有权限」的场景，比如用户只能查看自己的信息。

**SpEL（Spring Expression Language）**:
Spring 的统一表达式语言，在安全注解中用于编写鉴权逻辑。安全上下文中可用的变量：authentication（当前 Authentication 对象）、principal（Authentication.principal）、#参数名（方法参数值）。还支持 @beanName.method() 语法调用 Spring 容器中的 Bean 方法，实现自定义鉴权逻辑。

**MethodSecurityInterceptor**:
方法级鉴权的底层实现机制（Spring Security 6.x 中为 MethodAuthorizationInterceptor）。基于 AOP 代理，在方法调用前后织入鉴权逻辑。@EnableMethodSecurity 触发其注册。和 FilterChain 是不同层面的拦截——FilterChain 在 Servlet 层拦截 HTTP 请求，MethodSecurityInterceptor 在 Spring Bean 层拦截方法调用。

### 全局异常处理

**两个异常战场**:
安全异常发生在两个不同的层面。FilterChain 层（JWT 无效、URL 鉴权失败）的异常由 ExceptionTranslationFilter 捕获，交给 AuthenticationEntryPoint 或 AccessDeniedHandler 处理。Controller 层（@PreAuthorize 失败、业务异常）的异常由 @RestControllerAdvice 捕获。两者返回统一格式的 JSON 响应。

**@RestControllerAdvice**:
Spring MVC 的全局异常处理注解。结合 @ExceptionHandler 方法，统一捕获 Controller 层抛出的异常。安全异常的两个战场中，这是 Controller 层的武器——处理 @PreAuthorize 失败、业务异常、参数校验异常等。前端类比：相当于 axios 拦截器 + Vue 的 app.config.errorHandler。

**@ExceptionHandler**:
标注在 @RestControllerAdvice 类中的方法上，声明该方法处理哪种异常类型。一个 Advice 类可以有多个 Handler 方法，分别处理不同的异常（AccessDeniedException → 403、AuthenticationException → 401、Exception → 500 兜底）。

**AuthenticationException 体系**:
Spring Security 认证异常的基类。子类包括 BadCredentialsException（凭据错误）、UsernameNotFoundException（用户不存在）、LockedException（账户锁定）、DisabledException（账户禁用）、AccountExpiredException（账户过期）。所有认证异常最终被转为 401 响应。

### 安全基础设施

**SecurityUtils**:
封装 SecurityContext 操作的工具类。提供 getCurrentUsername()、getCurrentUserId()、hasRole()、hasAuthority() 等静态方法，让业务代码不需要直接和安全框架耦合。前端类比：相当于封装了 getCurrentUser() 从 Pinia store 读取用户信息的工具函数。

**CustomUserDetails**:
扩展 Spring Security 默认 UserDetails 的自定义类。默认 UserDetails 只有 username/password/authorities，不含业务字段（如 userId）。通过实现 UserDetails 接口，把 userId 等业务信息存入 principal，JWT Filter 每次请求都能从 SecurityContext 中取到。

**CORS（Cross-Origin Resource Sharing）**:
浏览器的安全机制，限制网页向不同域的 API 发送请求。前后端分离项目必须在后端配置 CORS。Spring Security 中通过 `.cors(Customizer.withDefaults())` 启用，配合 WebMvcConfigurer 的 `addCorsMappings()` 定义允许的来源、方法和头部。关键点：CORS 配置必须在 Security 中做，否则 OPTIONS 预检请求会被 FilterChain 拦截。

**CSRF（Cross-Site Request Forgery）与 JWT**:
CSRF 攻击依赖浏览器自动携带 Cookie。JWT 方案中 token 存在 JavaScript 变量（非 Cookie），不受 CSRF 影响，因此可以关闭 CSRF 保护（`csrf.disable()`）。但如果 Refresh Token 存在 httpOnly Cookie 中，则仍需 CSRF 保护。

**安全响应头**:
Spring Security 默认添加的 HTTP 响应头，包括 X-Content-Type-Options（防 MIME 嗅探）、X-Frame-Options（防点击劫持）、X-XSS-Protection（XSS 过滤）、Cache-Control（防敏感数据缓存）。这些是 Spring Security 的默认行为，无需额外配置。

### 自动配置

**SecurityAutoConfiguration**:
Spring Boot 的自动配置类。当 classpath 检测到 Spring Security 的 jar 时，自动注册默认的 SecurityFilterChain、内存用户和 HTTP Basic 认证。一旦用户定义了自己的 SecurityFilterChain Bean，该自动配置退出。

**HttpBasic Authentication**:
最简单的 HTTP 认证方式。每次请求在 Header 中携带 `Authorization: Basic base64(user:password)`。适合开发调试，不适合生产环境（密码仅 Base64 编码，非加密）。

### SecurityContext 进阶

**DelegatingSecurityContextAsyncTaskExecutor**:
Spring 提供的 AsyncTaskExecutor 包装器。在提交任务时捕获当前线程的 SecurityContext，在子线程执行任务前恢复，执行完毕后清除。用于让 @Async 方法能访问 SecurityContext。前端类比：相当于封装了 setTimeout，在回调执行前自动注入全局状态。
_Avoid_: 异步安全上下文传递器（直接用英文名）

**DelegatingSecurityContextExecutor**:
与 DelegatingSecurityContextAsyncTaskExecutor 类似的包装器，但用于普通的 java.util.concurrent.Executor。适用于 CompletableFuture.supplyAsync() 等使用自定义 Executor 的场景。包装 ForkJoinPool.commonPool() 即可让 CompletableFuture 中的 SecurityContext 可用。

**TaskDecorator**:
Spring 的 TaskExecutor 装饰器接口。在任务执行前和执行后做自定义操作。DelegatingSecurityContextAsyncTaskExecutor 底层就是通过 TaskDecorator 实现 SecurityContext 的捕获和恢复。也可以自己实现 TaskDecorator 来处理 MDC（日志上下文）、Locale 等其他线程绑定数据的传递。

**虚拟线程与 SecurityContext**:
Java 21+ 的虚拟线程（Virtual Threads）改变了线程模型但不变 SecurityContext 的规则。每个虚拟线程仍有自己的 ThreadLocal，SecurityContext 仍然绑定在当前线程。跨线程传递仍需手动处理。开启方式：spring.threads.virtual.enabled=true（Spring Boot 3.2+）。

### 安全问题排查

**Security 调试日志**:
通过 `logging.level.org.springframework.security=DEBUG` 开启。输出每个请求经过的 Filter 链、认证决策过程、授权结果。是排查安全问题的第一手段。前端类比：相当于 Chrome DevTools 的 Network 面板，但只显示安全相关的请求处理链路。

**安全配置 Checklist**:
项目上线前的逐项检查清单。核心项包括：JWT Secret 环境变量管理、Token 有效期合理、BCrypt 密码加密、CSRF 关闭（JWT 方案）、CORS 在 Security 层配置、permitAll 白名单完整、两个异常战场 JSON 响应统一、ROLE_ 前缀约定一致、@EnableMethodSecurity 已加。

**ROLE_ 前缀约定**:
Spring Security 中角色和权限的命名约定。hasRole("ADMIN") 底层自动加 ROLE_ 前缀匹配 ROLE_ADMIN；hasAuthority("admin") 精确匹配 admin。两者不等价。团队必须统一选择一种方案：要么全部用 ROLE_ 前缀配合 hasRole，要么全部不用前缀配合 hasAuthority。混用是 403 问题的最常见原因。

### 本工作区的约定

在本课程中，「权限」始终指 Authorization 层面的访问控制，不泛指安全能力。「登录」等同于 Authentication 过程。「角色」和「权限」是 RBAC 模型中的两个层级——角色是权限的集合。
