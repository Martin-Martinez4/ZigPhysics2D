const c = @import("cRaylib").c;

pub const Circle = struct {
    radius: f32 = 20,

    pub fn init(radius: f32) Circle {
        return .{ .radius = radius };
    }

    pub fn draw(self: Circle, x: f32, y: f32, color: c.Color) void {
        c.DrawCircle(@intFromFloat(x), @intFromFloat(y), self.radius, color);
    }
};
