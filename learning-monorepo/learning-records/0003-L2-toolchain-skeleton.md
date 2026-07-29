# L2 - 搭建工具链骨架

完成了 L2 核心课程，涵盖 monorepo 四套基础设施的搭建。

## 学到的核心概念

### TypeScript 配置分层
- `tsconfig.base.json` 定义公共配置（strict、moduleResolution: "bundler"、declaration 等）
- 子包通过 `extends` 继承，只覆盖自己特有的部分（如 components 包加 `jsx: "react-jsx"`）
- 根目录 `tsconfig.json` 用 `"files": []` + `references` 仅供 IDE 使用，不参与编译
- `paths` 别名只做类型检查和 IDE 跳转，不影响运行时模块解析

### Turborepo 任务编排
- `turbo.json` 定义任务管道：build、dev、lint、typecheck、test
- `dependsOn: ["^build"]` 中的 `^` 表示"先构建 workspace 依赖包"
- Turborepo 自动分析 `workspace:*` 依赖关系，构建 DAG，按拓扑序执行
- 缓存机制：基于源文件哈希，缓存命中时恢复产物跳过构建（类似 useMemo）
- `outputs` 必须精确匹配实际产物路径，否则缓存失效

### ESLint flat config
- ESLint 9+ 使用 `eslint.config.js`（导出数组），替代旧 `.eslintrc`
- 核心思维转变：从"继承 + 覆盖"到"数组叠加"——后面的配置覆盖前面的
- `files` 字段决定配置作用于哪些文件，`ignores` 全局排除
- `eslint-config-prettier` 放在数组最后，关闭与 Prettier 冲突的规则

### Prettier 统一格式化
- 根目录一份 `.prettierrc` 管所有包
- `pnpm format` 格式化，`pnpm format:check` 只检查（用于 CI）
- 原则：ESLint 管逻辑，Prettier 管格式，职责不重叠

## 工具链选型确认
- 构建编排：Turborepo
- 类型检查：TypeScript 5.7+ with project references
- 代码质量：ESLint 9+ flat config + typescript-eslint
- 格式化：Prettier 3.4+
- 库构建（L3 预告）：tsdown

## 完成的验证步骤
- [ ] 所有子包 `tsc --noEmit` 通过
- [ ] `turbo build` 按正确顺序构建（tokens → utils → components）
- [ ] 第二次 `turbo build` 全部 cache hit
- [ ] `pnpm lint` 无错误
- [ ] `pnpm format` 正常格式化

## 与前端经验的关联
- tsconfig extends → CSS 层叠继承
- Turborepo DAG → React 组件渲染顺序
- Turborepo 缓存 → useMemo
- flat config 数组叠加 → CSS 选择器优先级

## 疑问与待深入
- Turborepo 远程缓存（Remote Cache）怎么配置？团队协作时的缓存共享
- ESLint flat config 中如何为不同子包设置完全不同的规则？（比如 Vue 包 vs React 包）
- `noUncheckedIndexedAccess: true` 在实际组件开发中的体验如何？
