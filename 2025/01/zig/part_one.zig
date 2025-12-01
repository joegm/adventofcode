fn solve(gpa: std.mem.Allocator, output: *std.Io.Writer, input: []const u8) !void {
    _ = gpa;
    var password: u16 = 0;
    var dial: u16 = 50;

    var line_iter = std.mem.tokenizeScalar(u8, input, '\n');

    while (line_iter.next()) |line| {
        const direction = line[0];
        const distance = std.fmt.parseInt(u16, line[1..], 10) catch unreachable;

        assert(dial < 100);
        assert(distance > 0);
        assert(distance < 1000);

        switch (direction) {
            'R' => {
                dial = (dial + distance) % 100;
            },
            'L' => {
                var distance_remaining = distance;
                while (distance_remaining > dial) {
                    distance_remaining -= dial + 1;
                    dial = 99;
                }
                dial -= distance_remaining;
            },
            else => unreachable,
        }

        if (dial == 0) {
            password += 1;
        }
    }

    try output.print("password: {d}\n", .{password});
}

pub fn main() !void {
    var debug_allocator = std.heap.DebugAllocator(.{}).init;
    const gpa, const is_debug = switch (builtin.mode) {
        .Debug, .ReleaseSafe => .{ debug_allocator.allocator(), true },
        .ReleaseFast, .ReleaseSmall => .{ std.heap.smp_allocator, false },
    };
    defer if (is_debug) {
        _ = debug_allocator.deinit();
    };

    const input = std.fs.cwd().readFileAlloc(gpa, "input.txt", 1024 * 1024) catch |err| {
        if (err == error.FileNotFound) log.err(
            "can't find 'input.txt' - make sure you're in the right directory",
            .{},
        );

        return err;
    };
    defer gpa.free(input);

    var output_buffer: [1024]u8 = undefined;
    var stdout_writer = std.fs.File.stdout().writer(&output_buffer);

    try solve(gpa, &stdout_writer.interface, input);

    try stdout_writer.interface.flush();
}

const std = @import("std");
const builtin = @import("builtin");
const log = std.log;
const assert = std.debug.assert;
