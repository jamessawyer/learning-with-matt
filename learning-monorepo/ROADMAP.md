# 前端 Monorepo 与组件库工程化 六级学习路线图

> 按二八原则设计：每一级只聚焦最有价值的 20% 内容，这些内容覆盖了 80% 的真实项目场景。

---

## Level 1：理解 Monorepo（建立全局认知）

### 你应该掌握什么

**核心概念**：Monorepo 不是"把所有代码塞进一个仓库"，而是"用一个仓库管理多个可独立发布的包"。前端类比：就像 npm 的 `@scope` 命名空间——`@my-org/ui`、`@my-org/utils`、`@my-org/shared` 各自独立发版，但源码住在同一个仓库里。Ant Design 的 `antd`、`@ant-design/icons`、`@ant-design/cssinjs` 就是这么组织的。

**Monorepo vs Polyrepo**：理解两种架构的取舍。Monorepo 的优势是代码共享方便（直接 `import` 不用发 npm）、原子提交（改一个接口，消费方同步更新）、统一规范（一套 ESLint 配置管所有包）。代价是仓库体积大、CI 需要智能调度、权限管理粗粒度。Polyrepo 反过来：每个包独立仓库，隔离性好但跨仓协作痛苦。

**pnpm workspace 基础**：pnpm 是 Monorepo 的事实标准包管理器。理解 `pnpm-workspace.yaml` 的配置——它告诉 pnpm "哪些目录下的 package.json 属于这个 workspace"。理解 `workspace:*` 协议——它让包之间互相引用时使用软链接（symlink），而不是从 npm 下载。

**目录结构直觉**：一个典型组件库 monorepo 的骨架：

```
my-design/
├── pnpm-workspace.yaml       # workspace 声明
├── package.json               # 根配置（脚本、devDependencies）
├── packages/                  # 所有包的容器
│   ├── components/            # 组件库主包（@my-org/components）
│   ├── tokens/                # 设计变量包（@my-org/tokens）
│   └── utils/                 # 工具函数包（@my-org/utils）
├── apps/                      # 应用（文档站、Playground）
│   └── docs/                  # VitePress / Storybook 文档站
└── turbo.json                 # Turborepo 任务编排（可选，L2 引入）
```

### 常见错误

- **把 monorepo 当大杂烩**：不是所有代码都该放 monorepo。独立部署的应用、不同团队的无关项目，用 polyrepo 更合适。Monorepo 适合"多个包之间有紧密依赖、需要协同发版"的场景。
- **忽略 `.npmrc` 配置**：pnpm workspace 需要设置 `shamefully-hoist=true` 或配置 `public-hoist-pattern`，否则某些依赖提升行为会导致找不到模块。这是新手最常遇到的"幽灵 bug"。
- **根 `package.json` 和子包 `package.json` 职责不清**：根 package.json 只放全局 devDependencies（TypeScript、ESLint 等）和全局脚本；子包放各自的 dependencies。不要把 React 这种运行时依赖放在根 package.json 的 dependencies 里。
- **workspace 协议用错**：`workspace:*` 表示"总是用本地最新版本"（开发时用），发布时 pnpm 会自动替换为实际版本号。不要用 `file:` 或 `link:` 协议——它们的行为不同。

### 升级标准

能独立完成以下任务，即可进入 Level 2：

1. 用 `pnpm init` 创建一个 monorepo 骨架，配置 `pnpm-workspace.yaml` 包含 `packages/*`
2. 创建两个子包 `packages/utils` 和 `packages/components`，让 components 通过 `workspace:*` 引用 utils
3. 在 components 中 import utils 的函数并验证能正常运行
4. 能口述 monorepo 的三个优势和两个代价，能解释 `workspace:*` 和 `*` 的区别

---

## Level 2：搭建工具链骨架（让项目能跑起来）

### 你应该掌握什么

**TypeScript 配置分层**：Monorepo 的 TypeScript 配置需要"继承 + 覆盖"。根目录放一个 `tsconfig.base.json` 定义公共配置（`strict: true`、`moduleResolution: "bundler"`、`paths` 别名），子包通过 `extends` 继承后覆盖自己的特殊配置。前端类比：就像 CSS 的继承——body 设了 `font-family`，每个 div 自动继承，但个别 div 可以覆盖。

```json
// tsconfig.base.json（根目录）
{
  "compilerOptions": {
    "strict": true,
    "moduleResolution": "bundler",
    "declaration": true,
    "declarationMap": true,
    "sourceMap": true,
    "target": "ES2020",
    "module": "ESNext"
  }
}

// packages/components/tsconfig.json
{
  "extends": "../../tsconfig.base.json",
  "compilerOptions": {
    "outDir": "./dist",
    "rootDir": "./src"
  },
  "include": ["src"]
}
```

