pub const Shape = struct {
    pos: @Vector(2, f32) = .{ 0.1, 0.1 },
    prev_pos: @Vector(2, f32) = .{ 0, 0.0 },
    mass: f32 = 10,
};
