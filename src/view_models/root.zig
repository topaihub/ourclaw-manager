const std = @import("std");

pub const MODULE_NAME = "view_models";
pub const config_view_model = @import("config_view_model.zig");
pub const status_view_model = @import("status_view_model.zig");
pub const diagnostics_view_model = @import("diagnostics_view_model.zig");
pub const logs_view_model = @import("logs_view_model.zig");

pub const ModuleStage = enum {
    foundation,
};

pub const MODULE_STAGE: ModuleStage = .foundation;

pub const ConfigViewModel = config_view_model.ConfigViewModel;
pub const StatusViewModel = status_view_model.StatusViewModel;
pub const DiagnosticsViewModel = diagnostics_view_model.DiagnosticsViewModel;
pub const LogsViewModel = logs_view_model.LogsViewModel;

test "view_models scaffold exports are stable" {
    try std.testing.expectEqualStrings("view_models", MODULE_NAME);
    try std.testing.expect(MODULE_STAGE == .foundation);
}

test "view models consume runtime client results" {
    const rc = @import("../runtime_client/root.zig");
    const Mock = struct {
        fn invoke(ptr: *anyopaque, allocator: std.mem.Allocator, request: rc.RuntimeRequest) anyerror!rc.RuntimeCallResult {
            _ = ptr;
            if (std.mem.eql(u8, request.method, "gateway.status")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"running\":true,\"listenerReady\":true,\"bindHost\":\"127.0.0.1\",\"bindPort\":8787,\"requestCount\":1,\"activeConnections\":0,\"streamSubscriptions\":0,\"handlerAttached\":true}") };
            }
            if (std.mem.eql(u8, request.method, "service.status")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"serviceState\":\"running\",\"installed\":true,\"enabled\":true,\"autostart\":true,\"daemonState\":\"running\",\"restartBudgetRemaining\":2,\"gatewayRunning\":true,\"hostRunning\":true,\"hostLoopActive\":true,\"gatewayHandlerAttached\":true,\"bindHost\":\"127.0.0.1\",\"bindPort\":8787}") };
            }
            if (std.mem.eql(u8, request.method, "heartbeat.status")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"beatCount\":3,\"healthy\":true,\"lastBeatMs\":1,\"ageMs\":2,\"staleAfterMs\":15000}") };
            }
            if (std.mem.eql(u8, request.method, "diagnostics.summary")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"providers\":1,\"channels\":2,\"tools\":3,\"commands\":4,\"configEntries\":5,\"sessions\":6,\"memoryEntries\":7,\"observerEvents\":8,\"tasks\":{\"total\":9,\"queued\":1,\"running\":2},\"events\":{\"latestSeq\":10,\"subscriptions\":11},\"runtimeHost\":{},\"service\":{},\"metrics\":{}}}") };
            }
            if (std.mem.eql(u8, request.method, "metrics.summary")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"totalEvents\":1,\"commandStarted\":2,\"commandCompleted\":3,\"commandFailed\":4,\"activeTasks\":5,\"queueDepth\":6,\"maxQueueDepth\":7,\"correlatedStreamEvents\":8,\"lastExecutionId\":\"exec_1\",\"lastSessionId\":null}") };
            }
            if (std.mem.eql(u8, request.method, "observer.recent")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"totalCount\":1,\"events\":[],\"returnedCount\":0}") };
            }
            if (std.mem.eql(u8, request.method, "logs.recent")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"limit\":10,\"filters\":{},\"items\":[{\"tsUnixMs\":1,\"level\":\"info\",\"subsystem\":\"runtime\",\"message\":\"ok\",\"traceId\":null,\"requestId\":null,\"errorCode\":null,\"durationMs\":null}],\"count\":1}") };
            }
            if (std.mem.eql(u8, request.method, "events.poll")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"subscriptionId\":2,\"lastSeq\":10,\"hasMore\":false,\"events\":[{\"seq\":9,\"topic\":\"stream.output\",\"executionId\":\"exec_1\",\"sessionId\":\"sess_1\",\"subscriptionId\":2,\"payload\":{}}],\"eventCount\":1}") };
            }
            if (std.mem.eql(u8, request.method, "config.get")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"path\":\"gateway.port\",\"value\":8787}") };
            }
            return .{ .ok = true, .success_json = try std.fmt.allocPrint(allocator, "{{\"method\":\"{s}\"}}", .{request.method}) };
        }
    };

    var state: u8 = 0;
    const runtime = rc.RuntimeClient.init(std.testing.allocator, .{ .ptr = &state, .invoke = Mock.invoke });

    var config_vm = ConfigViewModel{};
    defer config_vm.deinit(std.testing.allocator);
    try config_vm.loadGet(rc.ConfigClient.init(runtime), "{\"path\":\"gateway.port\"}");
    try std.testing.expect(config_vm.payload_json != null);

    var status_vm = StatusViewModel{};
    defer status_vm.deinit(std.testing.allocator);
    try status_vm.load(rc.StatusClient.init(runtime));
    try std.testing.expect(status_vm.gateway_json != null);

    var diagnostics_vm = DiagnosticsViewModel{};
    defer diagnostics_vm.deinit(std.testing.allocator);
    try diagnostics_vm.load(rc.DiagnosticsClient.init(runtime), runtime);
    try std.testing.expect(diagnostics_vm.summary_json != null);

    var logs_vm = LogsViewModel{};
    defer logs_vm.deinit(std.testing.allocator);
    try logs_vm.load(rc.DiagnosticsClient.init(runtime), rc.EventsClient.init(runtime), "{}", "{}");
    try std.testing.expect(logs_vm.logs_json != null);
}
