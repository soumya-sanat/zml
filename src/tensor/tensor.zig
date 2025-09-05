const std = @import("std");
const Allocator = std.mem.Allocator;
const DType = @import("../dtype.zig").DType;

/// Error types for Tensor operations
pub const TensorError = error{
    OutOfMemory,
    InvalidShape,
    InvalidStride,
    DimensionMismatch,
    DTypeMismatch,
    IndexOutOfBounds,
    NotContiguous,
};

/// Represents where the tensor's memory is allocated
pub const Device = enum { cpu, cuda };

/// Internal representation of owned vs viewed memory
const Memory = union(enum) {
    owned: []u8,
    view: []const u8,

    fn bytes(self: *const Memory) []const u8 {
        return switch (self.*) {
            .owned => |slice| slice,
            .view => |slice| slice,
        };
    }
};

/// Core multi-dimensional array structure
pub const Tensor = struct {
    allocator: Allocator,
    memory: Memory,
    shape: []usize,
    strides: []usize,
    dtype: DType,
    device: Device,

    /// Calculate the total number of elements in the tensor
    pub fn numElements(self: *const Tensor) usize {
        if (self.shape.len == 0) return 0;
        var product: usize = 1;

        for (self.shape) |dim_size| {
            product *= dim_size;
        }
        return product;
    }

    /// Calculate the total size in bytes of the tensor's data
    pub fn nbytes(self: *const Tensor) usize {
        return self.numElements() * self.dtype.sizeOf();
    }

    /// Check if the tensor is contiguous in memory
    pub fn isContiguous(self: *const Tensor) bool {
        var expected_stride: usize = 1;
        var dim = self.shape.len - 1;
        while (dim >= 0) : (dim -= 1) {
            if (self.strides[dim] != expected_stride) {
                return false;
            }
            expected_stride += self.shape[dim];
        }
        return true;
    }

    /// Free all allocated memory (shape, strides, and owned data)
    pub fn deinit(self: *Tensor) void {
        self.allocator.free(self.shape);
        self.allocator.free(self.strides);
        if (self.memory == .owned) {
            self.allocator.free(self.memory.owned);
        }
    }

    /// Initialize a new tensor with owned memory
    pub fn init(allocator: Allocator, shape: []const usize, dtype: DType) TensorError!Tensor {
        if (shape.len == 0) return error.InvalidShape;
        const strides = try calculateStrides(allocator, shape);

        errdefer allocator.free(strides);
        const shape_copy = try allocator.alloc(usize, shape.len);
        errdefer allocator.free(shape_copy);
        @memcpy(shape_copy, shape);

        const n_elems = calculateNumElements(shape);
        const byte_size = n_elems * dtype.sizeOf();

        const data = try allocator.alloc(u8, byte_size);
        errdefer allocator.free(data);

        @memset(data, 0);

        return Tensor{
            .allocator = allocator,
            .memory = .{ .owned = data },
            .shape = shape_copy,
            .strides = strides,
            .dtype = dtype,
            .device = .cpu,
        };
    }

    /// Create a tensor that is a view of existing memory
    pub fn initView(
        allocator: Allocator,
        data: []const u8,
        shape: []const usize,
        strides: []const usize,
        dtype: DType,
    ) TensorError!Tensor {
        const shape_copy = try allocator.alloc(usize, shape.len);
        errdefer allocator.free(shape_copy);
        @memcpy(shape_copy, shape);

        const strides_copy = try allocator.alloc(usize, strides.len);
        errdefer allocator.free(strides_copy);
        @memcpy(strides_copy, strides);

        return Tensor{
            .allocator = allocator,
            .memory = .{ .view = data },
            .shape = shape_copy,
            .strides = strides_copy,
            .dtype = dtype,
            .device = .cpu,
        };
    }
    /// Calculate strides for a given shape assuming row-major (C-style) order
    fn calculateStrides(allocator: Allocator, shape: []const usize) TensorError![]usize {
        const strides = try allocator.alloc(usize, shape.len);
        if (shape.len == 0) return strides;

        // Row-major: last dimension has stride 1
        strides[shape.len - 1] = 1;
        var i: isize = @as(isize, @intCast(shape.len)) - 2;
        while (i >= 0) : (i -= 1) {
            const idx = @as(usize, @intCast(i));
            strides[idx] = strides[idx + 1] * shape[idx + 1];
        }

        return strides;
    }

    /// Calculate total number of elements from shape
    fn calculateNumElements(shape: []const usize) usize {
        if (shape.len == 0) return 0;
        var product: usize = 1;
        for (shape) |dim_size| {
            product *= dim_size;
        }
        return product;
    }

    // Add more tests
    test "Tensor initialization" {
        const allocator = std.testing.allocator;

        // Test 2x3 tensor
        var tensor = try Tensor.init(allocator, &.{ 2, 3 }, DType.f32);
        defer tensor.deinit();

        try std.testing.expectEqualSlices(usize, &.{ 2, 3 }, tensor.shape);
        try std.testing.expectEqualSlices(usize, &.{ 3, 1 }, tensor.strides); // Row-major strides
        try std.testing.expect(tensor.isContiguous());

        // Test 3D tensor
        var tensor3d = try Tensor.init(allocator, &.{ 2, 3, 4 }, DType.i32);
        defer tensor3d.deinit();

        try std.testing.expectEqual(@as(usize, 24), tensor3d.numElements());
        try std.testing.expectEqualSlices(usize, &.{ 12, 4, 1 }, tensor3d.strides);
    }

    test "Tensor view" {
        const allocator = std.testing.allocator;

        // Create some data
        // var data = try allocator.alloc(f32, 6);
        const data = try allocator.alloc(f32, 6);
        // We are note changing anything so here we used const instead of var

        defer allocator.free(data);
        @memset(data, 0);

        // Create view
        var tensor = try Tensor.initView(allocator, std.mem.sliceAsBytes(data), &.{ 2, 3 }, &.{ 3, 1 }, DType.f32);
        defer tensor.deinit();

        try std.testing.expectEqual(@as(usize, 6), tensor.numElements());
        try std.testing.expect(tensor.memory == .view);
    }

    // Test function for basic functionality
    test "Tensor basics" {
        const allocator = std.testing.allocator;
        var tensor = try Tensor.init(allocator, &.{ 2, 3 }, DType.f32);

        defer tensor.deinit();

        try std.testing.expectEqual(@as(usize, 6), tensor.numElements());
        try std.testing.expectEqual(@as(usize, 24), tensor.nbytes());
        try std.testing.expect(tensor.inContiguous());
    }
};
