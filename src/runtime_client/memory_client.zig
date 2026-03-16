const std = @import("std");
const client_model = @import("client.zig");
const types = @import("types.zig");

pub const RuntimeClient = client_model.RuntimeClient;
pub const RuntimeCallResult = types.RuntimeCallResult;
pub const SessionSnapshot = types.SessionSnapshot;

pub const MemoryClient = struct {
    runtime: RuntimeClient,

    pub fn init(runtime: RuntimeClient) MemoryClient {
        return .{ .runtime = runtime };
    }

    pub fn sessionGet(self: MemoryClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("session.get", payload_json);
    }

    pub fn sessionGetTyped(self: MemoryClient, payload_json: []const u8) anyerror!SessionSnapshot {
        var result = try self.sessionGet(payload_json);
        defer result.deinit(self.runtime.allocator);
        if (!result.ok or result.success_json == null) return error.RuntimeCallFailed;
        return types.parseSessionSnapshot(self.runtime.allocator, result.success_json.?);
    }

    pub fn sessionCompact(self: MemoryClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("session.compact", payload_json);
    }

    pub fn summary(self: MemoryClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("memory.summary", payload_json);
    }

    pub fn retrieve(self: MemoryClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("memory.retrieve", payload_json);
    }

    pub fn snapshotExport(self: MemoryClient) anyerror!RuntimeCallResult {
        return self.runtime.call("memory.snapshot_export", "{}");
    }

    pub fn migratePreview(self: MemoryClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("memory.migrate_preview", payload_json);
    }

    pub fn migrateApply(self: MemoryClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("memory.migrate_apply", payload_json);
    }
};

test "memory client exposes typed session snapshot reader" {
    const Mock = struct {
        fn invoke(ptr: *anyopaque, allocator: std.mem.Allocator, request: types.RuntimeRequest) anyerror!RuntimeCallResult {
            _ = ptr;
            try std.testing.expectEqualStrings("session.get", request.method);
            return .{ .ok = true, .success_json = try allocator.dupe(u8, "{\"sessionId\":\"sess_01\",\"eventCount\":10,\"memoryEntryCount\":4,\"toolTraceCount\":2,\"lastEventKind\":\"session.turn.completed\",\"latestSummaryEvent\":null,\"latestAssistantResponse\":\"hello\",\"providerId\":\"openai\",\"model\":\"gpt-4o-mini\",\"lastToolId\":\"echo\",\"toolRounds\":1,\"providerRoundBudget\":4,\"providerRoundsRemaining\":3,\"providerAttemptBudget\":8,\"providerAttemptsRemaining\":7,\"toolCallBudget\":3,\"toolCallsRemaining\":2,\"providerRetryBudget\":1,\"totalDeadlineMs\":250,\"providerLatencyMs\":42,\"memoryEntriesUsed\":3,\"lastErrorCode\":null,\"summaryText\":\"summary\",\"summarySourceCount\":2}") };
        }
    };

    var state: u8 = 0;
    const client = MemoryClient.init(RuntimeClient.init(std.testing.allocator, .{ .ptr = &state, .invoke = Mock.invoke }));
    var snapshot = try client.sessionGetTyped("{\"session_id\":\"sess_01\"}");
    defer snapshot.deinit(std.testing.allocator);
    try std.testing.expectEqualStrings("sess_01", snapshot.session_id);
    try std.testing.expectEqual(@as(u64, 8), snapshot.budget.provider_attempt_budget);
}
