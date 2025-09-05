const std = @import("std");
const zml = @import("zml");
const print = std.debug.print;

pub fn main() !void {
    print("Welcome to ZML (Zig Machine Learning)!\n", .{});
    const my_dtype = zml.DType.f32;
    print("Selected data type:{},size:{} bytes\n", .{ my_dtype, my_dtype.sizeOf() });

    print("3 + 7 ={}\n", .{zml.add(3, 7)});

    try zml.bufferedPrint();
}
