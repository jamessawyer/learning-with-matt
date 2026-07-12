# Maven 课程笔记

## 学习者画像

- 高级前端工程师，精通 npm/yarn/pnpm 生态
- 正在学习 Java/Spring Boot 后端
- 擅长通过前端概念类比理解后端概念
- 目标：独立搭建微服务项目，Maven 是必须掌握的基础工具

## 教学策略

- 每课以「前端 → 后端」类比开场，降低认知门槛
- 先建立直觉（这是什么），再讲机制（怎么工作），最后动手（怎么用）
- 每课配一个可在终端执行的实操练习
- 代码示例优先使用 Spring Boot 项目场景

## 课程大纲（12 课）

### 第一部分：地基 — Maven 是什么（第 1-3 课）

**第 1 课：Maven 全景图 — 从 npm 到 Maven**
- Maven 在 Java 生态中的位置
- 核心概念对照表：pom.xml ↔ package.json, groupId/artifactId ↔ scope/name, repository ↔ registry
- Maven 的三大核心职责：依赖管理、构建标准化、项目结构约定
- 安装 Maven，创建第一个项目
- 实操：`mvn archetype:generate` 创建项目，观察目录结构

**第 2 课：POM 深度解析 — 读懂 pom.xml**
- POM 的 XML 结构与层级关系
- 核心标签逐一讲解：project, modelVersion, parent, properties, dependencies, build, plugins, modules
- Super POM：所有 POM 的"父亲"
- `mvn help:effective-pom` 查看合并后的完整配置
- 实操：解读一个真实 Spring Boot 项目的 pom.xml

**第 3 课：依赖管理 — 像 pnpm 一样思考**
- Maven 坐标（GAV）详解
- 依赖解析流程：本地仓库 → 中央仓库 → 远程仓库
- 传递依赖与依赖树（`mvn dependency:tree`）
- 依赖冲突排查：exclusions、dependencyManagement
- BOM（Bill of Materials）模式：Spring Boot BOM 是如何工作的
- 实操：手动制造一个依赖冲突并解决它

### 第二部分：核心机制 — Maven 怎么工作（第 4-6 课）

**第 4 课：构建生命周期 — 从 mvn compile 到 mvn deploy**
- 三条内置生命周期：clean、default、site
- 23 个 phase 详解（重点掌握 8 个核心 phase）
- 每个 phase 绑定了哪些默认插件
- 命令与 phase 的关系：`mvn package` 实际执行了哪些 phase？
- 实操：观察一次完整构建的完整 phase 流转

**第 5 课：仓库与 settings.xml — 你的 .npmrc 进阶版**
- 三类仓库：local、central、remote
- settings.xml 详解：mirrors、servers、profiles、proxies
- 配置阿里云镜像加速（类比 npm 配置 taobao 镜像）
- 仓库认证配置
- 实操：配置国内镜像，对比下载速度

**第 6 课：依赖作用域与可选依赖**
- 六种 scope 详解：compile、provided、runtime、test、system、import
- 用前端类比理解 scope：dependencies vs devDependencies vs peerDependencies
- optional 依赖与条件加载
- 实操：分析 Spring Boot Starter 的 scope 设计

### 第三部分：插件系统 — Maven 的超能力（第 7-8 课）

**第 7 课：插件机制 — Maven 的 npm scripts**
- 插件是什么：Maven 构建过程中的"函数"
- 核心插件三剑客：maven-compiler-plugin、maven-surefire-plugin、maven-jar-plugin
- 插件绑定到 phase 的机制
- 插件配置：configuration 标签的写法
- 实操：配置 compiler-plugin 指定 Java 版本，配置 surefire 跳过特定测试

**第 8 课：常用插件实战**
- maven-resources-plugin：资源文件处理
- maven-shade-plugin：fat jar 打包（类比 webpack bundle）
- maven-assembly-plugin：自定义打包格式
- build-helper-maven-plugin：添加额外源码目录
- exec-maven-plugin：在构建中执行命令（类比 npm postinstall 钩子）
- 实操：用 shade-plugin 打出可执行 fat jar

### 第四部分：多模块项目 — 从单页应用到 Monorepo（第 9-10 课）

**第 9 课：多模块项目 — Maven 的 Monorepo**
- 为什么需要多模块（类比 monorepo 的优势）
- parent + modules 结构
- 继承 vs 聚合：两种父模块模式
- dependencyManagement 统一版本管理
- properties 继承与覆盖
- 实操：将一个单模块项目拆分为 api / service / dao 三层

**第 10 课：模块间依赖与构建顺序**
- reactor 机制：Maven 如何计算构建顺序
- 模块间依赖的传递规则
- 公共依赖提取到父 POM
- 版本属性统一管理（${revision} 占位符）
- 实操：为多模块项目添加一个 common 模块

### 第五部分：高级技巧 — 成为 Maven 高手（第 11-12 课）

**第 11 课：Profiles 与多环境构建**
- Profile 是什么：条件化的配置覆盖
- 激活方式：命令行、JDK 版本、OS、文件存在、属性值
- 典型场景：dev / test / prod 环境切换
- Profile 与 properties 的配合
- 实操：为 Spring Boot 项目配置三套 profile

**第 12 课：Maven 最佳实践与常见问题排查**
- 项目结构最佳实践
- 版本号管理规范（SNAPSHOT、RELEASE、语义化版本）
- 常见报错排查指南（依赖找不到、版本冲突、插件执行失败）
- 性能优化：并行构建、离线模式、增量编译
- 从 Maven 到 Gradle：何时考虑迁移
- 实操：综合演练 — 从零搭建一个完整的 Spring Boot 多模块项目

## 课程进度追踪

| 课号 | 标题 | 状态 | 日期 |
|------|------|------|------|
| 01 | Maven 全景图 — 从 npm 到 Maven | ✅ 已完成 | 2026-07-12 |
| 02 | POM 深度解析 | ✅ 已完成 | 2026-07-12 |
| 03 | 依赖管理 | ✅ 已完成 | 2026-07-12 |
| 04 | 构建生命周期 | ✅ 已完成 | 2026-07-12 |
| 05 | 仓库与 settings.xml | ✅ 已完成 | 2026-07-12 |
| 06 | 依赖作用域与可选依赖 | ✅ 已完成 | 2026-07-12 |
| 07 | 插件机制 | ✅ 已完成 | 2026-07-12 |
| 08 | 常用插件实战 | ✅ 已完成 | 2026-07-13 |
| 09 | 多模块项目 | ✅ 已完成 | 2026-07-13 |
| 10 | 模块间依赖与构建顺序 | ✅ 已完成 | 2026-07-13 |
| 11 | Profiles 与多环境构建 | ✅ 已完成 | 2026-07-13 |
| 12 | 最佳实践与问题排查 | ✅ 已完成 | 2026-07-13 |
