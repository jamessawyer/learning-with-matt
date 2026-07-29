# Mission: Vite 深度精通

## Why
作为资深前端工程师，已经能熟练使用 React/Vue/RN 开发项目，但 Vite 只停留在"能跑就行"的阶段。当项目规模增大后，构建变慢、产物变大、分包不合理等问题会逐渐暴露。深入理解 Vite 的底层原理（ESM 模块系统、Rolldown 引擎、插件机制），才能在生产环境中做出正确的构建决策，而不是靠搜索和试错。

## Success looks like
- 能解释 Vite 开发模式为什么快（原生 ESM + 按需编译 + 依赖预构建）
- 能独立编写 Vite 自定义插件（理解 Hook 生命周期、enforce/apply 语义）
- 能制定合理的分包策略（manualChunks、dynamic import、CSS 拆分）
- 能诊断和解决构建性能问题（冷启动慢、HMR 延迟、Tree-shaking 失效）
- 理解 Vite 8 + Rolldown + Oxc 的 Rust 架构变革，知道新旧版本的差异

## Constraints
- 前端资深背景：熟悉 React/Vue/RN，了解 webpack 基本概念，但不会写 webpack 插件
- 学习偏好：中文教学、概念优先、前端类比、电商场景
- 二八原则：聚焦最重要的 20% 知识，覆盖 80% 的实际场景
- 已完成 Docker 课程（18 课），Monorepo 课程（进行中）

## Out of scope
- webpack 深度对比（只在类比时简要提及）
- 从零手写构建工具（重点是理解和使用 Vite）
- 框架内部集成原理（如 React/Vue 框架自身如何与 Vite 集成，点到为止）
- 非前端构建场景（如 Rust/C++ 构建工具链）
