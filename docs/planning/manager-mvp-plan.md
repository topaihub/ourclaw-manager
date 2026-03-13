# ourclaw-manager MVP 专项规划文档

## 1. 文档目标

本文档用于定义 `ourclaw-manager` 的：

- 产品边界
- 技术边界
- MVP 范围
- 模块拆分
- 与 `ourclaw` runtime 的交互方式
- 明确延期项

它直接承接以下前置文档：

- `ourclaw-manager/README.md`
- `docs/planning/manager-prerequisite-contract-checklist.md`
- `ourclaw/docs/architecture/manager-reuse.md`
- `ourclaw-manager/docs/planning/runtime-contract-entry.md`

## 2. 产品边界

`ourclaw-manager` 的产品目标不是重写一套 runtime，而是提供一个**面向用户的本地配置与管理应用**。

MVP 阶段聚焦四类能力：

1. **配置管理**
   - 查看配置字段
   - 修改配置
   - 展示风险/重启提示
   - 支持配置迁移与兼容导入
2. **运行状态查看**
   - 查看 gateway / service / heartbeat 状态
   - 查看 runtime host 与 daemon 生命周期状态
3. **诊断与日志**
   - 查看 diagnostics / metrics / observer / logs
   - 查看任务与事件流
4. **会话与 memory**
   - 查看 session / memory 摘要
   - 导出 snapshot
   - 执行 memory migrate preview/apply

MVP **不包含**：

- 完整 UI 设计系统
- 多窗口/多宿主协同
- 远程云控制
- 复杂权限系统
- 完整插件市场/扩展生态

## 3. 技术边界

### 3.1 明确不做的事

`ourclaw-manager` 不直接依赖：

- `ourclaw/src/runtime/*` 内部状态对象
- `ourclaw/src/domain/*` 的副作用实现
- `ourclaw/src/interfaces/*` 的入口适配代码

### 3.2 优先复用的层

优先复用：

- `framework`
- `ourclaw` 中稳定的 contracts / config 纯逻辑
- 后续 `runtime_client`
- 后续 manager 自己的 view_models / services

### 3.3 运行时交互原则

MVP 阶段 manager 与 runtime 的交互统一走**命令/桥接客户端**，而不是直接 import runtime 实现。

推荐顺序：

1. `runtime_client` 封装命令调用
2. `services` 组合 runtime_client 与本地纯逻辑
3. `view_models` 提供 UI 友好模型

## 4. MVP 依赖契约面

### 4.1 第一优先级（必须接入）

- `config.*`
- `gateway.status`
- `service.*`
- `heartbeat.status`
- `diagnostics.*`
- `metrics.summary`
- `logs.recent`

### 4.2 第二优先级（推荐接入）

- `events.subscribe`
- `events.poll`
- `task.get`
- `task.by_request`
- `session.get`
- `session.compact`
- `memory.*`

### 4.3 暂缓接入

- `skills.*`
- `cron.*`
- `tunnel.*`
- `mcp.*`
- `hardware.*`

这些能力当前已可用，但仍建议作为 MVP 后续页或实验页接入，而不是第一阶段核心依赖面。

## 5. 模块拆分

基于当前 `ourclaw-manager/README.md`，MVP 建议按下面拆分：

### 5.1 `src/runtime_client/`

职责：

- 封装对 `ourclaw` runtime 的命令调用
- 提供 typed request/response
- 处理调用错误、超时、bridge transport 切换

第一版建议文件：

- `root.zig`
- `config_client.zig`
- `status_client.zig`
- `diagnostics_client.zig`
- `events_client.zig`
- `memory_client.zig`

### 5.2 `src/services/`

职责：

- 组合多个 runtime_client 调用
- 提供 manager 业务流程
- 做 manager 本地侧的编排与缓存

第一版建议文件：

- `config_service.zig`
- `status_service.zig`
- `diagnostics_service.zig`
- `memory_service.zig`

### 5.3 `src/view_models/`

职责：

- 把 runtime/services 输出转换成 UI 友好结构
- 聚合状态、风险、加载态、错误态

第一版建议文件：

- `config_view_model.zig`
- `status_view_model.zig`
- `diagnostics_view_model.zig`
- `logs_view_model.zig`

### 5.4 `src/host/`

职责：

- manager 本地宿主生命周期
- 日志初始化
- bridge/runtime_client 装配

### 5.5 `src/bridge/`

职责：

- UI 与 host 之间的桥接
- 将 view model/services 暴露给 UI 层

## 6. MVP 页面/能力映射

### 6.1 配置页

依赖：

- `config.get`
- `config.set`
- `config.migrate_preview`
- `config.migrate_apply`
- `config.compat_import`

输出：

- 配置字段列表
- 字段元数据
- 风险提示
- 是否需要重启

### 6.2 状态页

依赖：

- `gateway.status`
- `service.status`
- `heartbeat.status`

输出：

- service / daemon / runtime host / gateway 统一状态卡片

### 6.3 诊断页

依赖：

- `diagnostics.summary`
- `diagnostics.doctor`
- `metrics.summary`
- `observer.recent`
- `task.*`

### 6.4 日志/事件页

依赖：

- `logs.recent`
- `events.subscribe`
- `events.poll`

### 6.5 memory/session 页

依赖：

- `session.get`
- `session.compact`
- `memory.summary`
- `memory.retrieve`
- `memory.snapshot_export`
- `memory.migrate_preview`
- `memory.migrate_apply`

## 7. runtime_client 第一版责任

`TASK-020` 的核心目标不是“能调一两个命令”，而是建立 manager 侧统一调用层。

第一版至少要做到：

1. 统一 request 构造
2. 统一 error envelope 解析
3. 统一 success JSON 解析
4. 提供分域 client
5. 允许后续从 CLI/bridge 切到本地 IPC/HTTP 时不重写 services/view_models

## 8. view model 第一版责任

`TASK-021` 不直接做 UI，而是先稳定 UI 友好数据层。

第一版 view model 至少要负责：

- 加载态 / 错误态
- 字段分组
- 风险提示
- 状态聚合
- 诊断摘要聚合

## 9. host / bridge / services 最小闭环

`TASK-022` 的完成标准不是“文件存在”，而是：

- host 能初始化 runtime_client
- services 能消费 runtime_client
- view_models 能消费 services
- bridge 能把 view_models/services 暴露给 UI/宿主调用层

## 10. 延后项

以下能力明确延后：

- 完整 manager SDK
- 复杂事件订阅 UI
- tunnel / mcp / hardware 控制台页
- 多 profile / 多 runtime 实例
- 远程 runtime 管理
- 完整日志导出器

## 11. 建议实施顺序

1. `TASK-019`：规划文档落盘
2. `TASK-020`：`runtime_client` 第一版
3. `TASK-021`：最小 `view_models`
4. `TASK-022`：`host / bridge / services` 最小闭环

## 12. 一句结论

`ourclaw-manager` 的 MVP 应定位为：

> 一个基于稳定 runtime 契约面的本地配置与管理宿主，而不是第二套 runtime 实现。
