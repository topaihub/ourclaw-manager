const std = @import("std");

pub const RuntimeClientError = struct {
    code: []u8,
    message: []u8,

    pub fn deinit(self: *RuntimeClientError, allocator: std.mem.Allocator) void {
        allocator.free(self.code);
        allocator.free(self.message);
    }
};

pub const RuntimeCallResult = struct {
    ok: bool,
    success_json: ?[]u8 = null,
    app_error: ?RuntimeClientError = null,

    pub fn deinit(self: *RuntimeCallResult, allocator: std.mem.Allocator) void {
        if (self.success_json) |json| allocator.free(json);
        if (self.app_error) |*err| err.deinit(allocator);
    }
};

pub const RuntimeRequest = struct {
    method: []const u8,
    payload_json: []const u8 = "{}",
};

pub const GatewayStatusSnapshot = struct {
    running: bool,
    listener_ready: bool,
    bind_host: []u8,
    bind_port: u16,
    handler_attached: bool,
    request_count: u64,
    active_connections: u64,
    stream_subscriptions: u64,

    pub fn deinit(self: *GatewayStatusSnapshot, allocator: std.mem.Allocator) void {
        allocator.free(self.bind_host);
    }
};

pub const ServiceStatusSnapshot = struct {
    service_state: []u8,
    installed: bool,
    enabled: bool,
    autostart: bool,
    daemon_state: []u8,
    restart_budget_remaining: u64,
    gateway_running: bool,
    host_running: bool,
    host_loop_active: bool,
    gateway_handler_attached: bool,
    bind_host: []u8,
    bind_port: u16,

    pub fn deinit(self: *ServiceStatusSnapshot, allocator: std.mem.Allocator) void {
        allocator.free(self.service_state);
        allocator.free(self.daemon_state);
        allocator.free(self.bind_host);
    }
};

pub const HeartbeatStatusSnapshot = struct {
    beat_count: u64,
    healthy: bool,
    last_beat_ms: ?u64,
    age_ms: ?u64,
    stale_after_ms: u64,
};

pub const SessionBudgetSnapshot = struct {
    provider_round_budget: u64 = 0,
    provider_rounds_remaining: u64 = 0,
    provider_attempt_budget: u64 = 0,
    provider_attempts_remaining: u64 = 0,
    tool_call_budget: u64 = 0,
    tool_calls_remaining: u64 = 0,
    provider_retry_budget: u64 = 0,
    total_deadline_ms: u64 = 0,
};

pub const SessionSnapshot = struct {
    session_id: []u8,
    event_count: u64,
    memory_entry_count: u64,
    tool_trace_count: u64,
    last_event_kind: ?[]u8,
    latest_summary_event: ?[]u8,
    latest_assistant_response: ?[]u8,
    provider_id: ?[]u8,
    model: ?[]u8,
    last_tool_id: ?[]u8,
    tool_rounds: u64,
    provider_latency_ms: ?u64,
    memory_entries_used: u64,
    last_error_code: ?[]u8,
    summary_text: []u8,
    summary_source_count: u64,
    budget: SessionBudgetSnapshot,

    pub fn deinit(self: *SessionSnapshot, allocator: std.mem.Allocator) void {
        allocator.free(self.session_id);
        freeOptional(allocator, &self.last_event_kind);
        freeOptional(allocator, &self.latest_summary_event);
        freeOptional(allocator, &self.latest_assistant_response);
        freeOptional(allocator, &self.provider_id);
        freeOptional(allocator, &self.model);
        freeOptional(allocator, &self.last_tool_id);
        freeOptional(allocator, &self.last_error_code);
        allocator.free(self.summary_text);
    }
};

pub const DiagnosticsSummarySnapshot = struct {
    providers: u64,
    channels: u64,
    tools: u64,
    commands: u64,
    config_entries: u64,
    sessions: u64,
    memory_entries: u64,
    observer_events: u64,
    task_total: u64,
    task_queued: u64,
    task_running: u64,
    event_latest_seq: u64,
    event_subscriptions: u64,
};

