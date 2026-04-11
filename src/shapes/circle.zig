const c = @import("cRaylib").c;

pub const Circle = struct {
    radius: f32 = 20,

    pub fn init(radius: f32) Circle {
        return .{ .radius = radius };
    }

    pub fn draw(self: Circle, x: u32, y: u32, color: c.Color) void {
        c.DrawCircle(x, y, self.radius, color);
    }
};
