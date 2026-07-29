# Vite 深度精通 - 学习路线图

## L1: 全景与基础配置
**目标**: 建立 Vite 的心智模型，理解它为什么存在、解决了什么问题

**课程内容**:
- 前端构建工具的演进（脚本标签 → webpack → Vite）
- Vite 的核心理念：利用浏览器原生 ESM
- 基本配置速览（vite.config.ts 核心选项）
- 从 webpack 到 Vite 的思维转换

**掌握标准**: 能向同事解释"Vite 为什么比 webpack 快"

---

## L2: 开发服务器与模块系统 ⭐ 核心
**目标**: 理解 Vite 开发模式的底层机制

**课程内容**:
- 原生 ESM 加载机制：浏览器如何请求和解析模块
- 依赖预构建：为什么需要、esbuild → Oxc 的演进
- Module Graph 模块图：Vite 如何追踪模块依赖关系
- HMR 热更新：精确替换的边界算法
- 中间件管线：请求如何被处理和转换

**掌握标准**: 能画出 Vite 开发服务器的请求处理流程图，能解释 HMR 为什么是毫秒级

---

## L3: 生产构建与 Rolldown 引擎 ⭐ 核心
**目标**: 理解生产构建的完整流程，掌握 Rolldown 的核心概念

**课程内容**:
- 从 Rollup 到 Rolldown：为什么需要 Rust 重写
- Rolldown 引擎架构：AST 解析、Tree-shaking、代码生成
- 构建流程全览：入口解析 → 依赖图 → Tree-shaking → 分包 → 产物生成
- CSS 处理管线：Lightning CSS 的角色
- 资源哈希与长期缓存策略

**掌握标准**: 能解释 Tree-shaking 的工作原理，能说明 Rolldown 相比 Rollup 的架构差异

---

## L4: 插件系统深入 ⭐ 核心
**目标**: 能独立编写生产级 Vite 插件

**课程内容**:
- 插件 Hook 生命周期全景图
- 通用 Hook（Rollup 兼容）：resolveId → load → transform
- Vite 专属 Hook：config、configureServer、transformIndexHtml、handleHotUpdate
- enforce 与 apply：插件执行顺序控制
- 实战：编写一个自定义插件（从简单到复杂）
- 插件调试与测试

**掌握标准**: 能手写一个包含 resolveId + transform + configureServer 的完整插件

---

## L5: 构建优化与性能调优 ⭐ 核心
**目标**: 能诊断和解决真实项目中的构建性能问题

**课程内容**:
- 分包策略：manualChunks、dynamic import、按路由/功能拆分
- Tree-shaking 深入：sideEffects、pure annotations、常见失效原因
- 预加载策略：modulepreload、CSS 拆分
- 构建分析：rollup-plugin-visualizer、产物体积分析
- 开发体验优化：server.warmup、依赖预构建配置
- 性能诊断清单：从冷启动到 HMR 到 CI 构建

**掌握标准**: 能对一个中型项目进行完整的构建优化，给出优化前后的数据对比

---

## L6: 高级主题与生态
**目标**: 了解 Vite 的前沿特性和生态全貌

**课程内容**:
- Environment API：多环境（Client/SSR/Custom）隔离
- SSR 支持：ModuleRunner 与流式渲染
- 框架集成：Vite 如何支撑 Nuxt/Astro/SvelteKit 等
- Vite 生态：vite-plugin-* 精选插件
- 未来方向：Bundled Dev Mode、更多 Rust 化

**掌握标准**: 能理解 Vite 生态的全貌，能评估新插件和新技术的成熟度

---

## L7: 插件源码剖析：vite-aliases 🔌 插件专题
**目标**: 通过一个"小而美"的插件，掌握 Vite 插件的最小实现模式

**课程内容**:
- 单 Hook 注入模式：只使用 config Hook 注入 resolve.alias
- Generator 类设计：三个并行数据结构（aliases/paths/directories）的同步维护
- fast-glob 目录扫描与别名生成算法
- chokidar 文件监听与运行时别名限制
- comment-json 实现 TypeScript 集成（保留注释、检测缩进）

**掌握标准**: 能手写一个只使用 config Hook 的配置注入型插件

---

## L8: 插件源码剖析：unplugin-auto-import 🔌 插件专题
**目标**: 理解生态级插件的三层架构（引擎 + 插件 + 适配器）

**课程内容**:
- Unplugin 跨构建工具适配：通用 Hook → Vite/webpack/Rollup 翻译
- unimport 引擎：正则扫描 + 上下文过滤的标识符检测策略
- Preset（声明式映射表）与 Resolver（命令式查询函数）的混合设计
- DTS 自动生成：declare global + typeof import() 的类型桥梁
- 性能优化：大正则粗筛 + 模块缓存

**掌握标准**: 能解释 auto-import 的完整数据流，能编写自定义 Resolver

---

## L9: 插件源码剖析：unplugin-icons 🔌 插件专题
**目标**: 掌握虚拟模块和编译器抽象两个高级模式

**课程内容**:
- 虚拟模块：resolveId + load 组合生成"不存在的文件"
- Iconify 生态：200+ 图标集的统一数据格式
- 编译器系统：11 种框架的 SVG → 组件代码转换
- 三级自定义体系：全局配置 → iconCustomizer → URL 查询参数
- 插件联动：IconsResolver 让 auto-import 识别图标组件

**掌握标准**: 能实现一个基于虚拟模块的插件，能设计跨框架的编译器抽象

---

## 学习建议

1. **L1 可以快速过**：你已经有 webpack 经验，很多概念是相通的
2. **L2-L5 是重点**：这四课覆盖了日常工作中 80% 的构建知识
3. **每课都有实战**：不只是看，要动手写代码
4. **带着问题学**：想想你当前项目的构建有什么痛点，带着问题来
