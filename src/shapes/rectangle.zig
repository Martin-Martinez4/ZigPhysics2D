pub const Rectangle = struct {
    width: f32,
    height: f32,
    pub fn area(self: Rectangle) f32 {
        return self.width * self.height;
    }
};

pub fn init(width: f32, height: f32) Rectangle {
    return .{ .width = width, .height = height };
}
