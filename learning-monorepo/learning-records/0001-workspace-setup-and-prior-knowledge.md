# 前端 Monorepo 学习空间创建 & 用户先验知识确认

创建了 learning-monorepo 学习空间，六级路线图（L1 概念 → L2 工具链 → L3 构建发布 → L4 质量规范 → L5 组件库架构 → L6 CI/CD + 新工具链）。绿色主题。

用户是资深前端开发（React/Vue/RN/小程序），业务能力强但工程化是短板。已知 pnpm workspace、tsup/tsdown、conventional-changelog 等名词但无实操。对 oxlint/oxfmt 等 Rust 系工具感兴趣。

第一课已完成：Monorepo 全景图与路线图，涵盖 Monorepo vs Polyrepo、工具链全景图、Rust 重写浪潮、六级路线图详解。

## 工具链选型变更：tsup → tsdown

用户指出 oxc、Linear、Vite+、Supabase、Sentry 等大型项目已采用 tsdown，决定将库构建工具从 tsup 切换为 tsdown。已同步更新第一课 HTML、ROADMAP.md、NOTES.md、MISSION.md、RESOURCES.md 中所有相关描述。tsdown 作为主选，tsup 降为备选方案。
