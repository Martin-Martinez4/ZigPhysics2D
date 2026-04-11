const Circle = @import("circle.zig").Circle;
const Rectangle = @import("rectangle.zig").Rectangle;
const c = @import("cRaylib").c;

// struct with union type inside
pub const Shape = struct {
    pos: @Vector(2, f32) = .{ 0.1, 0.1 },
    prev_pos: @Vector(2, f32) = .{ 0, 0.0 },
    mass: f32 = 10,
    color: c.struct_Color = c.RED,

    kind: Kind,

    pub const Kind = union(enum) {
        circle: Circle,
        rectangle: Rectangle,
    };

    pub fn initCircle(pos: @Vector(2, f32), mass: f32, color: c.struct_Color, radius: f32) Shape {
        return .{
            .pos = pos,
            .prev_pos = pos,
            .mass = mass,
            .color = color,
            .kind = .{ .circle = Circle.init(radius) },
        };
    }

    pub fn initRectangle(pos: @Vector(2, f32), mass: f32, color: c.struct_Color, width: f32, height: f32) Shape {
        return .{
            .pos = pos,
            .prev_pos = pos,
            .mass = mass,
            .color = color,
            .kind = .{ .rectangle = Rectangle.init(width, height) },
        };
    }

    pub fn draw(shape: Shape) void {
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
