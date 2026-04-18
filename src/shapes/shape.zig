const Circle = @import("circle.zig").Circle;
const Rectangle = @import("rectangle.zig").Rectangle;
const createObjectID = @import("createID.zig").createObjectID;
const c = @import("cRaylib").c;

// struct with union type inside
pub const Base = struct {
    objectID: u32,
    pos: @Vector(2, f32) = .{ 0.1, 0.1 },
    prev_pos: @Vector(2, f32) = .{ 0, 0.0 },
    acc: @Vector(2, f32) = .{ 0, 0.0 },
    mass: f32 = 10,
    color: c.Color = c.RED,
    sleeping: bool = false,
    sleep_time: f32 = 0.0,

    kind: Kind,

    pub const Kind = union(enum) {
        circle: Circle,
        rectangle: Rectangle,
    };

    pub fn initCircle(id: u32, pos: @Vector(2, f32), mass: f32, color: c.Color, radius: f32) Base {
        return .{
            .objectID = id,
            .pos = pos,
            .prev_pos = pos,
            .acc = .{ 0, 0 },
            .mass = mass,
            .color = color,
            .kind = .{ .circle = Circle.init(radius) },
        };
    }

    pub fn initRectangle(id: u32, pos: @Vector(2, f32), mass: f32, color: c.Color, width: f32, height: f32) Base {
        return .{
            .objectID = id,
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
                circle.draw(shape.pos[0], shape.pos[1], shape.color);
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
