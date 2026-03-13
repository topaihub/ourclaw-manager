const std = @import("std");
const manager = @import("ourclaw_manager");

pub fn main() !void {
    _ = manager;
    try std.fs.File.stdout().writeAll("ourclaw-manager bootstrap ready\n");
}
