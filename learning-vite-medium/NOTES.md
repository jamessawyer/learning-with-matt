# NOTES.md

## 用户背景
- 资深前端工程师，React/Vue/RN 熟练
- 有 SQL/数据库设计背景
- 正在学习 Spring Boot + Docker 全栈
- 正在做 Monorepo 组件库工程化课程
- Vite 使用经验：基本配置（vite.config.ts），不会写插件，不了解底层原理
- 对 Rolldown/Oxc 等 Rust 工具链感兴趣

## 教学偏好
- 中文教学
- 概念优先，先理解 Why 再看 How
- 前端类比（把构建工具概念映射到前端熟悉的概念）
- 电商场景举例
- 二八原则：聚焦核心 20%
- 喜欢 Mermaid 架构图

## 课程设计决策
- Tufte HTML 风格：经典排版，侧边注释，serif 字体
- 主题色：深靛蓝 #4338ca（Indigo），搭配暖色背景
- 六级路线图：L1 全景 → L2 开发服务器 → L3 生产构建 → L4 插件系统 → L5 优化调优 → L6 高级主题
- 重点放在 L2-L5（核心 20%），L1 和 L6 精简
- Vite 8 为基准版本（Rolldown + Oxc 架构）

## 关键知识点备忘
- Vite 8 用 Rolldown 替代了 esbuild + Rollup 双引擎
- Oxc 负责 JS/TS 转换（替代 esbuild 的转换功能）
- Lightning CSS 负责 CSS 处理
- Environment API 是 Vite 6+ 引入的多环境系统
- 插件 API 兼容 Rollup 插件生态
- `enforce: 'pre' | 'post'` 控制 Hook 执行顺序
- `apply: 'build' | 'serve'` 控制插件生效阶段
