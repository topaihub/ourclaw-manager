const std = @import("std");
const client_model = @import("client.zig");
const types = @import("types.zig");

pub const RuntimeClient = client_model.RuntimeClient;
pub const RuntimeCallResult = types.RuntimeCallResult;
pub const EventPollSnapshot = types.EventPollSnapshot;
pub const TaskSummarySnapshot = types.TaskSummarySnapshot;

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

    pub fn pollTyped(self: EventsClient, payload_json: []const u8) anyerror!EventPollSnapshot {
        var result = try self.poll(payload_json);
        defer result.deinit(self.runtime.allocator);
        if (!result.ok or result.success_json == null) return error.RuntimeCallFailed;
        return types.parseEventPollSnapshot(self.runtime.allocator, result.success_json.?);
    }

    pub fn taskGet(self: EventsClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("task.get", payload_json);
    }

    pub fn taskGetTyped(self: EventsClient, payload_json: []const u8) anyerror!TaskSummarySnapshot {
        var result = try self.taskGet(payload_json);
        defer result.deinit(self.runtime.allocator);
        if (!result.ok or result.success_json == null) return error.RuntimeCallFailed;
        return types.parseTaskSummary(self.runtime.allocator, result.success_json.?);
    }

    pub fn taskByRequest(self: EventsClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("task.by_request", payload_json);
    }

    pub fn taskByRequestTyped(self: EventsClient, payload_json: []const u8) anyerror!TaskSummarySnapshot {
        var result = try self.taskByRequest(payload_json);
        defer result.deinit(self.runtime.allocator);
        if (!result.ok or result.success_json == null) return error.RuntimeCallFailed;
        return types.parseTaskSummary(self.runtime.allocator, result.success_json.?);
    }
};

test "events client exposes typed contract readers" {
    const Mock = struct {
        fn invoke(ptr: *anyopaque, allocator: std.mem.Allocator, request: types.RuntimeRequest) anyerror!RuntimeCallResult {
            _ = ptr;
            if (std.mem.eql(u8, request.method, "events.poll")) {
                return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"subscriptionId\":2,\"lastSeq\":10,\"hasMore\":false,\"events\":[{\"seq\":9,\"topic\":\"stream.output\",\"executionId\":\"exec_1\",\"sessionId\":\"sess_1\",\"subscriptionId\":2,\"payload\":{}}],\"eventCount\":1}") };
            }
            return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"taskId\":\"task_1\",\"command\":\"diagnostics.doctor\",\"requestId\":\"req_1\",\"state\":\"running\",\"errorCode\":null,\"result\":null}") };
        }
    };

    var state: u8 = 0;
    const client = EventsClient.init(RuntimeClient.init(std.testing.allocator, .{ .ptr = &state, .invoke = Mock.invoke }));

    var poll = try client.pollTyped("{}");
    defer poll.deinit(std.testing.allocator);
    try std.testing.expectEqual(@as(u64, 1), poll.event_count);

    var task = try client.taskGetTyped("{\"task_id\":\"task_1\"}");
    defer task.deinit(std.testing.allocator);
    try std.testing.expectEqualStrings("task_1", task.task_id);
}
