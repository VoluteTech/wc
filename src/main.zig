const std = @import("std");
const print = std.debug.print;
const Io = std.Io;

const msg = "- pasta\n- cheese\n- water\n- milk";
const file_name = "shopping.txt";

const ArgsError = error{UnknownFlag};

const Options = struct {
    lines: bool = false,
    words: bool = false,
    bytes: bool = false,
    files: []const []const u8 = &.{},
};

fn parseArgs(args: []const [:0]const u8, allocator: std.mem.Allocator) !Options {
    var opts: Options = .{};
    var files: std.ArrayList([]const u8) = .empty;

    for (args[1..]) |arg| {
        if (std.mem.eql(u8, arg, "-l")) {
            opts.lines = true;
        } else if (std.mem.eql(u8, arg, "-w")) {
            opts.words = true;
        } else if (std.mem.eql(u8, arg, "-c")) {
            opts.bytes = true;
        } else if (arg.len > 1 and arg[0] == '-') {
            return ArgsError.UnknownFlag;
        } else {
            try files.append(allocator, arg);
        }
    }

    opts.files = try files.toOwnedSlice(allocator);
    return opts;
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);
    const opts = try parseArgs(args, arena);
    _ = opts;
}
