const std = @import("std");
const print = std.debug.print;
const Io = std.Io;

const msg = "- pasta\n- cheese\n- water";

pub fn main(init: std.process.Init) !void {
    // Init io and create gpa allocator
    const io = init.io;
    // const gpa = init.gpa;

    // Initialize an empty fixed size buffer
    var out_buf: [1024]u8 = undefined;
    // Create a writer to stdout
    var writer = Io.File.stdout().writerStreaming(io, &out_buf);
    const stdout = &writer.interface;
    defer stdout.flush() catch {};

    // Create the dir and write to a file
    const dir = Io.Dir.cwd();
    try dir.writeFile(io, .{ .sub_path = "shopping.txt", .data = msg });
}