pub const MetricsSummarySnapshot = struct {
    total_events: u64,
    command_started: u64,
    command_completed: u64,
    command_failed: u64,
    active_tasks: u64,
    queue_depth: u64,
    max_queue_depth: u64,
    correlated_stream_events: u64,
    last_execution_id: ?[]u8,
    last_session_id: ?[]u8,

    pub fn deinit(self: *MetricsSummarySnapshot, allocator: std.mem.Allocator) void {
        freeOptional(allocator, &self.last_execution_id);
        freeOptional(allocator, &self.last_session_id);
    }
};

pub const EventPollItem = struct {
    topic: []u8,
    execution_id: ?[]u8,
    session_id: ?[]u8,

    pub fn deinit(self: *EventPollItem, allocator: std.mem.Allocator) void {
        allocator.free(self.topic);
        freeOptional(allocator, &self.execution_id);
        freeOptional(allocator, &self.session_id);
    }
};

pub const EventPollSnapshot = struct {
    subscription_id: u64,
    last_seq: u64,
    has_more: bool,
    event_count: u64,
    topics: []EventPollItem,

    pub fn deinit(self: *EventPollSnapshot, allocator: std.mem.Allocator) void {
        for (self.topics) |*item| item.deinit(allocator);
        allocator.free(self.topics);
    }
};

pub const ObserverRecentItem = struct {
    topic: []u8,
    execution_id: ?[]u8,
    session_id: ?[]u8,
    ts_unix_ms: u64,

    pub fn deinit(self: *ObserverRecentItem, allocator: std.mem.Allocator) void {
        allocator.free(self.topic);
        freeOptional(allocator, &self.execution_id);
        freeOptional(allocator, &self.session_id);
    }
};

pub const ObserverRecentSnapshot = struct {
    total_count: u64,
    returned_count: u64,
    events: []ObserverRecentItem,

    pub fn deinit(self: *ObserverRecentSnapshot, allocator: std.mem.Allocator) void {
        for (self.events) |*item| item.deinit(allocator);
        allocator.free(self.events);
    }
};

pub const TaskSummarySnapshot = struct {
    task_id: []u8,
    command: []u8,
    request_id: ?[]u8,
    state: []u8,
    error_code: ?[]u8,
    result: ?[]u8,

    pub fn deinit(self: *TaskSummarySnapshot, allocator: std.mem.Allocator) void {
        allocator.free(self.task_id);
        allocator.free(self.command);
        allocator.free(self.state);
        freeOptional(allocator, &self.request_id);
        freeOptional(allocator, &self.error_code);
        freeOptional(allocator, &self.result);
    }
};

pub const LogRecordSnapshot = struct {
    level: []u8,
    subsystem: []u8,
    message: []u8,
    error_code: ?[]u8,

    pub fn deinit(self: *LogRecordSnapshot, allocator: std.mem.Allocator) void {
        allocator.free(self.level);
        allocator.free(self.subsystem);
        allocator.free(self.message);
        freeOptional(allocator, &self.error_code);
    }
};

pub const LogsRecentSnapshot = struct {
    count: u64,
    items: []LogRecordSnapshot,

    pub fn deinit(self: *LogsRecentSnapshot, allocator: std.mem.Allocator) void {
        for (self.items) |*item| item.deinit(allocator);
        allocator.free(self.items);
    }
};

pub fn parseGatewayStatus(allocator: std.mem.Allocator, payload_json: []const u8) anyerror!GatewayStatusSnapshot {
    return .{
        .running = try requireBoolField(payload_json, "running"),
        .listener_ready = try requireBoolField(payload_json, "listenerReady"),
        .bind_host = try requireStringField(allocator, payload_json, "bindHost"),
        .bind_port = @intCast(try requireUnsignedField(payload_json, "bindPort")),
        .handler_attached = try requireBoolField(payload_json, "handlerAttached"),
        .request_count = try requireUnsignedField(payload_json, "requestCount"),
        .active_connections = try requireUnsignedField(payload_json, "activeConnections"),
        .stream_subscriptions = try requireUnsignedField(payload_json, "streamSubscriptions"),
    };
}

