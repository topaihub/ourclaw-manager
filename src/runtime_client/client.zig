const std = @import("std");
const types = @import("types.zig");

pub const RuntimeRequest = types.RuntimeRequest;
pub const RuntimeCallResult = types.RuntimeCallResult;

pub const RuntimeInvoker = struct {
    ptr: *anyopaque,
    invoke: *const fn (ptr: *anyopaque, allocator: std.mem.Allocator, request: RuntimeRequest) anyerror!RuntimeCallResult,
};

pub const RuntimeClient = struct {
    allocator: std.mem.Allocator,
    invoker: RuntimeInvoker,

    pub fn init(allocator: std.mem.Allocator, invoker: RuntimeInvoker) RuntimeClient {
        return .{ .allocator = allocator, .invoker = invoker };
    }

    pub fn call(self: RuntimeClient, method: []const u8, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.invoker.invoke(self.invoker.ptr, self.allocator, .{ .method = method, .payload_json = payload_json });
    }
};

test "runtime client delegates requests to invoker" {
    const Mock = struct {
        fn invoke(ptr: *anyopaque, allocator: std.mem.Allocator, request: RuntimeRequest) anyerror!RuntimeCallResult {
            _ = ptr;
            return .{ .ok = true, .success_json = try std.fmt.allocPrint(allocator, "{{\"method\":\"{s}\"}}", .{request.method}) };
        }
    };

    var state: u8 = 0;
    const client = RuntimeClient.init(std.testing.allocator, .{ .ptr = &state, .invoke = Mock.invoke });
    var result = try client.call("diagnostics.summary", "{}");
    defer result.deinit(std.testing.allocator);
    try std.testing.expect(result.ok);
    try std.testing.expect(std.mem.indexOf(u8, result.success_json.?, "diagnostics.summary") != null);
}
