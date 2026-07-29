# Mission: Docker 从入门到精通

## Why
作为 Spring Boot 后端开发工程师，Docker 是日常开发、测试和部署中不可或缺的工具。需要系统掌握 Docker 容器技术，能够熟练编写 docker-compose.yml 编排多服务应用，理解容器化最佳实践，避免常见陷阱，为后续微服务架构和云原生开发打下坚实基础。

## Success looks like
- 能独立编写高质量的 Dockerfile，理解镜像分层原理和优化技巧
- 能熟练编写 docker-compose.yml，管理多服务应用的依赖关系、网络和数据卷
- 能理解 Docker 的核心概念：镜像、容器、网络、存储卷、命名空间、cgroups
- 能运用 Docker 最佳实践：.dockerignore、多阶段构建、非 root 用户运行、健康检查
- 能排查常见的 Docker 问题：端口冲突、网络不通、数据持久化失败、权限问题
- 能将 Spring Boot 应用容器化，并配置数据库、Redis 等依赖服务的容器化环境
- 能理解容器与虚拟机的本质区别，知道何时该用 Docker、何时不该用

## Constraints
- 已有基础 Docker 命令使用经验（docker run、docker ps 等）
- 对 docker-compose.yml 语法不熟悉，需要系统学习
- 不了解 Docker 最佳实践和常见陷阱
- 前端背景（Vue+React），可以用前端概念类比帮助理解
- 已完成 SQL 课程，熟悉 MySQL；正在学习 Spring Boot
- 使用中文教学
- 不需要从零开始讲 Linux 基础，聚焦 Docker 本身

## Out of scope
- Kubernetes 容器编排（后续单独学习）
- CI/CD 流水线集成（Jenkins、GitLab CI 等）
- 云平台容器服务（AWS ECS、阿里云 ACK 等）
- Docker Swarm 集群模式
- 底层内核机制的深入源码分析（如 namespace/cgroup 的内核实现）
