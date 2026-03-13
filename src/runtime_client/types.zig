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
