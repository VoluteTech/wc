const std = @import("std");
const print = std.debug.print;
const Io = std.Io;

const msg = "- pasta\n- cheese\n- water\n- milk";
const file_name = "shopping.txt";

pub fn main(init: std.process.Init) !void {
    // Init io and create gpa allocator
    const io = init.io;
    const gpa = init.gpa;

    // Initialize an empty fixed size buffer
    var out_buf: [1024]u8 = undefined;
    // Create a writer to stdout
    var writer = Io.File.stdout().writerStreaming(io, &out_buf);
    const stdout = &writer.interface;
    defer stdout.flush() catch {};

    // Create the dir and write to a file
    const dir = Io.Dir.cwd();
    try dir.writeFile(io, .{ .sub_path = file_name, .data = msg });

    // Read file content and free allocator
    try stdout.print("1. readFileAlloc\n", .{});
    const content = try dir.readFileAlloc(io, file_name, gpa, .limited(1024));
    defer gpa.free(content);
    try stdout.print("  read {d} bytes\n", .{content.len});
}
