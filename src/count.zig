const std = @import("std");

pub const Counts = struct {
    lines: u64 = 0,
    words: u64 = 0,
    bytes: u64 = 0,

    pub fn add(self: *Counts, other: Counts) void {
        self.lines += other.lines;
        self.words += other.words;
        self.bytes += other.bytes;
    }
};

pub fn countReader(reader: *std.Io.Reader, buf: []u8) !Counts {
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

pub fn countFiles(io: std.Io, path: []const u8) !Counts {
    var file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    var read_buf: [4096]u8 = undefined;
    var file_reader = file.reader(io, &read_buf);
    var chunk: [8192]u8 = undefined;

    return countReader(&file_reader.interface, &chunk);
}

pub fn countStdin(io: std.Io) !Counts {
    var read_buf: [4096]u8 = undefined;
    var stdin_reader = std.Io.File.stdin().reader(io, &read_buf);
    var chunk: [8192]u8 = undefined;

    return countReader(&stdin_reader.interface, &chunk);
}
