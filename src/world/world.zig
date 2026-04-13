const std = @import("std");
const math = std.math;
const c = @import("cRaylib").c;

const Base = @import("shapes").Base;
const colors = @import("colors.zig");
const Constraint = @import("constraints").Constraint;

const initData = @import("initialData.zig");

pub fn applyGravity(b: *Base, dt: f32) void {
    _ = dt;
    b.acc += gravity;
}

pub fn updateVelocity(b: *Base) void {
    const v = b.pos - b.prev_pos;
    const newPrev = b.pos - v * @as(@Vector(2, f32), @splat(0.98)); // damping
    b.prev_pos = newPrev;
}

pub fn integrate(b: *Base, dt: f32) void {
    const dt2 = dt * dt;

    const temp = b.pos;

    b.pos += (b.pos - b.prev_pos) // velocity term
        + b.acc * @as(@Vector(2, f32), @splat(dt2)); // acceleration term

    b.prev_pos = temp;
    b.acc = .{ 0, 0 };
}
const gravity = @Vector(2, f32){ 0.0, 2000.0 };
const gravity_scale = 1;

pub const World = struct {
    bodies: std.ArrayList(Base),
    constraints: std.ArrayList(Constraint),
    positionDeltas: std.ArrayList(@Vector(2, f32)),
    mouseIndex: usize,

    pub fn init(allocator: std.mem.Allocator) !World {
        return .{
            .bodies = try std.ArrayList(Base).initCapacity(allocator, 0),
            .constraints = try std.ArrayList(Constraint).initCapacity(allocator, 0),
            .positionDeltas = try std.ArrayList(@Vector(2, f32)).initCapacity(allocator, 0),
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

        for (self.bodies.items) |_| {
            try self.positionDeltas.append(
                allocator,
                .{ 0.0, 0.0 },
            );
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

        for (0..substeps) |_| {

            // 1. clear accumulators
            for (self.positionDeltas.items) |*d| {
                d.* = .{ 0, 0 };
            }

            // 2. gravity / forces
            for (self.bodies.items) |*b| {
                if (std.math.isInf(b.mass)) continue;
                applyGravity(b, sub_dt);
            }

            // 3. integrate motion (Verlet)
            for (self.bodies.items) |*b| {
                if (std.math.isInf(b.mass)) continue;
                integrate(b, sub_dt);
            }

            // 4. solve constraints (Jacobi)
            for (self.constraints.items) |*cst| {
                cst.resolve(self.bodies.items, self.positionDeltas.items);
            }

            // 5. apply corrections
            for (self.bodies.items, 0..) |*b, i| {
                b.pos += self.positionDeltas.items[i];
            }

            // 6. velocity reconstruction (FEEL FIX)
            for (self.bodies.items) |*b| {
                if (std.math.isInf(b.mass)) continue;
                updateVelocity(b);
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
