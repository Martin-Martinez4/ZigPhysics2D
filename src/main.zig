const std = @import("std");
const Base = @import("shapes").Base;
const Circle = @import("shapes").Circle;
const zig_raylib = @import("zig_raylib");
const c = @cImport({
    @cInclude("raylib.h");
});

const windowWidth: u32 = 1280;
const windowHeight: u32 = 720;

var points: [3]Base = .{
    Base.initCircle(.{ 600, 100 }, 10.0, 5),
    Base.initCircle(.{ 600, 100 }, 10.0, 5),
    Base.initCircle(.{ 600, 100 }, 10.0, 5),
};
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
        const frame_dt = c.GetFrameTime();
        accumulator += frame_dt;

        while (accumulator >= fixed_dt) {
            for (&points) |*p| {
                update(p, fixed_dt);
            }
            accumulator -= fixed_dt;
        }

        c.BeginDrawing();
        defer c.EndDrawing();

        for (points) |p| {
            c.DrawCircle(
                @intFromFloat(p.pos[0]),
                @intFromFloat(p.pos[1]),
                p.kind.circle.radius,
                c.RED,
            );
        }

        c.ClearBackground(c.SKYBLUE);
    }
}
