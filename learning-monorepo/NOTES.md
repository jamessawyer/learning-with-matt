# Notes

## 用户背景
- 资深前端开发，React / Vue / React Native / 微信小程序均擅长
- 日常以业务开发为主，工程化方面经验较少
- 知道 pnpm workspace、tsup/tsdown、conventional-changelog 等名词，但没有实操经验
- 对 oxlint / oxfmt 等 Rust 系新工具感兴趣

## 教学偏好
- 概念优先，先理解"为什么"再动手
- 善用前端类比降低认知负荷（如：monorepo 就像 npm org，workspace 就像 npm scope）
- 电商场景代码示例
- 中文教学

## 关键决策
- 主题色：绿色（emerald），代表生态、生长，契合 monorepo "一棵树长出多个包" 的隐喻
- 路线图分六级：L1 概念 → L2 工具链 → L3 构建发布 → L4 质量规范 → L5 组件库架构 → L6 CI/CD + 新工具链
- 重点放在 L1-L3（覆盖 80% 日常需求），L4-L6 是进阶

## 工具链选型（2026 现状）
- 包管理：pnpm（事实标准）
- 任务编排：Turborepo（轻量、零配置缓存）
- 库构建：tsdown（Rolldown 驱动，Vite+ 生态核心工具，已被 oxc、Linear、Vite+、Supabase、Sentry 等大型项目采用）
- Lint：ESLint（仍为主流）+ oxlint（性能补充，渐进采用）
- Format：Prettier（仍为主流）+ oxfmt（刚发布，尚未稳定）
- 版本管理：Changesets（社区主流）
- 文档站：Storybook（组件开发）+ VitePress（纯文档）
- Git 规范：simple-git-hooks + commitlint + lint-staged
- 未来方向：Vite+（统一工具链，Rolldown + OXC + oxfmt）
