const c = @import("cRaylib").c;

pub const Rectangle = struct {
    width: f32,
    height: f32,
    color: c.Color = c.Color{ .r = 100, .g = 100, .b = 100, .a = 255 },

    pub fn area(self: Rectangle) f32 {
        return self.width * self.height;
    }

    pub fn draw(self: Rectangle, x: u32, y: u32, color: c.Color) void {
        c.DrawRectangle(x, y, self.width, self.height, color);
    }
    pub fn init(width: f32, height: f32) Rectangle {
        return .{ .width = width, .height = height };
    }
};
