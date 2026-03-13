const runtime_client = @import("../runtime_client/root.zig");
const view_models = @import("../view_models/root.zig");

pub const StatusService = struct {
    client: runtime_client.StatusClient,

    pub fn init(client: runtime_client.StatusClient) StatusService {
        return .{ .client = client };
    }

    pub fn loadStatus(self: StatusService) anyerror!view_models.StatusViewModel {
        var vm = view_models.StatusViewModel{};
        try vm.load(self.client);
        return vm;
    }
};
