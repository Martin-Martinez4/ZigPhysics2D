const Circle = @import("circle.zig").Circle;
const Rectangle = @import("rectangle.zig").Rectangle;
const c = @import("cRaylib").c;

// struct with union type inside
pub const Base = struct {
    pos: @Vector(2, f32) = .{ 0.1, 0.1 },
    prev_pos: @Vector(2, f32) = .{ 0, 0.0 },
    acc: @Vector(2, f32) = .{ 0, 0.0 },
    mass: f32 = 10,
    color: c.Color = c.RED,

    kind: Kind,

    pub const Kind = union(enum) {
        circle: Circle,
        rectangle: Rectangle,
    };

    pub fn initCircle(pos: @Vector(2, f32), mass: f32, color: c.Color, radius: f32) Base {
        return .{
            .pos = pos,
            .prev_pos = pos,
            .acc = .{ 0, 0 },
            .mass = mass,
            .color = color,
            .kind = .{ .circle = Circle.init(radius) },
        };
    }

    pub fn initRectangle(pos: @Vector(2, f32), mass: f32, color: c.Color, width: f32, height: f32) Base {
        return .{
            .pos = pos,
            .prev_pos = pos,
            .acc = .{ 0, 0 },
            .mass = mass,
            .color = color,
            .kind = .{ .rectangle = Rectangle.init(width, height) },
        };
    }

    pub fn draw(shape: Base) void {
        switch (shape.kind) {
            .circle => |circle| {
                c.DrawCircle(
                    @intFromFloat(shape.pos[0]),
                    @intFromFloat(shape.pos[1]),
                    circle.radius,
                    shape.color,
                );
            },
            .rectangle => |rect| {
                c.DrawRectangle(
                    @intFromFloat(shape.pos[0]),
                    @intFromFloat(shape.pos[1]),
                    @intFromFloat(rect.width),
                    @intFromFloat(rect.height),
                    shape.color,
                );
            },
        }
    }
};
