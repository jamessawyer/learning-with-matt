# 方法级鉴权：@PreAuthorize 与 SpEL

通过第 10 课，用户掌握了方法级鉴权的完整机制。核心认知：URL 级鉴权（authorizeHttpRequests）是粗粒度的——只能按 URL 模式匹配；方法级鉴权（@PreAuthorize）是细粒度的——可以控制到「哪个用户操作哪条数据」。@EnableMethodSecurity 是开关，开启后 Spring 创建 AOP 代理拦截标注了安全注解的方法。SpEL 表达式是鉴权逻辑的载体，可用 hasRole()、hasAuthority()、authentication 对象、方法参数（#paramName）、甚至 @beanName.method() 调用自定义 Bean。@PostAuthorize 可以访问 returnObject，实现「根据返回值决定权限」。工程实践建议：URL 级做粗粒度放行，方法级做细粒度数据权限，两者互补而非替代。用户完成了授权阶段的全部课程（第 9 课 URL 鉴权 + 第 10 课方法鉴权），接下来进入安全基础设施阶段。
