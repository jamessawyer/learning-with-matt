# L5 学习记录 - 构建优化与性能调优

**完成日期**: 2026-07-27
**课程文件**: lessons/0005-build-optimization.html

## 核心知识点

### 分包策略
- 动态 `import()` 是分包的基础，Rolldown 自动为每个动态导入创建独立 chunk
- `build.advancedChunks.groups`（Vite 8 新 API）取代旧的 `manualChunks`
- 支持正则匹配模块路径、`minSize`/`maxSize` 控制 chunk 大小、`minModules` 设置最少模块数
- 黄金法则：初始包控制在 200KB 以下（gzip），单个 chunk 50-200KB

### Tree-shaking 失效诊断
- 四大失效场景：CJS 导入、默认导出对象、模块副作用、Barrel 文件
- CJS 导入 → 换用 ESM 版本（如 lodash-es）
- 默认导出对象 → 改为具名导出
- 副作用 → `package.json` 中 `sideEffects` 字段标记
- Barrel 文件（index.ts 聚合导出）→ 直接从子路径导入

### 预加载策略
- Vite 自动为入口 chunk 依赖生成 `<link rel="modulepreload">`
- `build.modulePreload.resolveDependencies`: `false`（默认，只预加载直接依赖）或 `'all'`（递归预加载）
- CSS 代码分割自动进行，注意避免 `@import` 全局样式导致重复打包

### 构建分析
- `rollup-plugin-visualizer`：生成交互式树状图/矩形图
- 三种模式：treemap（整体占比）、sunburst（层级关系）、network（依赖关系）
- 电商项目典型"大头"：echarts、ant-design-vue、moment.js、lodash、core-js

### 开发体验优化
- `server.warmup.clientFiles`：预热入口模块，减少首次加载延迟
- `optimizeDeps.include`：强制预构建高频依赖，解决"页面加载时闪烁"
- 预构建缓存在 `node_modules/.vite/deps`

### 性能诊断
- 冷启动：`vite --profile` 生成性能报告
- HMR：`vite --debug plugin-transform` 查看每个模块的 transform 耗时
- CI 缓存：缓存 `node_modules/.vite` 目录，减少 30-50% 构建时间
- Vite 8 特性：Rolldown 模块级持久缓存、Oxc 转换引擎、`minify: 'oxc'` 默认

## Mermaid 图（3 张）
1. 分包决策流程图（flowchart TD）
2. Tree-shaking 失效诊断图（flowchart LR）
3. 性能诊断全景图（flowchart TD + 3 个 subgraph）

## 互动测验（4 题）
1. advancedChunks API 的作用
2. Tree-shaking 失效场景识别
3. server.warmup 的功能
4. CI 环境缓存目录选择
