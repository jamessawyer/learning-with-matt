# 安全工具类与最佳实践：整合完整的安全基础设施

通过第 12 课，用户把前 11 课的零散知识整合为完整的安全基础设施。核心成果：SecurityUtils 工具类封装 SecurityContext 操作（getCurrentUsername/getCurrentUserId/hasRole/hasAuthority），业务代码不再直接依赖安全框架；CustomUserDetails 扩展 UserDetails，把 userId 存入 principal；CORS 配置在 Security 层完成（而非 @CrossOrigin），确保 OPTIONS 预检请求被放行；安全响应头由 Spring Security 默认添加；Token 管理策略（Access Token + Refresh Token + 黑名单）为生产环境做准备。用户完成了安全基础设施阶段的全部课程，具备搭建完整前后端分离认证鉴权系统的能力。
