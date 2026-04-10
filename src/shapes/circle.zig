const shape = @import("shape.zig");

pub const Circle = struct {
    shape: shape.Shape,
    radius: f32 = 20,
};
