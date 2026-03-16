const std = @import("std");
const client_model = @import("client.zig");
const types = @import("types.zig");

pub const RuntimeClient = client_model.RuntimeClient;
pub const RuntimeCallResult = types.RuntimeCallResult;
pub const DiagnosticsSummarySnapshot = types.DiagnosticsSummarySnapshot;
pub const MetricsSummarySnapshot = types.MetricsSummarySnapshot;
pub const LogsRecentSnapshot = types.LogsRecentSnapshot;
pub const ObserverRecentSnapshot = types.ObserverRecentSnapshot;

pub const DiagnosticsClient = struct {
    runtime: RuntimeClient,

    pub fn init(runtime: RuntimeClient) DiagnosticsClient {
        return .{ .runtime = runtime };
    }

    pub fn summary(self: DiagnosticsClient) anyerror!RuntimeCallResult {
        return self.runtime.call("diagnostics.summary", "{}");
    }

    pub fn summaryTyped(self: DiagnosticsClient) anyerror!DiagnosticsSummarySnapshot {
        var result = try self.summary();
        defer result.deinit(self.runtime.allocator);
        if (!result.ok or result.success_json == null) return error.RuntimeCallFailed;
        return types.parseDiagnosticsSummary(result.success_json.?);
    }

    pub fn doctor(self: DiagnosticsClient) anyerror!RuntimeCallResult {
        return self.runtime.call("diagnostics.doctor", "{}");
    }

    pub fn metrics(self: DiagnosticsClient) anyerror!RuntimeCallResult {
        return self.runtime.call("metrics.summary", "{}");
    }

    pub fn metricsTyped(self: DiagnosticsClient) anyerror!MetricsSummarySnapshot {
        var result = try self.metrics();
        defer result.deinit(self.runtime.allocator);
        if (!result.ok or result.success_json == null) return error.RuntimeCallFailed;
        return types.parseMetricsSummary(self.runtime.allocator, result.success_json.?);
    }

    pub fn logsRecent(self: DiagnosticsClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("logs.recent", payload_json);
    }

    pub fn logsRecentTyped(self: DiagnosticsClient, payload_json: []const u8) anyerror!LogsRecentSnapshot {
        var result = try self.logsRecent(payload_json);
        defer result.deinit(self.runtime.allocator);
        if (!result.ok or result.success_json == null) return error.RuntimeCallFailed;
        return types.parseLogsRecent(self.runtime.allocator, result.success_json.?);
    }

    pub fn observerRecent(self: DiagnosticsClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("observer.recent", payload_json);
    }

    pub fn observerRecentTyped(self: DiagnosticsClient, payload_json: []const u8) anyerror!ObserverRecentSnapshot {
        var result = try self.observerRecent(payload_json);
        defer result.deinit(self.runtime.allocator);
        if (!result.ok or result.success_json == null) return error.RuntimeCallFailed;
        return types.parseObserverRecentSnapshot(self.runtime.allocator, result.success_json.?);
    }
};

test "diagnostics client exposes typed contract readers" {
    const Mock = struct {
        fn invoke(ptr: *anyopaque, allocator: std.mem.Allocator, request: types.RuntimeRequest) anyerror!RuntimeCallResult {
            _ = ptr;
            if (std.mem.eql(u8, request.method, "diagnostics.summary")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"providers\":1,\"channels\":2,\"tools\":3,\"commands\":4,\"configEntries\":5,\"sessions\":6,\"memoryEntries\":7,\"observerEvents\":8,\"tasks\":{\"total\":9,\"queued\":1,\"running\":2},\"events\":{\"latestSeq\":10,\"subscriptions\":11},\"runtimeHost\":{},\"service\":{},\"metrics\":{}}}") };
            }
            if (std.mem.eql(u8, request.method, "metrics.summary")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"totalEvents\":1,\"commandStarted\":2,\"commandCompleted\":3,\"commandFailed\":4,\"activeTasks\":5,\"queueDepth\":6,\"maxQueueDepth\":7,\"correlatedStreamEvents\":8,\"lastExecutionId\":\"exec_1\",\"lastSessionId\":null}") };
            }
            if (std.mem.eql(u8, request.method, "observer.recent")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"totalCount\":1,\"events\":[{\"topic\":\"stream.output\",\"tsUnixMs\":1,\"executionId\":\"exec_1\",\"sessionId\":\"sess_1\",\"payload\":{}}],\"returnedCount\":1}") };
            }
            return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"limit\":10,\"filters\":{},\"items\":[{\"tsUnixMs\":1,\"level\":\"info\",\"subsystem\":\"runtime\",\"message\":\"ok\",\"traceId\":null,\"requestId\":null,\"errorCode\":null,\"durationMs\":null}],\"count\":1}") };
        }
    };

    var state: u8 = 0;
    const client = DiagnosticsClient.init(RuntimeClient.init(std.testing.allocator, .{ .ptr = &state, .invoke = Mock.invoke }));
    const summary = try client.summaryTyped();
    try std.testing.expectEqual(@as(u64, 9), summary.task_total);

    var metrics = try client.metricsTyped();
    defer metrics.deinit(std.testing.allocator);
    try std.testing.expectEqualStrings("exec_1", metrics.last_execution_id.?);

    var logs = try client.logsRecentTyped("{}");
    defer logs.deinit(std.testing.allocator);
    try std.testing.expectEqual(@as(u64, 1), logs.count);

    var observer = try client.observerRecentTyped("{}");
    defer observer.deinit(std.testing.allocator);
    try std.testing.expectEqual(@as(u64, 1), observer.returned_count);
}
