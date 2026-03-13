const client_model = @import("client.zig");
const types = @import("types.zig");

pub const RuntimeClient = client_model.RuntimeClient;
pub const RuntimeCallResult = types.RuntimeCallResult;

pub const MemoryClient = struct {
    runtime: RuntimeClient,

    pub fn init(runtime: RuntimeClient) MemoryClient {
        return .{ .runtime = runtime };
    }

    pub fn sessionGet(self: MemoryClient, payload_json: []const u8) anyerror!RuntimeCallResult {
        return self.runtime.call("session.get", payload_json);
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
