const std = @import("std");

pub const ProcessInfo = struct {
    pid: u32 = 0,
    /// The global index of the device, once the collector has the row.
    device_idx: u16 = 0,
    dev_util_percent: ?u16 = null,
    dev_mem_kib: ?u64 = null,
    uid: u32 = 0,
    username: []const u8 = "",
    comm: []const u8 = "",
    /// Tenths of a percent of every CPU.
    cpu_percent: u16 = 0,
    rss_kib: u64 = 0,
    remote: bool = false,
};

pub const ProcessList = struct {
    rows: std.ArrayList(ProcessInfo) = .empty,
    strings: std.heap.ArenaAllocator,
    gpa: std.mem.Allocator,

    pub const Error = error{ OutOfMemory, Unavailable };

    pub fn init(gpa: std.mem.Allocator) ProcessList {
        return .{ .strings = .init(gpa), .gpa = gpa };
    }

    pub fn deinit(list: *ProcessList) void {
        list.rows.deinit(list.gpa);
        list.strings.deinit();
    }

    pub fn clear(list: *ProcessList) void {
        list.rows.clearRetainingCapacity();
        _ = list.strings.reset(.retain_capacity);
    }

    pub fn append(list: *ProcessList, row: ProcessInfo) error{OutOfMemory}!void {
        try list.rows.append(list.gpa, row);
    }

    pub fn dupe(list: *ProcessList, string: []const u8) error{OutOfMemory}![]const u8 {
        return list.strings.allocator().dupe(u8, string);
    }
};
