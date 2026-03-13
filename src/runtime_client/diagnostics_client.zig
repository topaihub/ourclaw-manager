const client_model = @import("client.zig");
const types = @import("types.zig");

pub const RuntimeClient = client_model.RuntimeClient;
pub const RuntimeCallResult = types.RuntimeCallResult;

pub const DiagnosticsClient = struct {
    runtime: RuntimeClient,

    pub fn init(runtime: RuntimeClient) DiagnosticsClient {
        return .{ .runtime = runtime };
    }

    pub fn summary(self: DiagnosticsClient) anyerror!RuntimeCallResult {
        return self.runtime.call("diagnostics.summary", "{}");
    }

    pub fn doctor(self: DiagnosticsClient) anyerror!RuntimeCallResult {
        return self.runtime.call("diagnostics.doctor", "{}");
    }

    pub fn metrics(self: DiagnosticsClient) anyerror!RuntimeCallResult {
        return self.runtime.call("metrics.summary", "{}");
    }

    pub fn logsRecent(self: DiagnosticsClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("logs.recent", payload_json);
    }
};
