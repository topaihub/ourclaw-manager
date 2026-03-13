const std = @import("std");
const runtime_client = @import("../runtime_client/root.zig");

pub const MODULE_NAME = "services";
pub const config_service = @import("config_service.zig");
pub const status_service = @import("status_service.zig");
pub const diagnostics_service = @import("diagnostics_service.zig");
pub const logs_service = @import("logs_service.zig");

pub const ModuleStage = enum {
    foundation,
};

pub const MODULE_STAGE: ModuleStage = .foundation;

pub const ConfigService = config_service.ConfigService;
pub const StatusService = status_service.StatusService;
pub const DiagnosticsService = diagnostics_service.DiagnosticsService;
pub const LogsService = logs_service.LogsService;

pub const ManagerServices = struct {
    config: ConfigService,
    status: StatusService,
    diagnostics: DiagnosticsService,
    logs: LogsService,

    pub fn init(runtime: runtime_client.RuntimeClient) ManagerServices {
        return .{
            .config = ConfigService.init(runtime_client.ConfigClient.init(runtime)),
            .status = StatusService.init(runtime_client.StatusClient.init(runtime)),
            .diagnostics = DiagnosticsService.init(runtime_client.DiagnosticsClient.init(runtime), runtime),
            .logs = LogsService.init(runtime_client.DiagnosticsClient.init(runtime), runtime_client.EventsClient.init(runtime)),
        };
    }
};

test "services scaffold exports are stable" {
    try std.testing.expectEqualStrings("services", MODULE_NAME);
    try std.testing.expect(MODULE_STAGE == .foundation);
}

test "services assemble view model producers" {
    const rc = runtime_client;
    const Mock = struct {
        fn invoke(ptr: *anyopaque, allocator: std.mem.Allocator, request: rc.RuntimeRequest) anyerror!rc.RuntimeCallResult {
            _ = ptr;
            return .{ .ok = true, .success_json = try std.fmt.allocPrint(allocator, "{{\"method\":\"{s}\"}}", .{request.method}) };
        }
    };

    var state: u8 = 0;
    const runtime = rc.RuntimeClient.init(std.testing.allocator, .{ .ptr = &state, .invoke = Mock.invoke });
    const assembled = ManagerServices.init(runtime);

    var config_vm = try assembled.config.loadConfig("{}");
    defer config_vm.deinit(std.testing.allocator);
    try std.testing.expect(config_vm.payload_json != null);
}