**Turborepo 任务编排**：Turborepo 解决的核心问题是"在 monorepo 里，包之间有依赖关系，构建顺序怎么排？"它读取 `turbo.json` 中的 pipeline 定义，自动分析包之间的依赖图（DAG），按拓扑序执行任务。前端类比：就像 Vue 的响应式依赖追踪——Turborepo 追踪包之间的构建依赖，只构建受影响的包。

```json
// turbo.json
{
  "$schema": "https://turbo.build/schema.json",
  "tasks": {
    "build": {
      "dependsOn": ["^build"],    // 先构建依赖包
      "outputs": ["dist/**"]      // 缓存产物
    },
    "dev": {
      "cache": false,
      "persistent": true
    },
    "lint": {},
    "test": {
      "dependsOn": ["build"]
    }
  }
}
```

**pnpm 脚本编排**：根 `package.json` 中定义全局脚本，用 `pnpm -r` 或 `turbo run` 批量执行子包命令。`pnpm --filter @my-org/components build` 只构建 components 包。

**ESLint flat config**：ESLint 9+ 使用 `eslint.config.js`（flat config）替代 `.eslinrc`。在 monorepo 中，根目录放一份 flat config，子包自动继承。配合 `typescript-eslint` 和 `eslint-plugin-react-hooks`（或 `eslint-plugin-vue`）覆盖不同技术栈的子包。

**Prettier 统一格式化**：根目录一份 `.prettierrc` 管所有包。配合 `lint-staged` 在提交时自动格式化暂存文件。

### 常见错误

- **tsconfig 的 `paths` 在运行时不生效**：TypeScript 的 `paths` 只做类型检查和 IDE 跳转，不处理运行时模块解析。运行时需要配合 `tsconfig-paths` 或让构建工具（tsdown）处理别名替换。
- **Turborepo 缓存不生效**：`outputs` 配置不正确导致缓存命中但找不到产物。确保 `outputs` 精确匹配实际产物路径（如 `dist/**`）。
- **ESLint flat config 迁移踩坑**：从 `.eslintrc` 迁移到 `eslint.config.js` 时，`extends` 语法变了，`overrides` 用条件数组替代。不要混用两种配置格式。
- **根 devDependencies 被子包误用**：子包的 `src` 代码不能 import 根目录的 devDependencies。只有子包自己的 `dependencies` 才能被打包进产物。TypeScript、ESLint 这类开发工具放根 devDependencies 没问题，但 `react`、`vue` 这类运行时依赖必须放子包。

### 升级标准

能独立完成以下任务，即可进入 Level 3：

1. 配置 `tsconfig.base.json` + 子包继承，所有子包 `tsc --noEmit` 通过
2. 配置 Turborepo，`turbo build` 能按正确顺序构建所有包
3. 配置 ESLint flat config + Prettier，`pnpm lint` 和 `pnpm format` 正常工作
4. 能解释 Turborepo 的 `dependsOn: ["^build"]` 含义，能画出三个包的构建依赖 DAG

---

## Level 3：构建与发布（让包能被别人用）

### 你应该掌握什么

**库构建的本质**：组件库不是应用——你不需要 Webpack/Vite 把所有东西打成一个 bundle。你需要的是"库模式"构建：保留模块结构（ESM），输出 `.js`（运行时代码）+ `.d.ts`（类型声明）+ 可选的 `.css`（样式）。前端类比：应用构建像打包行李（全塞一个箱子），库构建像整理书架（每本书独立摆放，读者按需取用）。

**tsdown 实战**：tsdown 是基于 Rolldown（Rust 实现的 Rollup）的零配置 TypeScript 库打包工具，由 Vue 团队推出。它已被 oxc、Linear、Vite+、Supabase、Sentry 等大型项目采用，是 2026 年库构建的首选。一个 `tsdown.config.ts` 搞定 ESM + CJS 双格式输出 + 类型声明生成：

```ts
// packages/utils/tsdown.config.ts
import { defineConfig } from 'tsdown'

export default defineConfig({
  entry: ['src/index.ts'],
  format: ['esm', 'cjs'],       // 同时输出 ESM 和 CJS
  dts: true,                     // 生成 .d.ts 类型声明
  clean: true,                   // 构建前清空 dist
  sourcemap: true,
  external: ['react', 'vue'],    // 不打包 peerDependencies
})
```

