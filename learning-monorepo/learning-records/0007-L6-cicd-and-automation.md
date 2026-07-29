# L6 学习记录：CI/CD 与发布自动化

> 第七课 · Level 6 毕业课 · 2026-07-20

## 核心收获

### 三条 GitHub Actions 工作流
- PR Check：lint + typecheck + test + changeset 检查，并发控制（concurrency）避免重复运行
- Release：Changesets Action 监听 main，自动创建 Version PR 或发布到 npm
- Docs Deploy：只在文档/组件路径变更时触发，部署到 GitHub Pages

### npm Token 管理
- CI 必须用 Granular Access Token（细粒度权限 + 可设过期时间）
- Classic Token 权限过大（能删包、转移所有权），泄露后果严重
- 建议每 90 天轮换一次 CI token

### Turborepo Remote Cache
- 解决跨机器重复构建问题：CI 构建产物上传远程缓存，其他开发者直接下载
- 配置：`turbo login` → `turbo link` → 自动启用
- CI 中需要 `TURBO_TOKEN` 和 `TURBO_TEAM` 环境变量
- ROI 量化：20 包 monorepo，10 人团队每月节省约 43 小时

### Vite+ 工具链方向
| 工具 | 替代 | 状态 |
|------|------|------|
| Rolldown | Rollup/esbuild | Alpha（Vite 6 已集成） |
| OXC/oxlint | ESLint/Babel | 稳定 v1.x |
| oxfmt | Prettier | 刚发布，未稳定 |
| tsdown | tsup/rollup-plugin-dts | 稳定 v0.12+ |

决策原则：生产项目用稳定工具，开发项目尝试新工具。

## 验证步骤
- [ ] 配置 pr-check.yml + release.yml + docs-deploy.yml
- [ ] 在 GitHub Secrets 中设置 NPM_TOKEN（Granular Access Token）
- [ ] 测试 Changesets Action：写 changeset → 合并 PR → 观察 Version PR 自动创建
- [ ] 配置 Remote Cache：turbo login + turbo link
- [ ] 验证并发控制：同一 PR 连续 push，旧 CI 被取消

## 前端类比
- Changesets Action 的双 PR 流程像"发布审批单"——Version PR 是审批环节，合并后才执行发布
- Remote Cache 像 CDN——源站（CI）构建一次，边缘节点（开发者）直接取缓存
- concurrency 配置像 React 的 `useEffect` cleanup——新请求到来时取消旧请求

## 深入探索方向
- GitHub Actions 的 matrix strategy：多 Node 版本测试（16/18/20）
- Changesets 的 pre/release 模式：`changeset pre enter beta` 进入预发布
- npm Provenance：来源证明，证明包来自声明的 CI 工作流
- Turborepo `--dry-run` 和 `--graph` 调试选项
- Vite+ 项目的最新进展：关注 https://vite.dev 和 Rolldown 仓库

## 六级路线图总结

| Level | 主题 | 核心能力 |
|-------|------|----------|
| L1 | Monorepo 概念 | pnpm workspace、workspace:* 协议、目录结构设计 |
| L2 | 工具链骨架 | TypeScript 分层、Turborepo 编排、ESLint flat config、Prettier |
| L3 | 构建与发布 | tsdown、exports 字段、peerDependencies、Changesets 版本管理 |
| L4 | 质量门禁 | Conventional Commits、git hooks、lint-staged、commitlint、oxlint |
| L5 | 组件库架构 | 三层架构（tokens/core/components）、headless、Design Tokens、Storybook |
| L6 | CI/CD | GitHub Actions、npm token、Remote Cache、Vite+ 方向 |
