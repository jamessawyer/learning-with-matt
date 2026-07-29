# L4 - 质量门禁与协作规范

完成了 L4 核心课程，涵盖 Conventional Commits、Git Hooks 自动化、lint-staged、commitlint、Changesets CI 集成和 oxlint/oxfmt 新趋势。

## 学到的核心概念

### Conventional Commits
- 格式：`type(scope): subject` + 可选 body + 可选 footer
- type 类型：feat、fix、docs、style、refactor、perf、test、chore
- Breaking Change 标记：type 后加 `!` 或 footer 中声明 `BREAKING CHANGE:`
- Changesets 读取这些标记自动升 major 版本

### Git Hooks（simple-git-hooks）
- pre-commit：commit 创建前执行 → 运行 lint-staged
- commit-msg：用户输入 message 后、commit 创建前 → 运行 commitlint
- 配置直接写在 package.json 的 `simple-git-hooks` 字段
- `prepare` 脚本在 `pnpm install` 后自动激活 hooks
- prepare 在 CI 环境不运行（正确行为）

### lint-staged
- 只对 Git 暂存区文件执行检查，不做全量 lint
- 执行顺序：先 eslint --fix，再 prettier --write
- 需要 lint-staged >= 13 确保只处理暂存文件

### commitlint
- 基于 @commitlint/config-conventional 预设
- 自定义规则：type-enum、subject-empty、subject-max-length、scope-case
- 渐进式推行：先只要求 type + subject，再加严

### Changesets CI 集成
- `changeset status --since=origin/main` 检查 PR 是否包含 changeset
- Changesets GitHub Action 自动化发版：
  - push to main → 检查未处理 changeset → 创建 "Version Packages" PR
  - PR 合并 → changeset version → changeset publish → npm
- 不要手动修改版本号，不要手动删除 changeset 文件

### oxlint + oxfmt
- oxlint：Rust 实现，比 ESLint 快 100 倍，500+ 核心规则
- 限制：不支持自定义插件、规则覆盖不全
- 定位：渐进替代，先用 lint:fast（oxlint）+ lint:deep（ESLint）共存
- oxfmt：刚发布，观望中，暂不替代 Prettier

## 完成的验证步骤
- [ ] simple-git-hooks 激活，pre-commit 和 commit-msg 生效
- [ ] 不合规 commit 被 commitlint 拒绝
- [ ] lint-staged 只检查暂存文件
- [ ] oxlint 毫秒级完成检查
- [ ] CI 中 changeset status 检查正常

## 与前端经验的关联
- Conventional Commits → 像 React 组件命名规范，统一后看名字就知道用途
- lint-staged → 像 React 的增量更新，只处理变化的部分
- Git Hooks → 像 React 的生命周期方法，在特定时机自动执行
- oxlint → 像 esbuild 替代 Webpack，Rust 重写的性能碾压

## 疑问与待深入
- Changesets 的 fixed 和 linked 配置有什么区别？
- 如何处理不需要 changeset 的 PR（纯文档、CI 配置等）？
- oxlint 的自定义规则支持路线图是什么？
- Turborepo Remote Cache 在团队协作中怎么配置？
