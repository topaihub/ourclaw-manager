const client_model = @import("client.zig");
const types = @import("types.zig");

pub const RuntimeClient = client_model.RuntimeClient;
pub const RuntimeCallResult = types.RuntimeCallResult;

pub const ConfigClient = struct {
    runtime: RuntimeClient,

    pub fn init(runtime: RuntimeClient) ConfigClient {
        return .{ .runtime = runtime };
    }

    pub fn get(self: ConfigClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("config.get", payload_json);
    }

    pub fn set(self: ConfigClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("config.set", payload_json);
    }

    pub fn migratePreview(self: ConfigClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("config.migrate_preview", payload_json);
    }

    pub fn migrateApply(self: ConfigClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("config.migrate_apply", payload_json);
    }

    pub fn compatImport(self: ConfigClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("config.compat_import", payload_json);
    }
};
