const std = @import("std");
const client_model = @import("client.zig");
const types = @import("types.zig");

pub const RuntimeClient = client_model.RuntimeClient;
pub const RuntimeCallResult = types.RuntimeCallResult;
pub const GatewayStatusSnapshot = types.GatewayStatusSnapshot;
pub const ServiceStatusSnapshot = types.ServiceStatusSnapshot;
pub const HeartbeatStatusSnapshot = types.HeartbeatStatusSnapshot;

pub const StatusClient = struct {
    runtime: RuntimeClient,

    pub fn init(runtime: RuntimeClient) StatusClient {
        return .{ .runtime = runtime };
    }

    pub fn gatewayStatus(self: StatusClient) anyerror!RuntimeCallResult {
        return self.runtime.call("gateway.status", "{}");
    }

    pub fn gatewayStatusTyped(self: StatusClient) anyerror!GatewayStatusSnapshot {
        var result = try self.gatewayStatus();
        defer result.deinit(self.runtime.allocator);
        if (!result.ok or result.success_json == null) return error.RuntimeCallFailed;
        return types.parseGatewayStatus(self.runtime.allocator, result.success_json.?);
    }

    pub fn serviceStatus(self: StatusClient) anyerror!RuntimeCallResult {
        return self.runtime.call("service.status", "{}");
    }

    pub fn serviceStatusTyped(self: StatusClient) anyerror!ServiceStatusSnapshot {
        var result = try self.serviceStatus();
        defer result.deinit(self.runtime.allocator);
        if (!result.ok or result.success_json == null) return error.RuntimeCallFailed;
        return types.parseServiceStatus(self.runtime.allocator, result.success_json.?);
    }

    pub fn heartbeatStatus(self: StatusClient) anyerror!RuntimeCallResult {
        return self.runtime.call("heartbeat.status", "{}");
    }

    pub fn heartbeatStatusTyped(self: StatusClient) anyerror!HeartbeatStatusSnapshot {
        var result = try self.heartbeatStatus();
        defer result.deinit(self.runtime.allocator);
        if (!result.ok or result.success_json == null) return error.RuntimeCallFailed;
        return types.parseHeartbeatStatus(result.success_json.?);
    }
};

test "status client exposes typed contract readers" {
    const Mock = struct {
        fn invoke(ptr: *anyopaque, allocator: std.mem.Allocator, request: types.RuntimeRequest) anyerror!RuntimeCallResult {
            _ = ptr;
            if (std.mem.eql(u8, request.method, "gateway.status")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"running\":true,\"listenerReady\":true,\"bindHost\":\"127.0.0.1\",\"bindPort\":8787,\"requestCount\":1,\"activeConnections\":0,\"streamSubscriptions\":0,\"handlerAttached\":true}") };
            }
            if (std.mem.eql(u8, request.method, "service.status")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"serviceState\":\"running\",\"installed\":true,\"enabled\":true,\"autostart\":true,\"daemonState\":\"running\",\"restartBudgetRemaining\":2,\"gatewayRunning\":true,\"hostRunning\":true,\"hostLoopActive\":true,\"gatewayHandlerAttached\":true,\"bindHost\":\"127.0.0.1\",\"bindPort\":8787}") };
            }
            return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"beatCount\":3,\"healthy\":true,\"lastBeatMs\":1,\"ageMs\":2,\"staleAfterMs\":15000}") };
        }
    };

    var state: u8 = 0;
    const client = StatusClient.init(RuntimeClient.init(std.testing.allocator, .{ .ptr = &state, .invoke = Mock.invoke }));

    var gateway = try client.gatewayStatusTyped();
    defer gateway.deinit(std.testing.allocator);
    try std.testing.expect(gateway.running);

    var service = try client.serviceStatusTyped();
    defer service.deinit(std.testing.allocator);
    try std.testing.expectEqualStrings("running", service.service_state);

    const heartbeat = try client.heartbeatStatusTyped();
    try std.testing.expect(heartbeat.healthy);
}