tsdown 相比 tsup（基于 esbuild）的优势：底层 Rolldown 使用 Rust 实现，构建性能更强；与 Vite+ 生态深度整合（Rolldown + OXC + oxfmt + tsdown 构成统一工具链）；API 兼容 tsup，迁移成本极低。

**package.json 的 exports 字段**：这是包的"门面"——告诉消费方"从哪里 import 什么"。现代 npm 包的 `exports` 字段支持条件导出（conditional exports），根据环境返回不同文件：

```json
{
  "name": "@my-org/utils",
  "version": "1.0.0",
  "type": "module",
  "exports": {
    ".": {
      "import": "./dist/index.js",      // ESM 入口
      "require": "./dist/index.cjs",    // CJS 入口
      "types": "./dist/index.d.ts"      // 类型入口
    }
  },
  "files": ["dist"],
  "sideEffects": false
}
```

**tsup（备选方案）**：tsup 是基于 esbuild 的成熟库构建工具，社区使用广泛。如果你的项目不需要 Rolldown 的性能优势或 Vite+ 生态整合，tsup 仍然是可靠的选择。tsdown 的 API 与 tsup 高度兼容，两者之间切换成本很低。

**Changesets 版本管理**：Changesets 解决的核心问题是"monorepo 里有 10 个包，每次改了代码，哪些包该升版本号？升 major/minor/patch？CHANGELOG 怎么写？"它的工作流：

1. 开发者改代码后，运行 `changeset` 命令，写一段 markdown 描述变更并选择版本类型（major/minor/patch）
2. 这些 changeset 文件存在 `.changeset/` 目录下，随 PR 提交
3. 准备发版时，运行 `changeset version`，它自动更新所有受影响包的 `package.json` 版本号，生成 CHANGELOG
4. 运行 `changeset publish`，将包发布到 npm

前端类比：Changesets 就像 Git 的 commit message 管理——每次变更都有记录，发版时自动汇总成 release notes。

**peerDependencies 处理**：组件库的 `react`、`vue` 等框架依赖必须声明为 `peerDependencies`（由消费方提供），而不是 `dependencies`（自己打包）。否则会出现"两个 React 实例"的幽灵 bug。

### 常见错误

- **ESM/CJS 双格式没处理好**：只输出 ESM，导致 Node.js 的 `require()` 消费方报错。或者 `exports` 字段里 `types` 没放在最前面——TypeScript 要求 `types` 条件必须在第一个。
- **`sideEffects: false` 误用**：如果包里有 CSS 文件或全局 polyfill，设置 `sideEffects: false` 会导致 Tree-shaking 把它们删掉。有副作用的文件必须在 `sideEffects` 数组中显式声明。
- **Changesets 忘记提交 `.changeset/` 目录**：changeset 文件必须随 PR 提交到仓库，否则 CI 发版时找不到变更记录。但 `.changeset/config.json` 应该提交，临时的 changeset markdown 文件在 `version` 后会被自动删除。
- **发布前没登录 npm**：`npm publish` 需要先 `npm login`。CI 环境中需要配置 `NPM_TOKEN`。
- **忘记 `files` 字段**：`package.json` 的 `files` 字段控制 `npm publish` 时包含哪些文件。不设置会发布所有文件（包括 `src`、`tsconfig.json` 等），导致包体积膨胀。

### 升级标准

能独立完成以下任务，即可进入 Level 4：

1. 用 tsdown 构建一个 TypeScript 工具包，输出 ESM + CJS + 类型声明
2. 配置 `package.json` 的 `exports` 字段，让消费方能正确 import
3. 使用 Changesets 完成一次完整的版本发布流程：写 changeset → version → publish
4. 能解释 `dependencies`、`devDependencies`、`peerDependencies` 的区别，以及为什么 React 必须是 peerDependency

---

## Level 4：质量门禁与协作规范（让团队能用得舒服）

### 你应该掌握什么

**Git 提交规范**：团队协作的基础是统一的 commit message 格式。Conventional Commits 规范：`feat: 新增 Button 组件`、`fix: 修复 Modal 关闭动画`、`docs: 更新 README`。类型包括 `feat`、`fix`、`docs`、`style`、`refactor`、`perf`、`test`、`chore`。

**Git Hooks 自动化**：用 `simple-git-hooks`（轻量替代 Husky）配置钩子：
- `pre-commit`：运行 `lint-staged`，对暂存文件执行 ESLint 修复 + Prettier 格式化
- `commit-msg`：运行 `commitlint`，校验 commit message 格式

```js
// simple-git-hooks 配置（在 package.json 中）
{
  "simple-git-hooks": {
    "pre-commit": "npx lint-staged",
    "commit-msg": "npx commitlint --edit $1"
  }
}
```

