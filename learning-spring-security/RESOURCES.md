# Spring Security 学习资源

## Knowledge

- [Spring Security 官方参考文档](https://docs.spring.io/spring-security/reference/servlet/authentication/index.html)
  最权威的一手资料。重点阅读 Servlet 部分的 Architecture 和 Authentication 章节。用于：理解 FilterChain、SecurityContext、AuthenticationManager 的官方定义。

- [Spring Security 6 Architecture, Real-World Implementation (Medium)](https://medium.com/@iiizmkarim/spring-security-6-architecture-real-world-implementation-and-best-practices-75c0a514c65e)
  对 Spring Security 6 架构的系统性梳理，含实际代码示例。用于：快速建立全局视图。

- [Spring Security 过滤器链的精简与自定义优化 (CSDN)](https://m.blog.csdn.net/qq_41187124/article/details/157619387)
  深入分析 FilterChain 的内部运作。用于：理解一个请求经过哪些 Filter、每个 Filter 的职责。

- [Spring Security Filter 架构总结 (cnblogs)](https://www.cnblogs.com/autowin/p/20342835)
  对 Filter 架构的可视化总结。用于：配合官方文档理解 Filter 链的组装过程。

- [彻底搞懂 RBAC 权限模型：Spring Boot 3.4 企业级权限系统从零搭建 (CSDN)](https://m.blog.csdn.net/2601_94871597/article/details/159043170)
  完整的 RBAC 实战教程，含数据库设计。用于：第 7-9 课的 RBAC 实战参考。

- [最新 Spring Security 实战教程（三）底层原理解析 (CSDN)](https://m.blog.csdn.net/lhmyy521125/article/details/146057398)
  系列教程，从原理到实战。用于：补充 FilterChain 初始化流程的理解。

- [最新 Spring Security 实战教程（五）基于数据库的动态用户认证 (CSDN)](https://m.blog.csdn.net/lhmyy521125/article/details/146305102)
  传统 RBAC 角色模型实战。用于：UserDetailsService 的数据库实现参考。

- [Spring Security 权威指南（0）起航篇 (知乎)](https://zhuanlan.zhihu.com/p/1937927266198878014)
  知乎专栏系列，系统性较强。用于：中文语境下的补充阅读。

- [一个登录请求，跑了 11 个过滤器 (头条)](https://m.toutiao.com/article/7656980639429706276/)
  以登录请求为例，逐步拆解 11 个 Filter。用于：第 3 课 FilterChain 深入理解。

## Wisdom (Communities)

- [Spring 官方论坛 (GitHub Discussions)](https://github.com/spring-projects/spring-security/discussions)
  直接向 Spring Security 团队提问和查看已有讨论。用于：遇到框架级问题时查找答案。

- [Stack Overflow - spring-security tag](https://stackoverflow.com/questions/tagged/spring-security)
  最活跃的 Q&A 社区。用于：排查具体报错信息。

## Gaps

- 缺少高质量的 Spring Security 6 + MyBatis-Plus 的完整实战教程（大多数教程用 JPA）
- 中文社区对 Spring Security 底层原理（如 DelegatingFilterProxy → FilterChainProxy → HttpSecurity 的组装过程）的讲解不够深入
