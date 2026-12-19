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

fn countReader(reader: *std.Io.Reader, buf: []u8) !Counts {
    var counts: Counts = .{};
    var in_word = false;

    while (true) {
        const n = try reader.readSliceShort(buf);
        if (n == 0) break;
        counts.bytes += n;

        for(buf[0..n]) |byte| {
            if (byte == '\n') counts.lines += 1;
            if (std.ascii.isWhitespace(byte)) {
                in_word = false;
            } else if (!in_word) {
                in_word = true;
                counts.words += 1;
            }
        }
    }

    return counts;
}

fn countFiles(io: std.Io, path: []const u8) !Counts {
    var file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    var read_buf: [4096]u8 = undefined;
    var file_reader = file.reader(io, &read_buf);
    var chunk: [8192]u8 = undefined;

    return countReader(&file_reader.interface, &chunk);
}

fn countStdin(io: std.Io) !Counts {
    var read_buf: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &read_buf);
    var chunk: [8192]u8 = undefined;

    return countReader(&stdin_reader.interface, &chunk);
}

fn printRow(
    out: *std.Io.Writer,
    opts: Options,
    counts: Counts,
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
    const opts = try parseArgs(args, arena);
    _ = opts;
}