**lint-staged 精准检查**：只对 Git 暂存的文件执行检查，避免全量 lint 的等待。

```js
// lint-staged.config.js
export default {
  '*.{ts,tsx}': ['eslint --fix', 'prettier --write'],
  '*.{json,md}': ['prettier --write'],
}
```

**Changesets 与 PR 流程集成**：每个 PR 必须包含 changeset 文件。CI 中检查 PR 是否包含 changeset（`changeset status --since=main`），没有则 CI 失败。这确保了每次变更都有版本记录。

**oxlint + oxfmt（新趋势）**：OXC 项目用 Rust 实现了前端工具链的核心工具。oxlint 比 ESLint 快 100 倍，oxfmt 比 Prettier 快 30 倍。目前它们定位是"渐进替代"：
- **oxlint**：已稳定（v1.x），可直接使用。覆盖 ESLint 的核心规则 + TypeScript 规则 + React/Vue 规则。不支持自定义插件（这是 ESLint 的优势）。
- **oxfmt**：刚发布，尚未稳定。目标是 Prettier 的替代品，但目前规则覆盖不全，建议观望。

前端类比：oxlint/oxfmt 之于 ESLint/Prettier，就像 esbuild 之于 Webpack——用 Rust 重写，性能碾压，但生态需要时间追赶。

### 常见错误

- **Husky 配置不生效**：`husky install` 只在 `prepare` 脚本中执行，但 `prepare` 在 `npm ci`（CI 环境）时不会运行。CI 不需要 git hooks，这是正确行为。如果团队用 pnpm，需要用 `pnpm prepare`。
- **lint-staged 全量检查**：如果 glob 模式写得太宽（如 `**/*.{ts,tsx}`），会匹配到所有文件而不是暂存文件。确保 lint-staged 版本 >= 13，它默认只处理暂存文件。
- **commitlint 规则太严**：一开始就强制所有类型检查，团队会抵触。建议渐进式推行：先要求 type 和 subject，scope 和 body 可选。
- **oxlint 替代 ESLint 太激进**：oxlint 不支持自定义 ESLint 插件。如果项目依赖 `eslint-plugin-react-hooks` 等自定义规则，应该先用 oxlint 做补充检查（速度快的子集），而不是完全替代。

### 升级标准

能独立完成以下任务，即可进入 Level 5：

1. 配置 simple-git-hooks + lint-staged + commitlint，提交不符合规范的 commit 会被拒绝
2. 在 CI 中检查 PR 是否包含 changeset
3. 能解释 Conventional Commits 的完整格式，能写出符合规范的 commit message
4. 能对比 oxlint 和 ESLint 的优劣，说出至少三个 oxlint 的限制

---

## Level 5：组件库架构设计（让组件能被复用）

### 你应该掌握什么

**组件包的分层架构**：一个生产级组件库通常有三层：
- **tokens 层**：设计变量（颜色、间距、字号、圆角）。前端类比：CSS 变量 / Design Tokens。这层是纯数据，不含逻辑。
- **core 层**：无样式的行为层（headless）。处理键盘导航、焦点管理、Aria 属性、状态机。前端类比：React 的 `useReducer` + `useRef`，只管逻辑不管外观。
- **components 层**：tokens + core 的组合，输出带样式的可用组件。前端类比：把 `useReducer` 的逻辑 + CSS 变量组合成一个好看的 `<Button>`。

**样式方案选型**：组件库的样式方案是最大的架构决策：
- **CSS-in-JS（vanilla-extract / Panda CSS）**：零运行时、类型安全、主题切换方便。2025-2026 年的主流方向。
- **CSS Modules**：简单直接，但主题定制需要 CSS 变量配合。
- **Tailwind CSS**：消费方友好，但库作者用 Tailwind 会导致消费方也被锁定。
- **纯 CSS + CSS 变量**：最轻量，但缺乏类型安全。

**Headless 组件模式**：将组件的"行为"和"外观"分离。headless 组件只提供逻辑和 ARIA 属性，不提供样式。消费方自己写样式。代表项目：Radix UI、Headless UI、Ark UI。前端类比：就像 React Native 的 `View` + `style`——逻辑和样式天然分离。

**文档站搭建**：
- **Storybook**：组件开发环境。每个组件一个 Story，可以交互查看不同状态。适合开发阶段。
- **VitePress**：静态文档站。适合写 API 文档、使用指南、设计规范。Ant Design 的官网就是类似方案。

### 常见错误

