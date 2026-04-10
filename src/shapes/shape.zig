const Circle = @import("circle.zig").Circle;
const Rectangle = @import("rectangle.zig").Rectangle;
// struct with union type inside
pub const Shape = struct {
    pos: @Vector(2, f32) = .{ 0.1, 0.1 },
    prev_pos: @Vector(2, f32) = .{ 0, 0.0 },
    mass: f32 = 10,

    kind: Kind,

    pub const Kind = union(enum) {
        circle: Circle,
        rectangle: Rectangle,
    };

    pub fn initCircle(pos: @Vector(2, f32), mass: f32, radius: f32) Shape {
        return .{
            .pos = pos,
            .prev_pos = pos,
            .mass = mass,
            .kind = .{ .circle = Circle.init(radius) },
        };
    }

    pub fn initRectangle(pos: @Vector(2, f32), mass: f32, width: f32, height: f32) Shape {
        return .{
            .pos = pos,
            .prev_pos = pos,
            .mass = mass,
            .kind = .{ .rectangle = Rectangle.init(width, height) },
        };
    }
};
