const std = @import("std");
const host_model = @import("../host/root.zig");
const view_models = @import("../view_models/root.zig");

pub const MODULE_NAME = "bridge";

pub const ModuleStage = enum {
    foundation,
};

pub const MODULE_STAGE: ModuleStage = .foundation;

pub const ManagerBridge = struct {
    host: *host_model.ManagerHost,

    pub fn init(host: *host_model.ManagerHost) ManagerBridge {
        return .{ .host = host };
    }

    pub fn loadConfig(self: ManagerBridge, payload_json: []const u8) anyerror!view_models.ConfigViewModel {
        return self.host.services.config.loadConfig(payload_json);
    }

    pub fn loadStatus(self: ManagerBridge) anyerror!view_models.StatusViewModel {
        return self.host.services.status.loadStatus();
    }

    pub fn loadDiagnostics(self: ManagerBridge) anyerror!view_models.DiagnosticsViewModel {
        return self.host.services.diagnostics.loadDiagnostics();
    }

    pub fn loadLogs(self: ManagerBridge, logs_payload: []const u8, events_payload: []const u8) anyerror!view_models.LogsViewModel {
        return self.host.services.logs.loadLogs(logs_payload, events_payload);
    }
};

test "bridge exposes host-backed view model loading" {
    const rc = @import("../runtime_client/root.zig");
    const Mock = struct {
        fn invoke(ptr: *anyopaque, allocator: std.mem.Allocator, request: rc.RuntimeRequest) anyerror!rc.RuntimeCallResult {
            _ = ptr;
            return .{ .ok = true, .success_json = try std.fmt.allocPrint(allocator, "{{\"method\":\"{s}\"}}", .{request.method}) };
        }
    };

    var state: u8 = 0;
    const runtime = rc.RuntimeClient.init(std.testing.allocator, .{ .ptr = &state, .invoke = Mock.invoke });
    var host = host_model.ManagerHost.init(runtime);
    const bridge = ManagerBridge.init(&host);

    var status_vm = try bridge.loadStatus();
    defer status_vm.deinit(std.testing.allocator);
    try std.testing.expect(status_vm.service_json != null);
}
