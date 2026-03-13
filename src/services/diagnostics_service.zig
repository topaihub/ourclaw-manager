const runtime_client = @import("../runtime_client/root.zig");
const view_models = @import("../view_models/root.zig");

pub const DiagnosticsService = struct {
    diagnostics: runtime_client.DiagnosticsClient,
    runtime: runtime_client.RuntimeClient,

    pub fn init(diagnostics: runtime_client.DiagnosticsClient, runtime: runtime_client.RuntimeClient) DiagnosticsService {
        return .{ .diagnostics = diagnostics, .runtime = runtime };
    }

    pub fn loadDiagnostics(self: DiagnosticsService) anyerror!view_models.DiagnosticsViewModel {
        var vm = view_models.DiagnosticsViewModel{};
        try vm.load(self.diagnostics, self.runtime);
        return vm;
    }
};
