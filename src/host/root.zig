const std = @import("std");
const runtime_client = @import("../runtime_client/root.zig");
const services = @import("../services/root.zig");

pub const MODULE_NAME = "host";

pub const ModuleStage = enum {
    foundation,
};

pub const MODULE_STAGE: ModuleStage = .foundation;

pub const ManagerHost = struct {
    runtime: runtime_client.RuntimeClient,
    services: services.ManagerServices,

    pub fn init(runtime: runtime_client.RuntimeClient) ManagerHost {
        return .{ .runtime = runtime, .services = services.ManagerServices.init(runtime) };
    }
};

test "host assembles runtime client and services" {
    const rc = runtime_client;
    const Mock = struct {
        fn invoke(ptr: *anyopaque, allocator: std.mem.Allocator, request: rc.RuntimeRequest) anyerror!rc.RuntimeCallResult {
            _ = ptr;
            return .{ .ok = true, .success_json = try std.fmt.allocPrint(allocator, "{{\"method\":\"{s}\"}}", .{request.method}) };
        }
    };

    var state: u8 = 0;
    const runtime = rc.RuntimeClient.init(std.testing.allocator, .{ .ptr = &state, .invoke = Mock.invoke });
    const host = ManagerHost.init(runtime);
    _ = host;
    try std.testing.expect(MODULE_STAGE == .foundation);
}
