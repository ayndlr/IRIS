//! utils/log.zig
//! IRIS LOG
//! A logging system for IRIS. enables debugging for all IRIS SUBSYSTEM. also useful for Informative logging.
const std = @import("std");

pub const LogType = enum {
    /// These is a logging type for Normal Log i.e No addition meaning or Action Required.
    Normative,
    /// These emphasises the Log is important and might need addition Action based on context/content of the Log
    Infomative,
    /// These emphasises the Log is a warning type. Usually IRIS reporting of unsuported or incompatible seeting/mode
    Warning,
    /// These is an Error Log type should be interpreted as an error
    Error,
    /// These is a Log type and should be interpreted as IRIS misbehaving or working not as intented. i.e IRIS rendering faces the opposite way. wrong winding or overiding given rule/mode.
    Critical,
};

pub const LOG = struct {
    io: std.Io,
    file: std.Io.File,
    allocator: std.mem.Allocator,
    verbosity: u8, // 0 = Critical/Error, 1 = Warnings, 2 = Info, 3 = Normative

    /// Initialize the LOG and create a log file
    pub fn init(io: std.Io, alloc: std.mem.Allocator, name: []const u8, verbosity: u8) !LOG {
        var buf: [256]u8 = undefined;
        const path = try std.fmt.bufPrint(&buf, "{s}-log.txt", .{name});

        // Create the file using std.Io.Dir
        const dir = std.Io.Dir.cwd();
        const file = try dir.createFile(io, path, .{ .truncate = true });

        return .{
            .io = io,
            .file = file,
            .allocator = alloc,
            .verbosity = verbosity,
        };
    }

    pub fn deinit(self: *LOG) void {
        self.file.close(self.io);
    }

    /// Write a log message to the file (and optionally to stderr for Critical/Error)
    pub fn writeLog(self: *LOG, log_type: LogType, comptime fmt: []const u8, args: anytype) void {
        const level: u8 = switch (log_type) {
            .Critical, .Error => 0,
            .Warning => 1,
            .Infomative => 2,
            .Normative => 3,
        };

        if (level > self.verbosity) return;

        const type_str = switch (log_type) {
            .Normative => "NORM",
            .Infomative => "INFO",
            .Warning => "WARN",
            .Error => "ERR ",
            .Critical => "CRIT",
        };

        const message = std.fmt.allocPrint(
            self.allocator,
            "[{s}] " ++ fmt ++ "\n",
            .{type_str} ++ args,
        ) catch |e| {
            std.debug.print("LOG FORMAT FAILURE: {any}\n", .{e});
            return;
        };
        defer self.allocator.free(message);

        self.file.writeStreamingAll(self.io, message) catch |e| {
            std.debug.print("LOG WRITE FAILURE: {any}\n", .{e});
            return;
        };

        // Mirror to stderr for critical errors
        if (log_type == .Critical or log_type == .Error) {
            std.debug.print("[IRIS {s}] " ++ fmt ++ "\n", .{type_str} ++ args);
        }
    }

    // Convenience methods
    pub fn norm(self: *LOG, comptime fmt: []const u8, args: anytype) void {
        self.writeLog(.Normative, fmt, args);
    }
    pub fn info(self: *LOG, comptime fmt: []const u8, args: anytype) void {
        self.writeLog(.Infomative, fmt, args);
    }
    pub fn warn(self: *LOG, comptime fmt: []const u8, args: anytype) void {
        self.writeLog(.Warning, fmt, args);
    }
    pub fn err(self: *LOG, comptime fmt: []const u8, args: anytype) void {
        self.writeLog(.Error, fmt, args);
    }
    pub fn crit(self: *LOG, comptime fmt: []const u8, args: anytype) void {
        self.writeLog(.Critical, fmt, args);
    }
};
