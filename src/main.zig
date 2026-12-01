const std = @import("std");
const print = std.debug.print;

pub fn main(init: std.process.Init) !void {
    const alloc = init.arena.allocator();
    const args = try init.minimal.args.toSlice(alloc);

    for (args, 0..) |arg, i| {
        print("{d}, {s}\n", .{ i, arg });
    }
}
