const std = @import("std");
const runtime_client = @import("../runtime_client/root.zig");

pub const StatusViewModel = struct {
    gateway_json: ?[]u8 = null,
    service_json: ?[]u8 = null,
    heartbeat_json: ?[]u8 = null,
    gateway_snapshot: ?runtime_client.GatewayStatusSnapshot = null,
    service_snapshot: ?runtime_client.ServiceStatusSnapshot = null,
    heartbeat_snapshot: ?runtime_client.HeartbeatStatusSnapshot = null,
    has_error: bool = false,

    pub fn deinit(self: *StatusViewModel, allocator: std.mem.Allocator) void {
        if (self.gateway_json) |value| allocator.free(value);
        if (self.service_json) |value| allocator.free(value);
        if (self.heartbeat_json) |value| allocator.free(value);
        if (self.gateway_snapshot) |*value| value.deinit(allocator);
        if (self.service_snapshot) |*value| value.deinit(allocator);
    }

    pub fn load(self: *StatusViewModel, client: runtime_client.StatusClient) anyerror!void {
        var gateway = try client.gatewayStatus();
        defer gateway.deinit(client.runtime.allocator);
        var service = try client.serviceStatus();
        defer service.deinit(client.runtime.allocator);
        var heartbeat = try client.heartbeatStatus();
        defer heartbeat.deinit(client.runtime.allocator);

        var next_gateway_snapshot = try client.gatewayStatusTyped();
        errdefer next_gateway_snapshot.deinit(client.runtime.allocator);
        var next_service_snapshot = try client.serviceStatusTyped();
        errdefer next_service_snapshot.deinit(client.runtime.allocator);
        const next_heartbeat_snapshot = try client.heartbeatStatusTyped();

        self.has_error = !(gateway.ok and service.ok and heartbeat.ok);
        if (self.gateway_json) |value| client.runtime.allocator.free(value);
        if (self.service_json) |value| client.runtime.allocator.free(value);
        if (self.heartbeat_json) |value| client.runtime.allocator.free(value);
        if (self.gateway_snapshot) |*value| value.deinit(client.runtime.allocator);
        if (self.service_snapshot) |*value| value.deinit(client.runtime.allocator);
        self.gateway_json = if (gateway.success_json) |json| try client.runtime.allocator.dupe(u8, json) else null;
        self.service_json = if (service.success_json) |json| try client.runtime.allocator.dupe(u8, json) else null;
        self.heartbeat_json = if (heartbeat.success_json) |json| try client.runtime.allocator.dupe(u8, json) else null;
        self.gateway_snapshot = next_gateway_snapshot;
        self.service_snapshot = next_service_snapshot;
        self.heartbeat_snapshot = next_heartbeat_snapshot;
    }
};
