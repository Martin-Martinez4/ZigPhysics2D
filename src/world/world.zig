const std = @import("std");
const math = std.math;
const c = @import("cRaylib").c;

const Base = @import("shapes").Base;
const colors = @import("colors.zig");
const Constraint = @import("constraints").Constraint;

const initData = @import("initialData.zig");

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

const gravity = @Vector(2, f32){ 0.0, 9800 };
const gravity_scale = 1;

pub const World = struct {
    bodies: std.ArrayList(Base),
    constraints: std.ArrayList(Constraint),
    // positionDeltas: std.ArrayList(@Vector(2, f32)),
    mouseIndex: usize,

    pub fn init(allocator: std.mem.Allocator) !World {
        return .{
            .bodies = try std.ArrayList(Base).initCapacity(allocator, 0),
            .constraints = try std.ArrayList(Constraint).initCapacity(allocator, 0),
            .mouseIndex = 0,
        };
    }

    pub fn deinit(self: *World, allocator: std.mem.Allocator) void {
        self.bodies.deinit(allocator);
        self.constraints.deinit(allocator);
    }

    pub fn setup(self: *World, allocator: std.mem.Allocator) !void {
        for (initData.initialShapes) |s| {
            switch (s.kind) {
                .circle => |circ| {
                    try self.bodies.append(allocator, Base.initCircle(
                        s.pos,
                        s.mass,
                        s.color,
                        circ.radius,
                    ));
                },

                .rectangle => |r| {
                    try self.bodies.append(allocator, Base.initRectangle(
                        s.pos,
                        s.mass,
                        s.color,
                        r.width,
                        r.height,
                    ));
                },
            }
        }

        // add constraints
        const count = self.bodies.items.len - 4;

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
        const substeps = 4;
        const sub_dt = dt / @as(f32, substeps);

        for (self.bodies.items) |*b| {
            if (math.isInf(b.mass)) continue;
            applyGravity(b, sub_dt);
        }
        for (0..substeps) |_| {
            for (self.constraints.items) |*cst| {
                cst.resolve(self.bodies.items);
            }
        }
    }

    pub fn updateMouse(self: *World, mouse: @Vector(2, f32)) void {
        var m = &self.bodies.items[self.mouseIndex];

        const new_prev = m.pos;
        m.pos = mouse;
        m.prev_pos = new_prev;
    }
    pub fn draw(self: *World) void {
        for (self.bodies.items) |s| {
            s.draw();
        }
    }

    pub fn drawMouse(self: *World) void {
        self.bodies.items[self.mouseIndex].draw();
    }
};
