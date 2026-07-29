# Monorepo 与组件库工程化 学习资源

## Knowledge

### Monorepo 基础
- [Article: "Monorepo 入门与进阶" — 掘金](https://juejin.cn/post/7641040900308123663)
  一口气讲清楚 Monorepo、Turborepo、pnpm、Changesets 的关系。适合建立全局认知。
- [Article: "使用 pnpm、turborepo 构建 monorepo 项目" — ksh7.com](https://ksh7.com/posts/workspace-pnpm-turborepo-changesets/index.html)
  从零到 GitHub Actions + npm 发布的完整流程。实操参考。

### pnpm Workspace
- [Docs: pnpm Workspaces](https://pnpm.io/workspaces)
  官方文档。重点看 `pnpm-workspace.yaml` 配置和 `workspace:` 协议。
- [Article: "使用 pnpm + Workspaces 构建 Monorepo 的完整指南" — 掘金](http://juejin.cn/entry/7583970267132821510)
  详细讲解 workspace 协议、依赖提升、hoisting 策略。

### Turborepo
- [Docs: Turborepo](https://turbo.build/repo/docs)
  官方文档。重点看 `turbo.json` pipeline 配置和 Remote Cache。
- [Article: "Turborepo 与 Monorepo 任务调度源码解析" — 掘金](https://juejin.cn/post/7617003285255667750)
  从 DAG 到增量构建的原理剖析。

### 库构建（tsdown）
- [Docs: tsdown](https://tsdown.dev/)
  基于 Rolldown 的库打包工具，Vite+ 生态核心成员。已被 oxc、Linear、Supabase、Sentry 等项目采用。
- [Docs: tsup](https://tsup.egoist.dev/)
  基于 esbuild 的零配置 TypeScript 库打包。tsdown 的 API 与其高度兼容，可作为备选。
- [Article: "tsup vs tsdown vs unbuild 2026" — PkgPulse](https://www.pkgpulse.com/guides/tsup-vs-tsdown-vs-unbuild-typescript-library-bundling-2026)
  三者对比，帮助选型。

### 版本管理（Changesets）
- [Docs: Changesets](https://github.com/changesets/changesets/blob/main/docs/intro-to-using-changesets.md)
  官方使用文档。重点看 version 和 publish 流程。
- [Article: "Changesets 完全指南" — CSDN](https://m.blog.csdn.net/gitblog_01112/article/details/154971023)
  中文详细教程，含 monorepo 场景。

### 代码规范
- [Docs: ESLint](https://eslint.org/docs/latest/)
  官方文档。重点看 flat config（eslint.config.js）。
- [Docs: typescript-eslint](https://typescript-eslint.io/)
  TypeScript + ESLint 集成。flat config 示例。
- [Docs: commitlint](https://commitlint.js.org/)
  Git 提交信息规范检查。

### 新一代 Rust 工具链
- [Docs: OXC Project](https://oxc.rs/)
  Oxlint + oxfmt 的底层项目。Rust 实现的前端工具链。
- [Article: "Oxfmt/Oxlint 新一代代码格式化与检查工具" — 掘金](https://juejin.cn/post/7639948664369004579)
  详细介绍 oxlint 和 oxfmt 的定位、性能对比、使用方式。
- [Docs: Vite+](https://github.com/voidzero-dev/vite-plus)
  尤雨溪团队的统一工具链项目。Rolldown + OXC + oxfmt 的整合方向。
- [Article: "Rust 重写代码格式化器，Oxfmt 比 Prettier 快 30 倍" — InfoQ](https://www.infoq.cn/article/sDC0oXfPeGcqk1CokzsU)
  oxfmt 深度分析，与 Prettier 的对比。

### 组件文档
- [Docs: Storybook](https://storybook.js.org/docs/get-started)
  组件开发与文档工具。支持 React / Vue。
- [Docs: VitePress](https://vitepress.dev/)
  静态文档站生成器，适合组件库的 API 文档。

## Wisdom (Communities)

- [GitHub Discussions: changesets/changesets](https://github.com/changesets/changesets/discussions)
  Changesets 使用问题讨论。
- [GitHub Discussions: turborepo/turbo](https://github.com/vercel/turborepo/discussions)
  Turborepo 配置与缓存问题。
- [V2EX #节点: 前端开发](https://www.v2ex.com/go/fe)
  中文前端社区，工程化话题讨论活跃。

## Gaps

- 缺少中文的、2025 年之后的组件库工程化系统性教程（大多是零散博客）
- tsdown 刚发布不久，中文实战资料较少，需参考官方文档和英文博客
- Vite+ 仍在 Alpha 阶段，生产环境暂不建议采用，但需关注其发展方向
