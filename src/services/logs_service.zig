const runtime_client = @import("../runtime_client/root.zig");
const view_models = @import("../view_models/root.zig");

pub const LogsService = struct {
    diagnostics: runtime_client.DiagnosticsClient,
    events: runtime_client.EventsClient,

    pub fn init(diagnostics: runtime_client.DiagnosticsClient, events: runtime_client.EventsClient) LogsService {
        return .{ .diagnostics = diagnostics, .events = events };
    }

    pub fn loadLogs(self: LogsService, logs_payload: []const u8, events_payload: []const u8) anyerror!view_models.LogsViewModel {
        var vm = view_models.LogsViewModel{};
        try vm.load(self.diagnostics, self.events, logs_payload, events_payload);
        return vm;
    }
};
