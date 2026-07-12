# Authentication 认证流程四层委托

通过第 4 课，用户理解了认证流程的四层委托结构：AuthenticationFilter（提取凭据）→ ProviderManager（调度 Provider）→ DaoAuthenticationProvider（协调认证逻辑）→ UserDetailsService + PasswordEncoder（查库 + 比对密码）。关键认知：Authentication 对象在认证前后有不同的状态（principal 从字符串变为 UserDetails，credentials 认证后被清除）；ProviderManager 支持多个 Provider 共存，每种认证方式独立；DaoAuthenticationProvider 将「用户名不存在」也包装为 BadCredentialsException 防止枚举攻击。用户开始从数据库加载用户信息，为后续 JWT 和 RBAC 课程打下基础。
