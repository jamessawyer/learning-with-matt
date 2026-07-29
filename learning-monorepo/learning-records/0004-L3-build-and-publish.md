# L3 - 构建与发布

完成了 L3 核心课程，涵盖 tsdown 库构建、exports 字段、peerDependencies 和 Changesets 版本管理。

## 学到的核心概念

### 库构建 vs 应用构建
- 应用构建：打成一个 bundle（Webpack/Vite），全部打包
- 库构建：保留模块结构，输出 ESM + CJS + .d.ts，依赖留给消费方
- 类比：应用构建像打包行李，库构建像整理书架

### tsdown 实战
- 基于 Rolldown（Rust 实现的 Rollup），Vue 团队推出
- 已被 oxc、Linear、Vite+、Supabase、Sentry 采用
- 核心配置：entry、format（esm + cjs）、dts、clean、sourcemap、external
- `external` 必须包含所有 peerDependencies（react、vue 等）
- 产物结构：dist/index.js（ESM）+ dist/index.cjs（CJS）+ dist/index.d.ts

### exports 字段
- 条件导出：types → import → require（types 必须第一位！）
- 多入口支持子路径导入（"./color" 等）
- `"./package.json": "./package.json"` 防止 ERR_PACKAGE_PATH_NOT_EXPORTED
- exports 存在时形成"围墙花园"——未声明的路径不可访问

### peerDependencies
- dependencies：运行时必须，npm 自动安装
- devDependencies：开发时用，消费方不安装
- peerDependencies：消费方必须提供（react、vue 等框架）
- React 放 dependencies 会导致两个实例 → Hooks 崩溃
- @types/react 放 devDependencies，不放 peerDependencies

### Changesets 版本管理
- 工作流：changeset → version → publish
- `pnpm changeset`：交互式写变更描述（生成 markdown 文件）
- `pnpm changeset version`：更新版本号 + 生成 CHANGELOG + 删除已处理 changeset
- `pnpm changeset publish`：发布到 npm + 打 git tag
- `updateInternalDependencies: "patch"`：内部依赖变更时自动级联升级

### sideEffects
- `false`：告诉打包工具可以安全 Tree-shake
- 有 CSS 文件时必须改为 `["*.css"]`，否则 CSS import 会被删掉
- 这是组件库最常踩的坑之一

## 完成的验证步骤
- [ ] tsdown 构建输出 ESM + CJS + 类型声明
- [ ] ESM 产物中 react 被保留为外部 import
- [ ] exports 字段 types 在第一位
- [ ] node 验证 ESM 和 CJS 产物都能正常 import/require
- [ ] Changesets 完整流程走通（changeset → version → publish）

## 与前端经验的关联
- 库构建保留模块结构 → 像 React 的组件拆分，每个组件独立 import
- peerDependencies → 像酒店要求客人自带牙刷
- exports 条件导出 → 像 CSS 的 @media 查询，根据环境返回不同结果
- Changesets → 像 Git commit message 管理，每次变更有记录

## 疑问与待深入
- tsdown 的多入口配置怎么和组件库的按需导入结合？
- Changesets 的 `fixed` 和 `linked` 配置有什么区别？什么时候用？
- 如何在 CI 中配置 NPM_TOKEN 实现自动发布？
- tsdown 的 `--watch` 模式和 Vite 的 HMR 能配合使用吗？
