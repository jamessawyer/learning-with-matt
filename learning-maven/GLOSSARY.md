# Maven Glossary

> 术语表：Maven 核心概念，附前端类比帮助记忆。

## 核心概念

| Maven 术语 | 前端类比 | 定义 |
|---|---|---|
| **Maven** | npm / yarn / pnpm | Java 生态最主流的项目管理与构建自动化工具 |
| **pom.xml** | package.json | 项目对象模型（Project Object Model），描述项目的一切元信息 |
| **groupId** | npm scope（如 `@babel/core` 的 `babel`） | 组织/项目标识，通常用反向域名（如 `com.example`） |
| **artifactId** | npm 包名 | 项目/模块的唯一名称 |
| **version** | npm version | 语义化版本号（如 `1.0.0-SNAPSHOT`） |
| **GAV** | npm 的 `scope/name@version` | groupId:artifactId:version 三元组，Maven 坐标的核心 |
| **dependency** | dependencies in package.json | 项目依赖的外部库 |
| **plugin** | npm scripts 中调用的工具（如 webpack、esbuild） | Maven 构建过程中执行具体任务的扩展单元 |
| **goal** | 单个 npm script（如 `npm run build`） | 插件中的一个可执行任务 |
| **phase** | npm 的 lifecycle hooks（preinstall / postinstall） | 构建生命周期中的一个阶段（如 compile、test、package） |
| **lifecycle** | npm lifecycle（preinstall → install → postinstall → prepare） | Maven 的构建流程：clean → compile → test → package → install → deploy |
| **repository** | npm registry（registry.npmjs.org） | 存放 artifact 的仓库 |
| **local repository** | node_modules/ | 本地缓存的依赖，位于 `~/.m2/repository/` |
| **central repository** | registry.npmjs.org | Maven 中央仓库（repo.maven.apache.org），全球共享 |
| **remote repository** | 私有 npm registry（如 Verdaccio） | 组织内部的私有仓库（如 Nexus、Artifactory） |
| **SNAPSHOT** | npm 的 `0.0.0-semantically-released` / canary 版本 | 开发中的不稳定版本，每次构建可能更新 |
| **release** | npm publish 的正式版本 | 稳定版本，一旦发布不可更改 |

## 依赖管理

| Maven 术语 | 前端类比 | 定义 |
|---|---|---|
| **transitive dependency** | npm 自动安装的 peer/子依赖 | A 依赖 B，B 依赖 C，则 C 是 A 的传递依赖 |
| **dependency scope** | dependencies vs devDependencies | 依赖的作用范围（compile/provided/runtime/test/system/import） |
| **exclusion** | npm overrides / resolutions | 排除传递依赖中的某个库 |
| **dependencyManagement** | pnpm overrides | 在父 POM 中统一管理依赖版本，子模块继承 |
| **BOM (Bill of Materials)** | 类似 npm 的 `@vue/cli` 内置的依赖版本集 | 一种特殊的 POM，只定义版本管理，不引入实际依赖 |
| **classifier** | npm 的 `optionalDependencies` 变体 | artifact 的附加分类（如 `sources`、`javadoc`、`linux-x86_64`） |

## 多模块项目

| Maven 术语 | 前端类比 | 定义 |
|---|---|---|
| **multi-module project** | monorepo（如 Turborepo / Nx workspace） | 一个父项目包含多个子模块 |
| **parent POM** | monorepo 根目录的 package.json | 父项目的 POM，定义公共配置 |
| **module** | monorepo 中的 packages/xxx | 父项目下的子项目 |
| **inheritance** | npm workspaces 的共享配置 | 子模块继承父 POM 的配置 |
| **aggregator** | Turborepo 的 turbo.json | 父项目只负责聚合子模块，不包含代码 |
| **reactor** | Turborepo 的 task orchestration | Maven 分析模块依赖关系后决定构建顺序的机制 |

## 构建相关

| Maven 术语 | 前端类比 | 定义 |
|---|---|---|
| **clean** | rm -rf dist node_modules | 清除上次构建产物 |
| **compile** | tsc / babel | 编译源代码 |
| **test** | jest / vitest | 运行单元测试 |
| **package** | npm run build / vite build | 将编译产物打包成可分发格式（jar/war） |
| **verify** | npm run lint + npm run test | 运行集成测试和质量检查 |
| **install** | npm link / npm publish --tag local | 将产物安装到本地仓库 |
| **deploy** | npm publish | 将产物发布到远程仓库 |
| **settings.xml** | .npmrc | Maven 的全局/用户级配置文件 |
| **profile** | .env.development / .env.production | 针对不同环境的配置集合 |
| **properties** | .env 中的变量 | POM 中定义的可复用变量 |
| **archetype** | create-react-app / create-vue | 项目脚手架模板 |

## 常用命令速查

| Maven 命令 | 前端等价命令 | 用途 |
|---|---|---|
| `mvn clean` | `rm -rf dist` | 清除构建产物 |
| `mvn compile` | `tsc` | 编译主代码 |
| `mvn test` | `npm test` | 运行测试 |
| `mvn package` | `npm run build` | 打包 |
| `mvn install` | — | 打包 + 安装到本地仓库 |
| `mvn deploy` | `npm publish` | 发布到远程仓库 |
| `mvn validate` | — | 验证 pom.xml 是否正确 |
| `mvn dependency:tree` | `npm ls` | 查看依赖树 |
| `mvn dependency:resolve` | `npm install` | 解析并下载依赖 |
| `mvn help:effective-pom` | — | 查看合并后的完整 POM |
| `mvn archetype:generate` | `create-vue` / `create-react-app` | 创建新项目 |
| `mvn -P profile-name` | `npm run build --mode production` | 激活指定 profile |
