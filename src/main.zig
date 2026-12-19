const std = @import("std");
const parse = @import("parse.zig");
const count = @import("count.zig");

fn printRow(
    out: *std.Io.Writer,
    opts: parse.Options,
    counts: count.Counts,
    name: ?[]const u8
) !void {
    if (opts.isLines) try out.print("{d:>7}", .{counts.lines});
    if (opts.isWords) try out.print("{d:>7}", .{counts.words});
    if (opts.isBytes) try out.print("{d:>7}", .{counts.bytes});
    if (name) |n| try out.print("{s}", .{n});
    try out.print("\n", .{});
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);
    const opts = try parse.parseArgs(args, arena);
    _ = opts;
}