pub fn parseServiceStatus(allocator: std.mem.Allocator, payload_json: []const u8) anyerror!ServiceStatusSnapshot {
    return .{
        .service_state = try requireStringField(allocator, payload_json, "serviceState"),
        .installed = try requireBoolField(payload_json, "installed"),
        .enabled = try requireBoolField(payload_json, "enabled"),
        .autostart = try requireBoolField(payload_json, "autostart"),
        .daemon_state = try requireStringField(allocator, payload_json, "daemonState"),
        .restart_budget_remaining = try requireUnsignedField(payload_json, "restartBudgetRemaining"),
        .gateway_running = try requireBoolField(payload_json, "gatewayRunning"),
        .host_running = try requireBoolField(payload_json, "hostRunning"),
        .host_loop_active = try requireBoolField(payload_json, "hostLoopActive"),
        .gateway_handler_attached = try requireBoolField(payload_json, "gatewayHandlerAttached"),
        .bind_host = try requireStringField(allocator, payload_json, "bindHost"),
        .bind_port = @intCast(try requireUnsignedField(payload_json, "bindPort")),
    };
}

pub fn parseHeartbeatStatus(payload_json: []const u8) anyerror!HeartbeatStatusSnapshot {
    return .{
        .beat_count = try requireUnsignedField(payload_json, "beatCount"),
        .healthy = try requireBoolField(payload_json, "healthy"),
        .last_beat_ms = try optionalUnsignedField(payload_json, "lastBeatMs"),
        .age_ms = try optionalUnsignedField(payload_json, "ageMs"),
        .stale_after_ms = try requireUnsignedField(payload_json, "staleAfterMs"),
    };
}

pub fn parseSessionSnapshot(allocator: std.mem.Allocator, payload_json: []const u8) anyerror!SessionSnapshot {
    return .{
        .session_id = try requireStringField(allocator, payload_json, "sessionId"),
        .event_count = try requireUnsignedField(payload_json, "eventCount"),
        .memory_entry_count = try requireUnsignedField(payload_json, "memoryEntryCount"),
        .tool_trace_count = try requireUnsignedField(payload_json, "toolTraceCount"),
        .last_event_kind = try optionalStringField(allocator, payload_json, "lastEventKind"),
        .latest_summary_event = try optionalStringField(allocator, payload_json, "latestSummaryEvent"),
        .latest_assistant_response = try optionalStringField(allocator, payload_json, "latestAssistantResponse"),
        .provider_id = try optionalStringField(allocator, payload_json, "providerId"),
        .model = try optionalStringField(allocator, payload_json, "model"),
        .last_tool_id = try optionalStringField(allocator, payload_json, "lastToolId"),
        .tool_rounds = try requireUnsignedField(payload_json, "toolRounds"),
        .provider_latency_ms = try optionalUnsignedField(payload_json, "providerLatencyMs"),
        .memory_entries_used = try requireUnsignedField(payload_json, "memoryEntriesUsed"),
        .last_error_code = try optionalStringField(allocator, payload_json, "lastErrorCode"),
        .summary_text = try requireStringField(allocator, payload_json, "summaryText"),
        .summary_source_count = try requireUnsignedField(payload_json, "summarySourceCount"),
        .budget = .{
            .provider_round_budget = try requireUnsignedField(payload_json, "providerRoundBudget"),
            .provider_rounds_remaining = try requireUnsignedField(payload_json, "providerRoundsRemaining"),
            .provider_attempt_budget = try requireUnsignedField(payload_json, "providerAttemptBudget"),
            .provider_attempts_remaining = try requireUnsignedField(payload_json, "providerAttemptsRemaining"),
            .tool_call_budget = try requireUnsignedField(payload_json, "toolCallBudget"),
            .tool_calls_remaining = try requireUnsignedField(payload_json, "toolCallsRemaining"),
            .provider_retry_budget = try requireUnsignedField(payload_json, "providerRetryBudget"),
            .total_deadline_ms = try requireUnsignedField(payload_json, "totalDeadlineMs"),
        },
    };
}

