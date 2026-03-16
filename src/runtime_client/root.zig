const std = @import("std");

pub const MODULE_NAME = "runtime_client";
pub const types = @import("types.zig");
pub const client = @import("client.zig");
pub const config_client = @import("config_client.zig");
pub const status_client = @import("status_client.zig");
pub const diagnostics_client = @import("diagnostics_client.zig");
pub const events_client = @import("events_client.zig");
pub const memory_client = @import("memory_client.zig");

pub const ModuleStage = enum {
    foundation,
};

pub const MODULE_STAGE: ModuleStage = .foundation;

pub const RuntimeRequest = types.RuntimeRequest;
pub const RuntimeCallResult = types.RuntimeCallResult;
pub const GatewayStatusSnapshot = types.GatewayStatusSnapshot;
pub const ServiceStatusSnapshot = types.ServiceStatusSnapshot;
pub const HeartbeatStatusSnapshot = types.HeartbeatStatusSnapshot;
pub const SessionSnapshot = types.SessionSnapshot;
pub const DiagnosticsSummarySnapshot = types.DiagnosticsSummarySnapshot;
pub const MetricsSummarySnapshot = types.MetricsSummarySnapshot;
pub const EventPollSnapshot = types.EventPollSnapshot;
pub const TaskSummarySnapshot = types.TaskSummarySnapshot;
pub const LogsRecentSnapshot = types.LogsRecentSnapshot;
pub const ObserverRecentSnapshot = types.ObserverRecentSnapshot;
pub const RuntimeInvoker = client.RuntimeInvoker;
pub const RuntimeClient = client.RuntimeClient;
pub const ConfigClient = config_client.ConfigClient;
pub const StatusClient = status_client.StatusClient;
pub const DiagnosticsClient = diagnostics_client.DiagnosticsClient;
pub const EventsClient = events_client.EventsClient;
pub const MemoryClient = memory_client.MemoryClient;

test "runtime_client scaffold exports are stable" {
    try std.testing.expectEqualStrings("runtime_client", MODULE_NAME);
    try std.testing.expect(MODULE_STAGE == .foundation);
}

test "runtime_client exposes domain-specific clients" {
    const Mock = struct {
        fn invoke(ptr: *anyopaque, allocator: std.mem.Allocator, request: RuntimeRequest) anyerror!RuntimeCallResult {
            _ = ptr;
            return .{ .ok = true, .success_json = try std.fmt.allocPrint(allocator, "{{\"method\":\"{s}\"}}", .{request.method}) };
        }
    };

    var state: u8 = 0;
    const runtime = RuntimeClient.init(std.testing.allocator, .{ .ptr = &state, .invoke = Mock.invoke });

    var config_result = try ConfigClient.init(runtime).get("{\"path\":\"gateway.port\"}");
    defer config_result.deinit(std.testing.allocator);
    try std.testing.expect(std.mem.indexOf(u8, config_result.success_json.?, "config.get") != null);

    var status_result = try StatusClient.init(runtime).serviceStatus();
    defer status_result.deinit(std.testing.allocator);
    try std.testing.expect(std.mem.indexOf(u8, status_result.success_json.?, "service.status") != null);

    var diagnostics_result = try DiagnosticsClient.init(runtime).summary();
    defer diagnostics_result.deinit(std.testing.allocator);
    try std.testing.expect(std.mem.indexOf(u8, diagnostics_result.success_json.?, "diagnostics.summary") != null);

    var events_result = try EventsClient.init(runtime).subscribe("{}");
    defer events_result.deinit(std.testing.allocator);
    try std.testing.expect(std.mem.indexOf(u8, events_result.success_json.?, "events.subscribe") != null);

    var memory_result = try MemoryClient.init(runtime).snapshotExport();
    defer memory_result.deinit(std.testing.allocator);
    try std.testing.expect(std.mem.indexOf(u8, memory_result.success_json.?, "memory.snapshot_export") != null);
}
