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
    const io = init.io;

    const args = try init.minimal.args.toSlice(arena);
    const opts = parse.parseArgs(args, arena) catch |err| switch (err) {
        error.UnknownFlag => {
            std.debug.print("wc: unknown flag\nusage: wc [-l] [-w] [-c] [file...]\n", .{});
            std.process.exit(2);
        },
        else => return err,
    };

    var out_buf: [1024]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &out_buf);
    const out = &stdout_writer.interface;

    var failed = false;

    if (opts.files.len == 0) {
        const counts = try count.countStdin(io);
        try printRow(out, opts, counts, null);
    } else {
        var total: count.Counts = .{};
        for (opts.files) |path| {
            const counts = count.countFiles(io, path) catch |err| {
                std.debug.print("wc: {s}: {s}", .{ path, @errorName(err) });
                failed = true;
                continue;
            };
            total.add(counts);
            try printRow(out, opts, counts, path);
        }
        if (opts.files.len > 1) try printRow(out, opts, total, "total");
    }

    try out.flush(); 
    if (failed) std.process.exit(1);
}

test "empty input" {
    var r: std.Io.Reader = .fixed("");
    var buf: [8]u8 = undefined;
    const c = try count.countReader(&r, &buf);
    try std.testing.expectEqual(c, count.Counts{});
}

test "no trailing newline" {
    var r: std.Io.Reader = .fixed("hello");
    var buf: [8]u8 = undefined;
    const c = try count.countReader(&r, &buf);
    try std.testing.expectEqual(@as(u64, 0), c.lines);
    try std.testing.expectEqual(@as(u64, 1), c.words);
    try std.testing.expectEqual(@as(u64, 5), c.bytes);
}

test "word split across chunks" {
    var r: std.Io.Reader = .fixed("a  bbbbbb\n");
    var buf: [3]u8 = undefined;
    const c = try count.countReader(&r, &buf);
    try std.testing.expectEqual(@as(u64, 2), c.words);
    try std.testing.expectEqual(@as(u64, 1), c.lines);
}
