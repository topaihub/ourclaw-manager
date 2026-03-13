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
