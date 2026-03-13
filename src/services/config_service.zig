const runtime_client = @import("../runtime_client/root.zig");
const view_models = @import("../view_models/root.zig");

pub const ConfigService = struct {
    client: runtime_client.ConfigClient,

    pub fn init(client: runtime_client.ConfigClient) ConfigService {
        return .{ .client = client };
    }

    pub fn loadConfig(self: ConfigService, payload_json: []const u8) anyerror!view_models.ConfigViewModel {
        var vm = view_models.ConfigViewModel{};
        try vm.loadGet(self.client, payload_json);
        return vm;
    }
};
