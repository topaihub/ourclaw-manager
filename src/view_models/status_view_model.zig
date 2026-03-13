const std = @import("std");
const runtime_client = @import("../runtime_client/root.zig");

pub const StatusViewModel = struct {
    gateway_json: ?[]u8 = null,
    service_json: ?[]u8 = null,
    heartbeat_json: ?[]u8 = null,
    has_error: bool = false,

    pub fn deinit(self: *StatusViewModel, allocator: std.mem.Allocator) void {
        if (self.gateway_json) |value| allocator.free(value);
        if (self.service_json) |value| allocator.free(value);
        if (self.heartbeat_json) |value| allocator.free(value);
    }

    pub fn load(self: *StatusViewModel, client: runtime_client.StatusClient) anyerror!void {
        var gateway = try client.gatewayStatus();
        defer gateway.deinit(client.runtime.allocator);
        var service = try client.serviceStatus();
        defer service.deinit(client.runtime.allocator);
        var heartbeat = try client.heartbeatStatus();
        defer heartbeat.deinit(client.runtime.allocator);

        self.has_error = !(gateway.ok and service.ok and heartbeat.ok);
        if (self.gateway_json) |value| client.runtime.allocator.free(value);
        if (self.service_json) |value| client.runtime.allocator.free(value);
        if (self.heartbeat_json) |value| client.runtime.allocator.free(value);
        self.gateway_json = if (gateway.success_json) |json| try client.runtime.allocator.dupe(u8, json) else null;
        self.service_json = if (service.success_json) |json| try client.runtime.allocator.dupe(u8, json) else null;
        self.heartbeat_json = if (heartbeat.success_json) |json| try client.runtime.allocator.dupe(u8, json) else null;
    }
};
