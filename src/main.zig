const std = @import("std");
const print = std.debug.print;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var buffer: [4096]u8 = undefined;

    const file = std.Io.File.stdout();
    var file_writer = std.Io.File.writer(file, io, &buffer);
    const output = &file_writer.interface;
    
    try output.print("hello\n", .{});
    try output.flush();
}
