const std = @import("std");
const runtime_client = @import("../runtime_client/root.zig");

pub const LogsViewModel = struct {
    logs_json: ?[]u8 = null,
    events_json: ?[]u8 = null,
    logs_snapshot: ?runtime_client.LogsRecentSnapshot = null,
    events_snapshot: ?runtime_client.EventPollSnapshot = null,
    has_error: bool = false,

    pub fn deinit(self: *LogsViewModel, allocator: std.mem.Allocator) void {
        if (self.logs_json) |value| allocator.free(value);
        if (self.events_json) |value| allocator.free(value);
        if (self.logs_snapshot) |*value| value.deinit(allocator);
        if (self.events_snapshot) |*value| value.deinit(allocator);
    }

    pub fn load(self: *LogsViewModel, diagnostics: runtime_client.DiagnosticsClient, events: runtime_client.EventsClient, logs_payload: []const u8, events_payload: []const u8) anyerror!void {
        var logs = try diagnostics.logsRecent(logs_payload);
        defer logs.deinit(diagnostics.runtime.allocator);
        var polled = try events.poll(events_payload);
        defer polled.deinit(events.runtime.allocator);

        self.has_error = !(logs.ok and polled.ok);
        if (self.logs_json) |value| diagnostics.runtime.allocator.free(value);
        if (self.events_json) |value| diagnostics.runtime.allocator.free(value);
        if (self.logs_snapshot) |*value| value.deinit(diagnostics.runtime.allocator);
        if (self.events_snapshot) |*value| value.deinit(events.runtime.allocator);
        self.logs_json = if (logs.success_json) |json| try diagnostics.runtime.allocator.dupe(u8, json) else null;
        self.events_json = if (polled.success_json) |json| try events.runtime.allocator.dupe(u8, json) else null;
        self.logs_snapshot = try diagnostics.logsRecentTyped(logs_payload);
        self.events_snapshot = try events.pollTyped(events_payload);
    }
};
