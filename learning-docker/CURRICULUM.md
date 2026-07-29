# Docker 课程规划

从基础概念到最佳实践，系统掌握 Docker 容器技术。课程分为 6 个阶段，每课聚焦一个核心主题。

---

## 第一阶段：容器核心概念（3 课）

**目标**：理解 Docker 的底层原理，建立正确的容器心智模型。

### 第 1 课：Docker 核心概念与架构
- 容器 vs 虚拟机：本质区别是什么？
- Docker 架构：Docker Engine、Docker Daemon、Docker CLI
- 镜像（Image）与容器（Container）的关系
- 前端类比：镜像 ≈ npm 包，容器 ≈ 运行中的 Node 进程
- **深度内容**：容器背后的 Linux 技术 —— 命名空间（隔离）与 cgroups（限制），联合文件系统（UnionFS）

### 第 2 课：镜像分层与存储
- 镜像的分层结构：每一层是什么？
- 联合文件系统（UnionFS）的工作原理
- Copy-on-Write（写时复制）机制
- 镜像缓存与层共享
- **深度内容**：如何查看和分析镜像层？为什么层数影响性能？overlay2 驱动的工作流程

### 第 3 课：容器生命周期管理
- 容器的创建、启动、停止、删除全流程
- 容器状态机：created → running → paused → exited → dead
- docker run 的完整参数解析：-d、-p、-v、-e、--name、--rm
- 前台运行 vs 后台运行：PID 1 问题
- **深度内容**：容器为什么是"临时"的？容器的不可变性与一次性原则

---

## 第二阶段：Dockerfile 编写（3 课）

**目标**：掌握 Dockerfile 的编写技巧，能构建高效、安全的镜像。

### 第 4 课：Dockerfile 基础指令
- 核心指令详解：FROM、RUN、COPY、ADD、WORKDIR、EXPOSE、CMD、ENTRYPOINT
- CMD vs ENTRYPOINT 的区别与协作
- ARG vs ENV 的区别
- 前端类比：Dockerfile ≈ webpack 配置，镜像 ≈ 构建产物
- **深度内容**：shell 格式 vs exec 格式，信号传递与进程管理

### 第 5 课：多阶段构建与镜像优化
- 多阶段构建（multi-stage build）的原理和用法
- 构建缓存优化：指令顺序的重要性
- .dockerignore 文件的配置
- 镜像瘦身技巧：选择基础镜像、合并 RUN、清理缓存
- **深度内容**：distroless 镜像、scratch 镜像的使用场景，Alpine vs Debian vs slim 的取舍

### 第 6 课：安全与最佳实践
- 非 root 用户运行容器
- 敏感信息管理：secrets、环境变量、挂载文件
- 镜像安全扫描：trivy、docker scout
- 最小权限原则：--cap-drop、--read-only
- **深度内容**：容器逃逸的常见方式和防护措施，镜像层中的敏感信息泄露问题

---

## 第三阶段：Docker 网络与存储（3 课）

**目标**：理解 Docker 的网络模型和数据持久化机制。

### 第 7 课：Docker 网络模式
- 四种网络模式：bridge、host、none、container
- bridge 网络的工作原理：docker0 网桥
- 容器间通信：DNS 解析、自定义网络
- 前端类比：Docker 网络 ≈ 前端微服务中的服务发现
- **深度内容**：端口映射（-p）的底层实现：iptables 规则，网络命名空间与 veth pair

### 第 8 课：数据持久化
- 为什么容器数据是临时的？
- 三种数据管理方式：Volumes、Bind Mounts、tmpfs
- Volume 的生命周期管理
- 数据备份与迁移
- **深度内容**：Volume 驱动与存储后端，Bind Mount 的性能优势与安全风险

### 第 9 课：网络实战与容器编排基础
- 自定义网络创建与容器连接
- 容器间依赖启动顺序
- 环境变量传递与配置管理
- 多容器应用的启动脚本设计
- **深度内容**：容器编排的演进：手动 → docker-compose → Kubernetes

---

## 第四阶段：Docker Compose 深入（4 课）

**目标**：系统掌握 docker-compose.yml 的编写，能编排复杂的多服务应用。