pub fn parseDiagnosticsSummary(payload_json: []const u8) anyerror!DiagnosticsSummarySnapshot {
    return .{
        .providers = try requireUnsignedField(payload_json, "providers"),
        .channels = try requireUnsignedField(payload_json, "channels"),
        .tools = try requireUnsignedField(payload_json, "tools"),
        .commands = try requireUnsignedField(payload_json, "commands"),
        .config_entries = try requireUnsignedField(payload_json, "configEntries"),
        .sessions = try requireUnsignedField(payload_json, "sessions"),
        .memory_entries = try requireUnsignedField(payload_json, "memoryEntries"),
        .observer_events = try requireUnsignedField(payload_json, "observerEvents"),
        .task_total = try requireUnsignedField(payload_json, "total"),
        .task_queued = try requireUnsignedField(payload_json, "queued"),
        .task_running = try requireUnsignedField(payload_json, "running"),
        .event_latest_seq = try requireUnsignedField(payload_json, "latestSeq"),
        .event_subscriptions = try requireUnsignedField(payload_json, "subscriptions"),
    };
}

pub fn parseMetricsSummary(allocator: std.mem.Allocator, payload_json: []const u8) anyerror!MetricsSummarySnapshot {
    return .{
        .total_events = try requireUnsignedField(payload_json, "totalEvents"),
        .command_started = try requireUnsignedField(payload_json, "commandStarted"),
        .command_completed = try requireUnsignedField(payload_json, "commandCompleted"),
        .command_failed = try requireUnsignedField(payload_json, "commandFailed"),
        .active_tasks = try requireUnsignedField(payload_json, "activeTasks"),
        .queue_depth = try requireUnsignedField(payload_json, "queueDepth"),
        .max_queue_depth = try requireUnsignedField(payload_json, "maxQueueDepth"),
        .correlated_stream_events = try requireUnsignedField(payload_json, "correlatedStreamEvents"),
        .last_execution_id = try optionalStringField(allocator, payload_json, "lastExecutionId"),
        .last_session_id = try optionalStringField(allocator, payload_json, "lastSessionId"),
    };
}

pub fn parseEventPollSnapshot(allocator: std.mem.Allocator, payload_json: []const u8) anyerror!EventPollSnapshot {
    var items: std.ArrayListUnmanaged(EventPollItem) = .empty;
    errdefer {
        for (items.items) |*item| item.deinit(allocator);
        items.deinit(allocator);
    }

    var search_index: usize = 0;
    while (std.mem.indexOfPos(u8, payload_json, search_index, "\"topic\":\"")) |start| {
        const topic_start = start + 9;
        const topic_rest = payload_json[topic_start..];
        const topic_end = std.mem.indexOfScalar(u8, topic_rest, '"') orelse return error.InvalidJsonShape;
        const topic = try allocator.dupe(u8, topic_rest[0..topic_end]);

        const tail = payload_json[topic_start + topic_end ..];
        const execution_id = try optionalStringField(allocator, tail, "executionId");
        const session_id = try optionalStringField(allocator, tail, "sessionId");
        try items.append(allocator, .{ .topic = topic, .execution_id = execution_id, .session_id = session_id });
        search_index = topic_start + topic_end;
    }

    return .{
        .subscription_id = try requireUnsignedField(payload_json, "subscriptionId"),
        .last_seq = try requireUnsignedField(payload_json, "lastSeq"),
        .has_more = try requireBoolField(payload_json, "hasMore"),
        .event_count = try requireUnsignedField(payload_json, "eventCount"),
        .topics = try items.toOwnedSlice(allocator),
    };
}

