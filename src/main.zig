const std = @import("std");
const zml = @import("zml");
const print = std.debug.print;

pub fn main() !void {
    print("Welcome to ZML (Zig Machine Learning)!\n", .{});
    const my_dtype = zml.DType.f32;
    print("Selected data type:{},size:{} bytes\n", .{ my_dtype, my_dtype.sizeOf() });


    const allocator = std.heap.page_allocator;

    std.debug.print("Creating a 2x3 tensor...\n", .{});

    var tensor = try zml.Tensor.init(allocator, &.{ 2, 3 }, zml.DType.f32);
    defer tensor.deinit();

    std.debug.print("Tensor shape: {any}\n", .{tensor.shape});
    std.debug.print("Tensor strides: {any}\n", .{tensor.strides});
    std.debug.print("Number of elements: {}\n", .{tensor.numElements()});
    std.debug.print("Total bytes: {}\n", .{tensor.nbytes()});
    std.debug.print("Is contiguous: {}\n", .{tensor.isContiguous()});
}