### 第 10 课：Compose 基础语法
- docker-compose.yml 文件结构
- 核心配置：services、networks、volumes
- 服务定义：image、build、ports、environment、volumes
- 前端类比：docker-compose.yml ≈ package.json 的 scripts + dependencies
- **深度内容**：Compose 的版本演进：v2 → v3 的变化，Compose Specification 统一标准

### 第 11 课：服务依赖与健康检查
- depends_on 的使用与局限
- 健康检查（healthcheck）配置
- 等待策略：wait-for-it、dockerize
- 服务重启策略：restart 策略详解
- **深度内容**：健康检查的底层机制，容器编排中的"就绪"与"存活"概念

### 第 12 课：环境变量与配置管理
- environment vs env_file 的区别
- .env 文件的使用与优先级
- 变量替换与默认值语法
- secrets 在 Compose 中的使用
- **深度内容**：配置管理的最佳实践，12-Factor App 的配置原则

### 第 13 课：Compose 高级特性
- profiles：按需启动服务
- override 文件：docker-compose.override.yml
- extends：服务配置复用
- 构建与推送：build 上下文与多平台构建
- **深度内容**：Compose 的模板化技巧，如何管理多环境配置（dev/staging/prod）

---

## 第五阶段：实战项目（3 课）

**目标**：通过真实场景构建完整的容器化应用。

### 第 14 课：Spring Boot 应用容器化
- 为 Spring Boot 项目编写 Dockerfile
- 配置数据库连接、Redis 缓存
- 日志管理：stdout/stderr 与日志驱动
- 前端类比：容器化 ≈ 把前端项目打包成可部署的静态资源
- **深度内容**：JVM 在容器中的内存限制问题，-XX:MaxRAMPercentage 配置

### 第 15 课：完整开发环境搭建
- 用 docker-compose 搭建本地开发环境
- MySQL + Redis + Spring Boot + Nginx 全栈编排
- 热重载：代码修改自动重启
- 开发环境与生产环境的 Compose 配置分离
- **深度内容**：开发容器中的调试配置，远程调试 Spring Boot 应用

### 第 16 课：生产部署准备
- 镜像标签策略：语义化版本 vs latest
- 镜像推送到仓库：Docker Hub、阿里云镜像仓库
- 生产环境 Compose 配置优化
- 容器资源限制：CPU、内存
- **深度内容**：零停机部署策略，滚动更新与回滚

---

## 第六阶段：进阶技巧与排错（2 课）

**目标**：掌握 Docker 的高级技巧和常见问题排查方法。

### 第 17 课：Docker 高级技巧
- Docker BuildKit：并行构建、缓存挂载、密钥管理
- 镜像瘦身实战：从 800MB 到 100MB 的优化过程
- 容器日志管理：日志轮转、日志驱动
- Docker 上下文管理：多环境切换
- **深度内容**：BuildKit 的缓存机制，--mount=type=cache 的使用场景

### 第 18 课：常见问题排查与调试
- 容器启动失败的排查思路
- 网络不通的排查：DNS、防火墙、端口映射
- 数据丢失的排查：Volume 权限、挂载路径
- 性能问题的排查：资源限制、镜像层分析
- **深度内容**：docker inspect 的高级用法，容器内的调试工具（nsenter、strace）

---

## 学习建议

1. **动手优先**：每课都配有实际操作，不要只看理论，一定要动手敲命令
2. **循序渐进**：每个阶段建立在前一阶段基础上，建议按顺序学习
3. **善用参考文档**：遇到不确定的配置，先查 Docker 官方文档
4. **记录踩坑经验**：Docker 的坑很多，及时记录可以避免重复踩坑
5. **结合实际项目**：学到第四阶段时，尝试把自己的 Spring Boot 项目容器化

---

## 课程特色

- **前端类比**：用前端开发者熟悉的概念（npm、webpack、Node.js）类比 Docker 概念
- **最佳实践贯穿**：每课都包含"避坑指南"，总结常见错误和解决方案
- **深度内容**：每课都有"深入理解"板块，解释底层原理
- **实战驱动**：第四阶段开始全部围绕真实项目场景展开
