# ourclaw-manager

`ourclaw-manager` 是未来面向用户的配置与管理应用骨架。

它的目标是帮助用户：

- 配置 `ourclaw`
- 查看日志和诊断信息
- 管理服务和运行状态
- 通过本地宿主与 runtime 交互

## 当前状态

- 已初始化 Zig 工程骨架
- 当前复用 `framework` 作为通用基础层
- 未来将通过 `runtime_client` 与 `ourclaw` 交互

## 模块方向

- `src/host/`
- `src/bridge/`
- `src/runtime_client/`
- `src/services/`
- `src/view_models/`
