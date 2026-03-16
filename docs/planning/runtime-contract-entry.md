# ourclaw-manager runtime 契约接入入口

## 1. 目的

本文件是 `ourclaw-manager` 接入 `ourclaw` runtime 的最短入口说明。

在 manager MVP 阶段，默认不直接 import `ourclaw` 的 runtime/domain/interfaces 实现，而是优先通过稳定命令边界接入能力。

## 2. 必读文档

进入 manager 实现前，先读：

1. `ourclaw-manager/README.md`
2. `docs/planning/manager-prerequisite-contract-checklist.md`
3. `ourclaw/docs/architecture/manager-reuse.md`
4. `ourclaw/docs/planning/session-resume.md`
5. `ourclaw/docs/contracts/manager-runtime-surface.md`

## 3. MVP 推荐接入面

### 3.1 配置

- `config.get`
- `config.set`
- `config.migrate_preview`
- `config.migrate_apply`
- `config.compat_import`

### 3.2 状态

- `gateway.status`
- `service.status`
- `heartbeat.status`

### 3.3 诊断与观测

- `diagnostics.summary`
- `diagnostics.doctor`
- `metrics.summary`
- `logs.recent`
- `observer.recent`

### 3.4 事件与任务

- `events.subscribe`
- `events.poll`
- `task.get`
- `task.by_request`

### 3.5 会话与 memory

- `session.get`
- `session.compact`
- `memory.summary`
- `memory.retrieve`
- `memory.snapshot_export`
- `memory.migrate_preview`
- `memory.migrate_apply`

## 4. 暂缓绑定的面

虽然以下能力已可用，但当前仍建议作为次级/实验接入：

- `skills.*`
- `cron.*`
- `tunnel.*`
- `mcp.*`
- `hardware.*`

## 5. 一句结论

manager MVP 应优先消费 **config + status + diagnostics + events + memory** 这五类 runtime 契约面。
