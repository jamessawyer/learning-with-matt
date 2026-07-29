# L2 开发服务器与 ESM 模块系统 完成

第二课覆盖了 Vite 开发模式的四个核心机制：原生 ESM 加载（浏览器三条规则、Vite 路径改写）、依赖预构建（格式兼容+请求数量、扫描→构建→缓存三步流程、optimizeDeps 配置）、Module Graph（ModuleNode 属性、EnvironmentModuleGraph 多环境隔离）、HMR 热更新（边界算法、import.meta.hot API、完整链路时序图）、中间件管线（transformMiddleware 内部流程）。

用户已建立 L1 全景心智模型，现在深入到了开发模式的实现层面。下一课将进入生产构建（L3），形成开发/生产的完整对比认知。
