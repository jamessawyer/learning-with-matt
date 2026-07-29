# L6 学习记录 - 高级主题与生态

**完成日期**: 2026-07-27
**课程文件**: lessons/0006-advanced-topics.html

## 核心知识点

### Environment API
- Vite 6 引入（实验性），Vite 8 持续稳定化中
- 旧模式：client/ssr 两个隐式环境，`options.ssr` 布尔值区分
- 新模式：每个环境独立模块图、插件管道、构建配置，共享 HTTP 服务器
- `this.environment` 替代 `options.ssr`（未来大版本将移除旧 API）
- `applyToEnvironment` Hook 控制插件对哪些环境生效
- 支持自定义环境：edge、worker、rsc 等

### SSR 支持
- ModuleRunner 替代 `server.ssrLoadModule()`（Vite 6 引入）
- 旧 API 只能同进程执行，新 API 支持独立线程/进程/远程运行时
- SSR 开发模式：Vite 以中间件模式运行（`middlewareMode: true`）
- `ssr.noExternal`：强制不外部化（让 Vite 转换特定包）
- `ssr.external`：强制外部化（跳过 Vite 转换）
- `ssr.transformMixedEsModules`：处理混合 ES/CJS 模块

### 框架集成
- Vite 是 Nuxt/Astro/SvelteKit/SolidStart 的底层平台
- `@vitejs/plugin-vue`：SFC 拆分 + 虚拟模块 + HMR 注入
- `@vitejs/plugin-react` v6：Vite 8 完全切换到 Oxc，移除 Babel
- Astro 7.0：集成 Vite 8 + Rolldown，冷构建减少 61%
- Nuxt 3 双层架构：Vite 层（前端）+ Nitro 层（服务端）

### 生态精选插件
- Unplugin：跨构建工具统一插件 API（Vite/webpack/Rollup/esbuild/Rspack）
- unplugin-auto-import：自动导入 API
- unplugin-vue-components：按需自动导入组件
- @vitejs/plugin-legacy：传统浏览器兼容（双 script 策略）
- Vitest 3.0：共享 Vite 配置，浏览器模式
- vite-plugin-pwa：PWA 支持
- @storybook/builder-vite：Storybook 使用 Vite 构建

### 未来方向
- Rust 化：Rolldown + Oxc + Lightning CSS 已替代 JS 引擎
- 下一步：Raw AST Transfer、Native MagicString
- Bundled Dev Mode：开发模式预打包，10K 组件基准测试启动快 15 倍
- Chunk Import Maps（Vite 8.1）：利用浏览器 Import Maps 解决缓存级联失效
- Cloudflare 收购 VoidZero（2026年6月），所有项目继续 MIT 开源

## Mermaid 图（3 张）
1. Environment API 架构图（flowchart TB + 4 个 subgraph）
2. SSR 开发模式流程图（sequenceDiagram）
3. 框架集成栈图（flowchart TB + 4 个 subgraph）

## 互动测验（4 题）
1. Environment API 解决的核心问题
2. ModuleRunner 替代的旧 API
3. Vite 8 React 插件的重大变化
4. Bundled Dev Mode 解决的问题

## 课程总结
六课全部完成！路线图：L1 全景 → L2 开发服务器 → L3 生产构建 → L4 插件系统 → L5 构建优化 → L6 高级主题与生态。
