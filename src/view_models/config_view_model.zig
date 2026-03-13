const std = @import("std");
const runtime_client = @import("../runtime_client/root.zig");

pub const ConfigViewModel = struct {
    is_loading: bool = false,
    has_error: bool = false,
    error_code: ?[]u8 = null,
    payload_json: ?[]u8 = null,

    pub fn deinit(self: *ConfigViewModel, allocator: std.mem.Allocator) void {
        if (self.error_code) |value| allocator.free(value);
        if (self.payload_json) |value| allocator.free(value);
    }

    pub fn loadGet(self: *ConfigViewModel, client: runtime_client.ConfigClient, payload_json: []const u8) anyerror!void {
        self.is_loading = true;
        defer self.is_loading = false;
        var result = try client.get(payload_json);
        defer result.deinit(client.runtime.allocator);
        try self.applyResult(client.runtime.allocator, result);
    }

    pub fn loadSet(self: *ConfigViewModel, client: runtime_client.ConfigClient, payload_json: []const u8) anyerror!void {
        self.is_loading = true;
        defer self.is_loading = false;
        var result = try client.set(payload_json);
        defer result.deinit(client.runtime.allocator);
        try self.applyResult(client.runtime.allocator, result);
    }

    fn applyResult(self: *ConfigViewModel, allocator: std.mem.Allocator, result: runtime_client.RuntimeCallResult) anyerror!void {
        if (self.error_code) |value| allocator.free(value);
        if (self.payload_json) |value| allocator.free(value);
        self.has_error = !result.ok;
        self.error_code = if (result.app_error) |err| try allocator.dupe(u8, err.code) else null;
        self.payload_json = if (result.success_json) |json| try allocator.dupe(u8, json) else null;
    }
};
