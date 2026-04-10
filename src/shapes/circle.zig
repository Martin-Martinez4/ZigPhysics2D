pub const Circle = struct {
    radius: f32 = 20,

    pub fn init(radius: f32) Circle {
        return .{ .radius = radius };
    }
};
