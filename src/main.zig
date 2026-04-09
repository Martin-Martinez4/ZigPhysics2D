const std = @import("std");
const zig_raylib = @import("zig_raylib");
const c = @cImport({
    @cInclude("raylib.h");
});

const windowWidth: u32 = 1280;
const windowHeight: u32 = 720;

const Point = struct {
    pos: @Vector(2, f32) = .{ windowWidth / 2, 0.1 },
    prev_pos: @Vector(2, f32) = .{ windowWidth / 2, 0.0 },
    radius: f32 = 20,
    mass: f32 = 10,
};

var points: [3]Point = .{
    .{
        .pos = .{ 400, 100 },
        .prev_pos = .{ 400, 100 },
    },
    .{
        .pos = .{ 600, 100 },
        .prev_pos = .{ 600, 100 },
        .mass = 4,
    },
    .{
        .pos = .{ 800, 100 },
        .prev_pos = .{ 800, 100 },
        .mass = 2.5,
    },
};

const DistanceContraint = struct {};

pub fn update(p: *Point, dt: f32) void {
    const velocity = .{ p.pos[0] - p.prev_pos[0], p.pos[1] - p.prev_pos[1] };
    p.prev_pos = p.pos;
    p.pos[0] += velocity[0] * (dt * dt * p.mass);
    p.pos[1] += velocity[1] + gravity[1] * (dt * dt * gravity_scale * p.mass);
}

const gravity = @Vector(2, f32){ 0.0, 9.1 };
const gravity_scale = 0.75;

pub fn main() !void {
    c.InitWindow(windowWidth, windowHeight, "Raylib Window");
    var dt: f32 = 0.0;
    while (!c.WindowShouldClose()) {
        dt = c.GetFrameTime();
        c.BeginDrawing();
        defer c.EndDrawing();

        for (&points) |*p| {
            update(p, dt);
        }

        for (points) |p| {
            c.DrawCircle(
                @intFromFloat(p.pos[0]),
                @intFromFloat(p.pos[1]),
                p.radius,
                c.RED,
            );
        }

        c.ClearBackground(c.SKYBLUE);
    }
}
