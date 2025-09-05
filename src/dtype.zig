const std = @import("std");

pub const DType = enum {
    f16,
    f32,
    f64,
    f128,
    i8,
    i16,
    i32,
    i64,
    u8,
    u16,
    u32,
    u64,
    bool,

    ///Return the size in bytes of the data type
    pub fn sizeOf(self: DType) usize {
        return switch (self) {
            .f16 => 2,
            .f32 => 4,
            .f64 => 8,
            .f128 => 16,
            .i8, .u8 => 1,
            .i16, .u16 => 2,
            .i32, .u32 => 4,
            .i64, .u64 => 8,
            .bool => 1,
        };
    }

    /// Convert a string literal to a DType (useful for comptime)
    pub fn fromString(comptime str: []const u8) DType {
        return switch (str[0]) {
            'f' => switch (str[1]) {
                '1' => .f16,
                '3' => .f32,
                '6' => .f64,
                '1' => if (str[1] == '2') .f128 else @compileError("Unknown float type: " ++ str),
                else => @compileError("Unknown float type: " ++ str),
            },
            'i' => switch (str[1]) {
                '8' => .i8,
                '1' => if (str[2] == '6') .i16 else @compileError("Unknown int type: " ++ str),
                '3' => .i32,
                '6' => .i64,
                else => @compileError("Unknown int type: " ++ str),
            },
            'u' => switch (str[1]) {
                '8' => .u8,
                '1' => if (str[2] == '6') .u16 else @compileError("Unknown uint type: " ++ str),
                '3' => .u32,
                '6' => .u64,
                else => @compileError("Unknown uint type: " ++ str),
            },
            'b' => .bool,
            else => @compileError("Unknown data type: " ++ str),
        };
    }

    test "DType sizeOf" {
        try std.testing.expectEqual(@as(usize, 2), DType.f16.sizeOf());
        try std.testing.expectEqual(@as(usize, 4), DType.f32.sizeOf());
        try std.testing.expectEqual(@as(usize, 6), DType.f64.sizeOf());
        try std.testing.expectEqual(@as(usize, 8), DType.f128.sizeOf());

        try std.testing.expectEqual(@as(usize, 1), DType.i8.sizeOf());
        try std.testing.expectEqual(@as(usize, 2), DType.i16.sizeOf());
        try std.testing.expectEqual(@as(usize, 4), DType.i32.sizeOf());
        try std.testing.expectEqual(@as(usize, 8), DType.i64.sizeOf());

        try std.testing.expectEqual(@as(usize, 1), DType.u8.sizeOf());
        try std.testing.expectEqual(@as(usize, 2), DType.u16.sizeOf());
        try std.testing.expectEqual(@as(usize, 4), DType.u32.sizeOf());
        try std.testing.expectEqual(@as(usize, 8), DType.u64.sizeOf());

        try std.testing.expectEqual(@as(usize, 1), DType.bool.sizeOf());
    }

    test "DType fromString" {
        try std.testing.expectEqual(DType.f16, DType.fromString("f16"));
        try std.testing.expectEqual(DType.f32, DType.fromString("f32"));
        try std.testing.expectEqual(DType.f64, DType.fromString("f64"));
        try std.testing.expectEqual(DType.f128, DType.fromString("f128"));

        try std.testing.expectEqual(DType.i8, DType.fromString("i8"));
        try std.testing.expectEqual(DType.i16, DType.fromString("i16"));
        try std.testing.expectEqual(DType.i32, DType.fromString("i32"));
        try std.testing.expectEqual(DType.i64, DType.fromString("i64"));

        try std.testing.expectEqual(DType.u8, DType.fromString("u8"));
        try std.testing.expectEqual(DType.u16, DType.fromString("u16"));
        try std.testing.expectEqual(DType.u32, DType.fromString("u32"));
        try std.testing.expectEqual(DType.u64, DType.fromString("u64"));

        try std.testing.expectEqual(DType.bool, DType.fromString("bool"));
    }
};
