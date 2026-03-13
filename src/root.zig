//! ourclaw-manager — manager host scaffold.

const std = @import("std");
pub const framework = @import("framework");

pub const APP_NAME = "ourclaw-manager";
pub const APP_VERSION = "0.1.0";

pub const host = @import("host/root.zig");
pub const bridge = @import("bridge/root.zig");
pub const runtime_client = @import("runtime_client/root.zig");
pub const services = @import("services/root.zig");
pub const view_models = @import("view_models/root.zig");

test {
    std.testing.refAllDecls(@This());
}

test "manager metadata is non-empty" {
    try std.testing.expect(APP_NAME.len > 0);
    try std.testing.expect(APP_VERSION.len > 0);
}

test "manager scaffold exports are available" {
    try std.testing.expectEqualStrings("host", host.MODULE_NAME);
    try std.testing.expectEqualStrings("bridge", bridge.MODULE_NAME);
    try std.testing.expectEqualStrings("runtime_client", runtime_client.MODULE_NAME);
    try std.testing.expectEqualStrings("services", services.MODULE_NAME);
    try std.testing.expectEqualStrings("view_models", view_models.MODULE_NAME);
    try std.testing.expectEqualStrings("framework", framework.PACKAGE_NAME);
}
