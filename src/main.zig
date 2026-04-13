const std = @import("std");
const Base = @import("shapes").Base;
const Circle = @import("shapes").Circle;
const collision = @import("collision");
const zig_raylib = @import("zig_raylib");
const World = @import("world").World;

const c = @import("cRaylib").c;

const windowWidth: u32 = 1280;
const windowHeight: u32 = 720;

const collideColor: c.Color = .{ .r = 100, .g = 255, .b = 255, .a = 255 };
const myColor: c.Color = .{ .r = 100, .g = 100, .b = 255, .a = 255 };
const wallColor: c.Color = .{ .r = 200, .g = 200, .b = 225, .a = 255 };

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();

    const allocator = gpa.allocator();

    var world = World.init(allocator) catch |err| {
        std.debug.print("World init failed: {}\n", .{err});
        return;
    };

    defer world.deinit(allocator);

    world.setup(allocator) catch |err| {
        std.debug.print("World setup failed: {}\n", .{err});
        return;
    };

    const fixed_dt: f32 = 1.0 / 60.0;
    var accumulator: f32 = 0;

    var play: bool = false;

    c.InitWindow(windowWidth, windowHeight, "Raylib Window");
    while (!c.WindowShouldClose()) {
        if (c.IsKeyPressed(c.KEY_P)) {
            play = true;
        }

        if (play) {
            const mouse = c.GetMousePosition();
            const mouseVec: @Vector(2, f32) = .{ mouse.x, mouse.y };
            const frame_dt = c.GetFrameTime();

            accumulator += frame_dt;

            while (accumulator >= fixed_dt) {
                world.update(fixed_dt);
                world.updateMouse(mouseVec);
                accumulator -= fixed_dt;
            }
        }

        c.BeginDrawing();
        defer c.EndDrawing();

        world.draw();
        world.drawMouse();

        c.ClearBackground(c.SKYBLUE);
    }
}
