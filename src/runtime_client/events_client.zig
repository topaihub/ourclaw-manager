const client_model = @import("client.zig");
const types = @import("types.zig");

pub const RuntimeClient = client_model.RuntimeClient;
pub const RuntimeCallResult = types.RuntimeCallResult;

pub const EventsClient = struct {
    runtime: RuntimeClient,

    pub fn init(runtime: RuntimeClient) EventsClient {
        return .{ .runtime = runtime };
    }

    pub fn subscribe(self: EventsClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("events.subscribe", payload_json);
    }

    pub fn poll(self: EventsClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("events.poll", payload_json);
    }

    pub fn taskGet(self: EventsClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("task.get", payload_json);
    }

    pub fn taskByRequest(self: EventsClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("task.by_request", payload_json);
    }
};