pub fn parseObserverRecentSnapshot(allocator: std.mem.Allocator, payload_json: []const u8) anyerror!ObserverRecentSnapshot {
    var items: std.ArrayListUnmanaged(ObserverRecentItem) = .empty;
    errdefer {
        for (items.items) |*item| item.deinit(allocator);
        items.deinit(allocator);
    }

    var search_index: usize = 0;
    while (std.mem.indexOfPos(u8, payload_json, search_index, "\"topic\":\"")) |start| {
        const segment = payload_json[start..];
        const topic = try requireStringField(allocator, segment, "topic");
        const execution_id = try optionalStringField(allocator, segment, "executionId");
        const session_id = try optionalStringField(allocator, segment, "sessionId");
        const ts_unix_ms = try requireUnsignedField(segment, "tsUnixMs");
        try items.append(allocator, .{ .topic = topic, .execution_id = execution_id, .session_id = session_id, .ts_unix_ms = ts_unix_ms });
        search_index = start + 8;
    }

    return .{
        .total_count = try requireUnsignedField(payload_json, "totalCount"),
        .returned_count = try requireUnsignedField(payload_json, "returnedCount"),
        .events = try items.toOwnedSlice(allocator),
    };
}

pub fn parseTaskSummary(allocator: std.mem.Allocator, payload_json: []const u8) anyerror!TaskSummarySnapshot {
    return .{
        .task_id = try requireStringField(allocator, payload_json, "taskId"),
        .command = try requireStringField(allocator, payload_json, "command"),
        .request_id = try optionalStringField(allocator, payload_json, "requestId"),
        .state = try requireStringField(allocator, payload_json, "state"),
        .error_code = try optionalStringField(allocator, payload_json, "errorCode"),
        .result = try optionalStringField(allocator, payload_json, "result"),
    };
}

pub fn parseLogsRecent(allocator: std.mem.Allocator, payload_json: []const u8) anyerror!LogsRecentSnapshot {
    var items: std.ArrayListUnmanaged(LogRecordSnapshot) = .empty;
    errdefer {
        for (items.items) |*item| item.deinit(allocator);
        items.deinit(allocator);
    }

    var search_index: usize = 0;
    while (std.mem.indexOfPos(u8, payload_json, search_index, "\"level\":\"")) |start| {
        const segment = payload_json[start..];
        const level = try requireStringField(allocator, segment, "level");
        const subsystem = try requireStringField(allocator, segment, "subsystem");
        const message = try requireStringField(allocator, segment, "message");
        const error_code = try optionalStringField(allocator, segment, "errorCode");
        try items.append(allocator, .{ .level = level, .subsystem = subsystem, .message = message, .error_code = error_code });
        search_index = start + 8;
    }

    return .{
        .count = try requireUnsignedField(payload_json, "count"),
        .items = try items.toOwnedSlice(allocator),
    };
}

fn requireStringField(allocator: std.mem.Allocator, payload_json: []const u8, key: []const u8) anyerror![]u8 {
    return (try optionalStringField(allocator, payload_json, key)) orelse error.MissingField;
}

fn optionalStringField(allocator: std.mem.Allocator, payload_json: []const u8, key: []const u8) anyerror!?[]u8 {
    var marker_buf: [128]u8 = undefined;
    const string_marker = try std.fmt.bufPrint(&marker_buf, "\"{s}\":\"", .{key});
    if (std.mem.indexOf(u8, payload_json, string_marker)) |start| {
        const value_start = start + string_marker.len;
        const rest = payload_json[value_start..];
        const value_end = std.mem.indexOfScalar(u8, rest, '"') orelse return error.InvalidJsonShape;
        return try allocator.dupe(u8, rest[0..value_end]);
    }

    var null_marker_buf: [128]u8 = undefined;
    const null_marker = try std.fmt.bufPrint(&null_marker_buf, "\"{s}\":null", .{key});
    if (std.mem.indexOf(u8, payload_json, null_marker) != null) return null;
    return null;
}

