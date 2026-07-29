# L1 - 理解 Monorepo 与 pnpm Workspace

完成了第二课：L1 核心内容。涵盖 pnpm-workspace.yaml 配置、workspace:* 协议的开发/发布行为差异、packages/ vs apps/ 目录分工、根与子包 package.json 职责边界、.npmrc shamefully-hoist 配置、完整动手实操步骤（从 mkdir 到验证 import）、workspace 协议三种变体、pnpm --filter 命令速查。

工具链选型变更已落实：库构建以 tsdown 为主（用户基于 oxc、Linear、Vite+、Supabase、Sentry 等大型项目的采用趋势做出决策），tsup 降为备选。
