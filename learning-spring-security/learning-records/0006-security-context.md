# SecurityContext 生命周期与获取用户模式

通过第 5 课，用户理解了 SecurityContext 的完整生命周期：请求开始时由 SecurityContextHolderFilter 创建，认证时由 AuthenticationFilter 填充，业务处理时通过 SecurityContextHolder 可访问，请求结束时由 SecurityContextPersistenceFilter 清除。关键认知：清除是必须的，因为 Tomcat 线程复用，不清除会导致认证泄漏；ThreadLocal 策略不会自动传递到子线程，异步场景需要在主线程先捕获用户信息通过参数传递；获取当前用户有三种方式，工程实践推荐封装 SecurityUtils 工具类。用户开始从「理解框架」过渡到「在业务代码中使用框架」。