fn requireUnsignedField(payload_json: []const u8, key: []const u8) anyerror!u64 {
    return (try optionalUnsignedField(payload_json, key)) orelse error.MissingField;
}

fn optionalUnsignedField(payload_json: []const u8, key: []const u8) anyerror!?u64 {
    var marker_buf: [128]u8 = undefined;
    const marker = try std.fmt.bufPrint(&marker_buf, "\"{s}\":", .{key});
    const start = std.mem.indexOf(u8, payload_json, marker) orelse return null;
    const value_start = start + marker.len;
    const rest = payload_json[value_start..];
    if (std.mem.startsWith(u8, rest, "null")) return null;
    var end: usize = 0;
    while (end < rest.len and rest[end] >= '0' and rest[end] <= '9') : (end += 1) {}
    if (end == 0) return error.InvalidJsonShape;
    return try std.fmt.parseUnsigned(u64, rest[0..end], 10);
}

fn requireBoolField(payload_json: []const u8, key: []const u8) anyerror!bool {
    var marker_buf: [128]u8 = undefined;
    const marker = try std.fmt.bufPrint(&marker_buf, "\"{s}\":", .{key});
    const start = std.mem.indexOf(u8, payload_json, marker) orelse return error.MissingField;
    const value_start = start + marker.len;
    const rest = payload_json[value_start..];
    if (std.mem.startsWith(u8, rest, "true")) return true;
    if (std.mem.startsWith(u8, rest, "false")) return false;
    return error.InvalidJsonShape;
}

fn freeOptional(allocator: std.mem.Allocator, value: *?[]u8) void {
    if (value.*) |owned| allocator.free(owned);
    value.* = null;
}

test "runtime client types parse status snapshots" {
    var gateway = try parseGatewayStatus(std.testing.allocator, "{\"running\":true,\"listenerReady\":false,\"bindHost\":\"127.0.0.1\",\"bindPort\":8787,\"requestCount\":12,\"activeConnections\":2,\"streamSubscriptions\":3,\"handlerAttached\":true}");
    defer gateway.deinit(std.testing.allocator);
    try std.testing.expect(gateway.running);
    try std.testing.expectEqualStrings("127.0.0.1", gateway.bind_host);

    var service = try parseServiceStatus(std.testing.allocator, "{\"serviceState\":\"running\",\"installed\":true,\"enabled\":true,\"autostart\":false,\"daemonState\":\"running\",\"restartBudgetRemaining\":2,\"gatewayRunning\":true,\"hostRunning\":true,\"hostLoopActive\":true,\"gatewayHandlerAttached\":true,\"bindHost\":\"127.0.0.1\",\"bindPort\":8787}");
    defer service.deinit(std.testing.allocator);
    try std.testing.expectEqualStrings("running", service.service_state);
    try std.testing.expectEqual(@as(u64, 2), service.restart_budget_remaining);

    const heartbeat = try parseHeartbeatStatus("{\"beatCount\":7,\"healthy\":true,\"lastBeatMs\":123,\"ageMs\":4,\"staleAfterMs\":15000}");
    try std.testing.expectEqual(@as(u64, 7), heartbeat.beat_count);
    try std.testing.expect(heartbeat.healthy);
}

