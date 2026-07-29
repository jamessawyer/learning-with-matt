# L4: 插件系统深入

完成了 Vite 插件系统的全面学习。掌握了插件的本质（对象 + Hook）、完整 Hook 生命周期（5 个阶段 20+ 个 Hook）、模块处理三剑客（resolveId → load → transform）、enforce/apply 执行顺序控制机制。通过三个实战案例（虚拟模块 virtual:app-config、Dev Server Mock API 中间件、transformIndexHtml 注入脚本）理解了插件开发的常见模式。关键认知：configureServer 直接添加的中间件先于 Vite 内部中间件执行，返回函数中的中间件后于内部中间件执行；Vite 8 要求 load/transform 返回非 JS 内容作为 JS 模块时必须设置 moduleType: 'js'；\0 前缀是虚拟模块 ID 的约定而非强制要求。