- **样式方案选错导致不可逆**：一旦组件库上线，切换样式方案的成本极高（每个组件都要改）。选型前一定要做 PoC（概念验证），不要只看文档。
- **headless 和 styled 混在一起**：如果组件既有 headless 又有 styled 版本，一定要分包发布。不要在一个包里用 `if` 判断是否应用样式——这会让 Tree-shaking 失效。
- **Design Tokens 硬编码**：组件内部直接写 `color: #1677ff`，而不是 `var(--color-primary)`。这导致主题定制不可能。所有颜色、间距、字号必须通过 token 引用。
- **Storybook 和 VitePress 都搭**：维护两套文档的成本很高。建议：开发阶段用 Storybook（快速预览组件状态），对外发布用 VitePress（面向使用者的 API 文档）。不要试图用一套工具覆盖所有场景。

### 升级标准

能独立完成以下任务，即可进入 Level 6：

1. 设计一个三层组件库架构（tokens → core → components），画出依赖关系图
2. 实现一个 Button 组件，包含 headless 逻辑（键盘导航、ARIA）和 styled 版本
3. 搭建 Storybook 开发环境，能预览 Button 的所有状态（default、hover、disabled、loading）
4. 能对比 CSS-in-JS、CSS Modules、Tailwind 三种方案在组件库场景的优劣

---

## Level 6：CI/CD 与发布自动化（让发布不靠人肉）

### 你应该掌握什么

**GitHub Actions 工作流**：CI/CD 是组件库的"最后一公里"。核心工作流：
- **PR 检查**：lint + typecheck + test + changeset 检查。每个 PR 必须通过才能合并。
- **发版工作流**：合并到 main 后，Changesets 的 GitHub Action 自动创建"Version Packages" PR，合并后自动 publish 到 npm。
- **文档站部署**：文档站自动构建并发布到 GitHub Pages / Vercel。

**Changesets GitHub Action**：`@changesets/action` 自动化了版本发布流程：
1. 监听 main 分支的 push
2. 如果有未处理的 changeset 文件，自动创建"Version Packages"PR
3. 当"Version Packages"PR 被合并，自动执行 `changeset publish` 并发布到 npm

**npm 发布权限管理**：npm org 的 access token 分为 `publish` 和 `automation` 两种。CI 中使用 `automation` token。配合 npm 的 2FA 要求，确保发布安全。

**构建缓存与优化**：Turborepo 的 Remote Cache 让 CI 中的构建结果可以跨机器共享。本地 `turbo build` 的产物可以上传到 Remote Cache，CI 中直接下载，避免重复构建。

**Vite+ 方向（未来趋势）**：尤雨溪团队正在推进 Vite+ 项目，目标是统一前端工具链：Rolldown（替代 Rollup/esbuild）+ OXC（替代 ESLint）+ oxfmt（替代 Prettier）+ tsdown（库构建）。这是前端工程化的"大一统"方向，但目前仍在 Alpha 阶段。作为组件库开发者，你应该关注但暂不采用。

### 常见错误

- **CI 中 npm token 过期**：npm token 有有效期，需要定期轮换。建议使用 npm 的 Granular Access Token（细粒度权限），并设置过期提醒。
- **Changesets Action 的 PR 没有自动合并**：需要配置 GitHub 的 branch protection rules，允许 "Version Packages" PR 自动合并（或通过 review 后合并）。不要手动修改版本号——这会破坏 Changesets 的状态追踪。
- **忽略 Breaking Changes 的版本影响**：组件库的 Breaking Change 影响所有消费方。Changesets 的 `major` 版本会触发消费方的依赖升级提醒，但消费方可能没有及时更新。建议组件库遵循 SemVer 严格模式，Breaking Change 必须提供迁移指南。
- **文档站和组件版本不同步**：文档站部署的是 main 分支的最新代码，但 npm 发布的是上一个版本的 tag。导致文档里写的 API 在 npm 上找不到。解决方案：文档站按版本部署，或明确标注"本文档对应 latest 版本"。

### 毕业标志

能独立完成以下任务，说明你已经具备独立搭建组件库工程化体系的能力：

1. 从零搭建一个完整的 Monorepo 组件库项目，包含 tokens、core、components 三层架构
2. 配置完整的 CI/CD 流水线：PR 检查 → 自动版本管理 → npm 发布 → 文档站部署
3. 编写一份团队级的组件库工程化规范文档（目录规范、命名规范、提交规范、发版规范）
4. 能向团队成员解释 Monorepo 架构的核心原理，帮助他们理解工具链的每个环节
5. 能评估 oxlint/oxfmt/Vite+ 的成熟度，做出合理的工具链选型决策