test "runtime client types parse session snapshot with budget" {
    var snapshot = try parseSessionSnapshot(std.testing.allocator, "{\"sessionId\":\"sess_01\",\"eventCount\":10,\"memoryEntryCount\":4,\"toolTraceCount\":2,\"lastEventKind\":\"session.turn.completed\",\"latestSummaryEvent\":null,\"latestAssistantResponse\":\"hello\",\"providerId\":\"openai\",\"model\":\"gpt-4o-mini\",\"lastToolId\":\"echo\",\"toolRounds\":1,\"providerRoundBudget\":4,\"providerRoundsRemaining\":3,\"providerAttemptBudget\":8,\"providerAttemptsRemaining\":7,\"toolCallBudget\":3,\"toolCallsRemaining\":2,\"providerRetryBudget\":1,\"totalDeadlineMs\":250,\"providerLatencyMs\":42,\"memoryEntriesUsed\":3,\"lastErrorCode\":null,\"summaryText\":\"summary\",\"summarySourceCount\":2}");
    defer snapshot.deinit(std.testing.allocator);

    try std.testing.expectEqualStrings("sess_01", snapshot.session_id);
    try std.testing.expectEqual(@as(u64, 8), snapshot.budget.provider_attempt_budget);
    try std.testing.expectEqual(@as(u64, 250), snapshot.budget.total_deadline_ms);
    try std.testing.expect(snapshot.last_error_code == null);
}

test "runtime client types parse diagnostics and events snapshots" {
    const diagnostics = try parseDiagnosticsSummary("{\"providers\":1,\"channels\":2,\"tools\":3,\"commands\":4,\"configEntries\":5,\"sessions\":6,\"memoryEntries\":7,\"observerEvents\":8,\"tasks\":{\"total\":9,\"queued\":1,\"running\":2},\"events\":{\"latestSeq\":10,\"subscriptions\":11},\"runtimeHost\":{},\"service\":{},\"metrics\":{}}}");
    try std.testing.expectEqual(@as(u64, 9), diagnostics.task_total);

    var metrics = try parseMetricsSummary(std.testing.allocator, "{\"totalEvents\":1,\"commandStarted\":2,\"commandCompleted\":3,\"commandFailed\":4,\"activeTasks\":5,\"queueDepth\":6,\"maxQueueDepth\":7,\"correlatedStreamEvents\":8,\"lastExecutionId\":\"exec_1\",\"lastSessionId\":null}");
    defer metrics.deinit(std.testing.allocator);
    try std.testing.expectEqualStrings("exec_1", metrics.last_execution_id.?);

    var events = try parseEventPollSnapshot(std.testing.allocator, "{\"subscriptionId\":2,\"lastSeq\":10,\"hasMore\":false,\"events\":[{\"seq\":9,\"topic\":\"stream.output\",\"executionId\":\"exec_1\",\"sessionId\":\"sess_1\",\"subscriptionId\":2,\"payload\":{}}],\"eventCount\":1}");
    defer events.deinit(std.testing.allocator);
    try std.testing.expectEqual(@as(u64, 1), events.event_count);
    try std.testing.expectEqualStrings("stream.output", events.topics[0].topic);

    var task = try parseTaskSummary(std.testing.allocator, "{\"taskId\":\"task_1\",\"command\":\"diagnostics.doctor\",\"requestId\":\"req_1\",\"state\":\"running\",\"errorCode\":null,\"result\":null}");
    defer task.deinit(std.testing.allocator);
    try std.testing.expectEqualStrings("task_1", task.task_id);

    var logs = try parseLogsRecent(std.testing.allocator, "{\"limit\":10,\"filters\":{},\"items\":[{\"tsUnixMs\":1,\"level\":\"info\",\"subsystem\":\"runtime\",\"message\":\"ok\",\"traceId\":null,\"requestId\":null,\"errorCode\":null,\"durationMs\":null}],\"count\":1}");
    defer logs.deinit(std.testing.allocator);
    try std.testing.expectEqual(@as(u64, 1), logs.count);
    try std.testing.expectEqualStrings("runtime", logs.items[0].subsystem);

    var observer = try parseObserverRecentSnapshot(std.testing.allocator, "{\"totalCount\":1,\"events\":[{\"topic\":\"stream.output\",\"tsUnixMs\":1,\"executionId\":\"exec_1\",\"sessionId\":\"sess_1\",\"payload\":{}}],\"returnedCount\":1}");
    defer observer.deinit(std.testing.allocator);
    try std.testing.expectEqual(@as(u64, 1), observer.returned_count);
    try std.testing.expectEqualStrings("stream.output", observer.events[0].topic);
}
