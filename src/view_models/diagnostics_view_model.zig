const std = @import("std");
const runtime_client = @import("../runtime_client/root.zig");

pub const DiagnosticsViewModel = struct {
    summary_json: ?[]u8 = null,
    metrics_json: ?[]u8 = null,
    observer_json: ?[]u8 = null,
    summary_snapshot: ?runtime_client.DiagnosticsSummarySnapshot = null,
    metrics_snapshot: ?runtime_client.MetricsSummarySnapshot = null,
    observer_snapshot: ?runtime_client.ObserverRecentSnapshot = null,
    has_error: bool = false,

    pub fn deinit(self: *DiagnosticsViewModel, allocator: std.mem.Allocator) void {
        if (self.summary_json) |value| allocator.free(value);
        if (self.metrics_json) |value| allocator.free(value);
        if (self.observer_json) |value| allocator.free(value);
        if (self.metrics_snapshot) |*value| value.deinit(allocator);
        if (self.observer_snapshot) |*value| value.deinit(allocator);
    }

    pub fn load(self: *DiagnosticsViewModel, diagnostics: runtime_client.DiagnosticsClient, observer_runtime: runtime_client.RuntimeClient) anyerror!void {
        _ = observer_runtime;
        var summary = try diagnostics.summary();
        defer summary.deinit(diagnostics.runtime.allocator);
        var metrics = try diagnostics.metrics();
        defer metrics.deinit(diagnostics.runtime.allocator);
        var observer = try diagnostics.observerRecent("{}");
        defer observer.deinit(diagnostics.runtime.allocator);

        self.has_error = !(summary.ok and metrics.ok and observer.ok);
        if (self.summary_json) |value| diagnostics.runtime.allocator.free(value);
        if (self.metrics_json) |value| diagnostics.runtime.allocator.free(value);
        if (self.observer_json) |value| diagnostics.runtime.allocator.free(value);
        if (self.metrics_snapshot) |*value| value.deinit(diagnostics.runtime.allocator);
        if (self.observer_snapshot) |*value| value.deinit(diagnostics.runtime.allocator);
        self.summary_json = if (summary.success_json) |json| try diagnostics.runtime.allocator.dupe(u8, json) else null;
        self.metrics_json = if (metrics.success_json) |json| try diagnostics.runtime.allocator.dupe(u8, json) else null;
        self.observer_json = if (observer.success_json) |json| try diagnostics.runtime.allocator.dupe(u8, json) else null;
        self.summary_snapshot = try diagnostics.summaryTyped();
        self.metrics_snapshot = try diagnostics.metricsTyped();
        self.observer_snapshot = try diagnostics.observerRecentTyped("{}");
    }
};
