# 默认行为与自动配置互斥机制

通过第 2 课的动手实验，用户验证了 Spring Security 的两个关键机制：一是加依赖即生效——SecurityAutoConfiguration 自动保护所有接口、生成内存用户、启用 HTTP Basic 认证；二是自定义 SecurityFilterChain Bean 后自动配置退出，默认用户消失。这意味着从第 4 课开始，用户需要自己定义用户信息来源（数据库），不再有「兜底」的内存用户。
