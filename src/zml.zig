const std = @import("std");
// Core Data Types
pub const DType = @import("dtype.zig").DType;

// Tensor functionality
pub const Tensor = @import("tensor/tensor.zig").Tensor;
pub const TensorError = @import("tensor/tensor.zig").TensorError;

comptime {
    _ = @import("dtype.zig");
    _ = @import("tensor/tensor.zig");
}
