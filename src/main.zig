const std = @import("std");
const Base = @import("shapes").Base;
const Circle = @import("shapes").Circle;
const collision = @import("collision");
const zig_raylib = @import("zig_raylib");

const c = @import("cRaylib").c;

const windowWidth: u32 = 1280;
const windowHeight: u32 = 720;

const collideColor: c.Color = .{ .r = 100, .g = 255, .b = 255, .a = 255 };
const myColor: c.Color = .{ .r = 100, .g = 100, .b = 255, .a = 255 };
const wallColor: c.Color = .{ .r = 200, .g = 200, .b = 225, .a = 255 };
var shapes: [8]Base = .{
    Base.initCircle(.{ 600, 100 }, 10.0, myColor, 15),
    Base.initCircle(.{ 800, 150 }, 20.0, myColor, 25),
    Base.initCircle(.{ 400, 100 }, 15.0, myColor, 35),
    Base.initCircle(.{ 400, 100 }, std.math.inf(f32), myColor, 55),

    Base.initRectangle(.{ 0, 0 }, std.math.inf(f32), wallColor, 1280, 20),

    Base.initRectangle(.{ 1260, 0 }, std.math.inf(f32), wallColor, 20, 720),

    Base.initRectangle(.{ 0, 700 }, std.math.inf(f32), wallColor, 1280, 20),

    Base.initRectangle(.{ 0, 0 }, std.math.inf(f32), wallColor, 20, 720),
};

// var mousePointer: Base = Base.initRectangle(.{ 600, 100 }, 10.0, myColor, 30, 30);
var mousePointer: Base = Base.initCircle(.{ 600, 100 }, 10.0, myColor, 10);

const DistanceContraint = struct {};

pub fn update(s: *Base, dt: f32) void {
    const velocity = s.pos - s.prev_pos;

    s.prev_pos = s.pos;

    const acceleration = @Vector(2, f32){
        gravity[0],
        gravity[1],
    };

    const dt2 = dt * dt;

    const accel_dt2 = acceleration * @as(@Vector(2, f32), @splat(dt2));

    s.pos = s.pos + velocity + accel_dt2;
}

const gravity = @Vector(2, f32){ 0.0, 800 };
const gravity_scale = 1;

pub fn main() !void {
    const fixed_dt: f32 = 1.0 / 60.0;
    var accumulator: f32 = 0;
    c.InitWindow(windowWidth, windowHeight, "Raylib Window");
    while (!c.WindowShouldClose()) {
        const mouse = c.GetMousePosition();

        const frame_dt = c.GetFrameTime();
        accumulator += frame_dt;

        mousePointer.pos = .{ mouse.x, mouse.y };
        mousePointer.prev_pos = mousePointer.pos;

        while (accumulator >= fixed_dt) {
            for (&shapes) |*s| {
                if (std.math.isFinite(s.mass) and !std.math.isNan(s.mass)) {
                    update(s, fixed_dt);
                }
            }
            accumulator -= fixed_dt;
        }

        for (&shapes) |*s| {
            if (collision.isColliding(mousePointer, s.*) != null) {
                s.color = collideColor;
            } else {
                s.color = myColor;
            }
        }

        c.BeginDrawing();
        defer c.EndDrawing();

        for (shapes) |s| {
            s.draw();
        }

        mousePointer.draw();

        c.ClearBackground(c.SKYBLUE);
    }
}
