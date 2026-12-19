const std = @import("std");
const print = std.debug.print;
const Io = std.Io;

const ArgsError = error{UnknownFlag};

const Options = struct {
    isLines: bool = false,
    isWords: bool = false,
    isBytes: bool = false,
    files: []const []const u8 = &.{},
};

const Counts = struct {
    lines: u8 = 0,
    words: u8 = 0,
    bytes: u8 = 0,

    fn add(self: *Counts, other: Counts) void {
        self.lines += other.lines;
        self.words += other.words;
        self.bytes += other.bytes;
    }
};

fn parseArgs(args: []const [:0]const u8, allocator: std.mem.Allocator) !Options {
    // Initialize empty struct
    var opts: Options = .{};
    // We use an array list to store the args slice
    var files: std.ArrayList([]const u8) = .empty;

    for (args[1..]) |arg| {
        if (std.mem.eql(u8, arg, "-l")) {
            opts.isLines = true;
        } else if (std.mem.eql(u8, arg, "-w")) {
            opts.isWords = true;
        } else if (std.mem.eql(u8, arg, "-c")) {
            opts.isBytes = true;
        } else if (arg.len > 1 and arg[0] == '-') {
            return ArgsError.UnknownFlag;
        } else {
            try files.append(allocator, arg);
        }
    }

    // Give all three if not flags is specified
    if (!opts.isLines and !opts.isWords and !opts.isBytes) {
        opts.isLines = true;
        opts.isWords = true;
        opts.isBytes = true;
    }

    // Transform our ArrayList into a classic buf ([]const []const u8)
    // with determined size so we don't need to deinit the allocator
    opts.files = try files.toOwnedSlice(allocator);
    return opts;
}

pub fn main(init: std.process.Init) !void {
    const arena = init.arena.allocator();
    const args = try init.minimal.args.toSlice(arena);
    const opts = try parseArgs(args, arena);
    _ = opts;
}
