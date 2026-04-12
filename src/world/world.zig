const Base = @import("shapes").Base;
const std = @import("std");
const math = std.math;

const Constraint = @import("constraints").Constraint;
const c = @import("cRaylib").c;

const collideColor: c.Color = .{ .r = 100, .g = 255, .b = 255, .a = 255 };
const myColor: c.Color = .{ .r = 100, .g = 100, .b = 255, .a = 255 };
const wallColor: c.Color = .{ .r = 200, .g = 200, .b = 225, .a = 255 };

pub fn applyGravity(s: *Base, dt: f32) void {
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

pub const World = struct {
    bodies: std.ArrayList(Base),
    constraints: std.ArrayList(Constraint),

    pub fn init(allocator: std.mem.Allocator) !World {
        return .{
            .bodies = try std.ArrayList(Base).initCapacity(allocator, 0),
            .constraints = try std.ArrayList(Constraint).initCapacity(allocator, 0),
        };
    }

    pub fn deinit(self: *World, allocator: std.mem.Allocator) void {
        self.bodies.deinit(allocator);
        self.constraints.deinit(allocator);
    }

    pub fn setup(self: *World, allocator: std.mem.Allocator) !void {
        try self.bodies.append(allocator, Base.initCircle(
            .{ 200, 200 },
            10.0,
            myColor,
            15,
        ));
        try self.bodies.append(allocator, Base.initCircle(
            .{ 220, 220 },
            20.0,
            myColor,
            25,
        ));
        try self.bodies.append(allocator, Base.initRectangle(
            .{ 400, 100 },
            15.0,
            myColor,
            35,
            35,
        ));
        try self.bodies.append(allocator, Base.initRectangle(
            .{ 400, 500 },
            std.math.inf(f32),
            myColor,
            55,
            55,
        ));
        try self.bodies.append(allocator, Base.initRectangle(
            .{ 610, 25 },
            10.0,
            wallColor,
            10,
            10,
        ));

        // walls
        try self.bodies.append(allocator, Base.initRectangle(
            .{ 0, 0 },
            std.math.inf(f32),
            wallColor,
            1280,
            20,
        ));
        try self.bodies.append(allocator, Base.initRectangle(
            .{ 1260, 0 },
            std.math.inf(f32),
            wallColor,
            20,
            720,
        ));
        try self.bodies.append(allocator, Base.initRectangle(
            .{ 0, 700 },
            std.math.inf(f32),
            wallColor,
            1280,
            20,
        ));
        try self.bodies.append(allocator, Base.initRectangle(
            .{ 0, 0 },
            std.math.inf(f32),
            wallColor,
            20,
            720,
        ));

        // add constraints
        const count = self.bodies.items.len - 4;

        try self.constraints.append(allocator, .{
            .s1 = 0,
            .s2 = 1,
            .kind = .{ .distance = .{ .restingLength = 45, .slack = 0.05 } },
        });

        for (0..count) |i| {
            for (i + 1..count) |j| {
                try self.constraints.append(allocator, .{
                    .s1 = i,
                    .s2 = j,
                    .kind = .{ .penetration = .{} },
                });
            }
        }

        for (0..count) |i| {
            for (count..self.bodies.items.len) |j| {
                try self.constraints.append(allocator, .{
                    .s1 = i,
                    .s2 = j,
                    .kind = .{ .penetration = .{} },
                });
            }
        }
    }

    pub fn update(self: *World, dt: f32) void {
        // 1. integrate forces
        for (self.bodies.items) |*b| {
            if (math.isInf(b.mass)) continue;
            applyGravity(b, dt);
        }

        // 2. solve constraints (MULTIPLE ITERATIONS)
        for (0..5) |_| {
            for (self.constraints.items) |*cst| {
                cst.resolve(self.bodies.items);
            }
        }

        // 3. update velocities ONCE
        for (self.bodies.items) |*b| {
            if (math.isInf(b.mass)) continue;
            const v = b.pos - b.prev_pos;
            b.prev_pos = b.pos - v * @as(@Vector(2, f32), @splat(0.99));
        }
    }
    pub fn draw(self: *World) void {
        for (self.bodies.items) |s| {
            s.draw();
        }
    }
};
