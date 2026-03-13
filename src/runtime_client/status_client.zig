const client_model = @import("client.zig");
const types = @import("types.zig");

pub const RuntimeClient = client_model.RuntimeClient;
pub const RuntimeCallResult = types.RuntimeCallResult;

pub const StatusClient = struct {
    runtime: RuntimeClient,

    pub fn init(runtime: RuntimeClient) StatusClient {
        return .{ .runtime = runtime };
    }

    pub fn gatewayStatus(self: StatusClient) anyerror!RuntimeCallResult {
        return self.runtime.call("gateway.status", "{}");
    }

    pub fn serviceStatus(self: StatusClient) anyerror!RuntimeCallResult {
        return self.runtime.call("service.status", "{}");
    }

    pub fn heartbeatStatus(self: StatusClient) anyerror!RuntimeCallResult {
        return self.runtime.call("heartbeat.status", "{}");
    }
};
