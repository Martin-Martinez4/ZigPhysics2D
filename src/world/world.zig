const std = @import("std");
const math = std.math;
const c = @import("cRaylib").c;

const Base = @import("shapes").Base;
const colors = @import("colors.zig");
const Constraint = @import("constraints").Constraint;
const getArrayCoords = @import("utils.zig").getArrayCoords;

const initData = @import("initialData.zig");

const sleep_velocity_threshold: f32 = 5.0;
const sleep_time: f32 = 0.5;

pub fn applyGravity(b: *Base, dt: f32) void {
    _ = dt;
    b.acc += gravity;
}

pub fn updateVelocity(b: *Base) void {
    const v = b.pos - b.prev_pos;

    // damping
    const newPrev = b.pos - v * @as(@Vector(2, f32), @splat(0.98));
    b.prev_pos = newPrev;
}

pub fn integrate(b: *Base, dt: f32) void {
    const dt2 = dt * dt;

    const temp = b.pos;

    b.pos += (b.pos - b.prev_pos) // velocity term
        // acceleration term
        + b.acc * @as(@Vector(2, f32), @splat(dt2));

    b.prev_pos = temp;
    b.acc = .{ 0, 0 };
}
const gravity = @Vector(2, f32){ 0.0, 0.0 };
const gravity_scale = 1;

pub const World = struct {
    bodies: std.ArrayList(Base),

    distanceConstraints: std.ArrayList(Constraint),
    pentrationConstraints: std.ArrayList(Constraint),
    pinConstraints: std.ArrayList(Constraint),
    angleConstraints: std.ArrayList(Constraint),

    rows: u32 = undefined,
    columns: u32 = undefined,
    cellWidth: f32 = undefined,
    cellHeight: f32 = undefined,
    grid: []std.ArrayList(u32) = undefined,
    mouseIndex: usize,
    width: f32,
    height: f32,
    rng: std.Random.DefaultPrng,

    pub fn init(width: f32, height: f32, allocator: std.mem.Allocator) !World {
        var world: World = .{
            .width = width,
            .height = height,
            .bodies = try std.ArrayList(Base).initCapacity(allocator, 0),

            .distanceConstraints = try std.ArrayList(Constraint).initCapacity(allocator, 0),
            .pentrationConstraints = try std.ArrayList(Constraint)
                .initCapacity(allocator, 20000),
            .pinConstraints = try std.ArrayList(Constraint).initCapacity(allocator, 0),
            .angleConstraints = try std.ArrayList(Constraint).initCapacity(allocator, 0),

            .mouseIndex = 0,
            .rng = std.Random.DefaultPrng.init(12345),
        };

        try world.setup(allocator);

        return world;
    }

    pub fn deinit(self: *World, allocator: std.mem.Allocator) void {
        self.bodies.deinit(allocator);
        self.distanceConstraints.deinit(allocator);
        self.pentrationConstraints.deinit(allocator);
        self.pinConstraints.deinit(allocator);
        self.angleConstraints.deinit(allocator);

        for (self.grid) |*cell| {
            cell.deinit(allocator);
        }
        allocator.free(self.grid);
    }

    pub fn spawnRandomShapes(self: *World, allocator: std.mem.Allocator, count: u16) !void {
        const rand = self.rng.random();

        for (0..count) |_| {
            const is_circle = rand.boolean();

            const pos = @Vector(2, f32){
                rand.float(f32) * self.width + 25,
                rand.float(f32) * self.height * 0.5 + 25,
            };

            const mass = rand.float(f32) * 20.0 + 5.0;

            const id: u32 = @intCast(self.bodies.items.len);

            if (is_circle) {
                try self.bodies.append(allocator, Base.initCircle(
                    id,
                    pos,
                    mass,
                    colors.colors[rand.intRangeLessThan(u32, 0, 9)],
                    rand.float(f32) * 25.0 + 10,
                ));
            } else {
                try self.bodies.append(allocator, Base.initRectangle(
                    id,
                    pos,
                    mass,
                    colors.colors[rand.intRangeLessThan(u32, 33, 40)],
                    rand.float(f32) * 30.0 + 10.0,
                    rand.float(f32) * 30.0 + 10.0,
                ));
            }
        }
    }

    pub fn createClothGrid(
        self: *World,
        allocator: std.mem.Allocator,
        rows: u32,
        columns: u32,
        startX: f32,
        startY: f32,
    ) !void {
        const pointSize: f32 = 2.0;
        const cellSize: f32 = 12.0;
        const slack = 3.0;

        const diagonalRestingLength = cellSize * @sqrt(2.0);

        // 1. Create nodes
        for (0..rows) |r| {
            for (0..columns) |col| {
                const x = @as(f32, @floatFromInt(col)) * cellSize + startX;
                const y = @as(f32, @floatFromInt(r)) * cellSize + startY;

                const id: u32 = @intCast(self.bodies.items.len);

                try self.bodies.append(allocator, .{
                    .objectID = id,
                    .pos = .{ x, y },
                    .prev_pos = .{ x, y },
                    .color = colors.ashGrey,
                    .kind = .{
                        .rectangle = .{ .width = pointSize, .height = pointSize },
                    },
                });
            }
        }

        // 2. Structural constraints (right + down only)
        for (0..rows) |r| {
            for (0..columns) |col| {
                const i = getArrayCoords(r, col, columns);

                // right neighbor
                if (col + 1 < columns) {
                    try self.distanceConstraints.append(allocator, .{
                        .s1 = @intCast(i),
                        .s2 = @intCast(getArrayCoords(r, col + 1, columns)),
                        .kind = .{
                            .distance = .{
                                .slack = pointSize / 2.0,
                                .restingLength = cellSize,
                            },
                        },
                    });
                }

                // down neighbor
                if (r + 1 < rows) {
                    try self.distanceConstraints.append(allocator, .{
                        .s1 = @intCast(i),
                        .s2 = @intCast(getArrayCoords(r + 1, col, columns)),
                        .kind = .{
                            .distance = .{
                                .slack = slack,
                                .restingLength = cellSize,
                            },
                        },
                    });
                }

                // shear (diagonal)
                if (r + 1 < rows and col + 1 < columns) {
                    try self.distanceConstraints.append(allocator, .{
                        .s1 = @intCast(i),
                        .s2 = @intCast(getArrayCoords(r + 1, col + 1, columns)),
                        .kind = .{
                            .distance = .{
                                .slack = slack,
                                .restingLength = diagonalRestingLength,
                            },
                        },
                    });
                }

                if (r + 1 < rows and col > 0) {
                    try self.distanceConstraints.append(allocator, .{
                        .s1 = @intCast(i),
                        .s2 = @intCast(getArrayCoords(r + 1, col - 1, columns)),
                        .kind = .{
                            .distance = .{
                                .slack = slack,
                                .restingLength = diagonalRestingLength,
                            },
                        },
                    });
                }
            }
        }

        // 3. Pin top row
        for (0..columns) |col| {
            const i = getArrayCoords(0, col, columns);

            try self.pinConstraints.append(allocator, .{
                .s1 = @intCast(i),
                .s2 = @intCast(i),
                .kind = .{
                    .pin = .{
                        .position = self.bodies.items[i].pos,
                        .stiffness = .{ 1.0, 1.0 },
                    },
                },
            });
        }
    }

    pub fn createChain(self: *World, allocator: std.mem.Allocator, numberOfSegements: u32, distanceBetween: f32, slack: f32) !void {
        const rand = self.rng.random();

        var id: u32 = @intCast(self.bodies.items.len);
        const firstIndex = id;

        for (0..numberOfSegements) |i| {
            if (i != 0) {
                id = @intCast(self.bodies.items.len);
            }

            const iFloat: f32 = @floatFromInt(i);

            try self.bodies.append(
                allocator,
                Base.initRectangle(
                    id,
                    .{
                        100 + iFloat * distanceBetween,
                        100 + iFloat * distanceBetween,
                    },
                    10,
                    colors.colors[rand.intRangeLessThan(u32, 33, 40)],
                    5.0,
                    5.0,
                ),
            );
        }

        if (id > 0) {
            for (firstIndex..id) |i| {
                try self.distanceConstraints.append(allocator, .{
                    .s1 = @intCast(i),
                    .s2 = i + 1,
                    .kind = .{
                        .distance = .{
                            .slack = slack,
                            .restingLength = distanceBetween,
                        },
                    },
                });

                try self.angleConstraints.append(allocator, .{
                    .s1 = @intCast(i),
                    .s2 = i + 1,
                    .kind = .{
                        .angle = .{
                            .leeway = 0,
                            .limit = 5,
                        },
                    },
                });
            }
        }

        self.bodies.items[firstIndex].mass = std.math.inf(f32);

        self.mouseIndex = firstIndex;
    }

    pub fn setup(self: *World, allocator: std.mem.Allocator) !void {
        // try createClothGrid(
        //     self,
        //     allocator,
        //     30,
        //     30,
        //     (self.width / 2) - (30 * 12 / 2),
        //     40,
        // );
        try self.createChain(allocator, 30, 15.0, 1.0);

        // try self.spawnRandomShapes(allocator, 5);

        var id: u32 = @intCast(self.bodies.items.len);

        try self.bodies.append(allocator, Base.initRectangle(
            id,
            .{ 0, -180 },
            std.math.inf(f32),
            colors.wallColor,
            1280.0,
            200.0,
        ));

        id = @intCast(self.bodies.items.len);
        try self.bodies.append(allocator, Base.initRectangle(
            id,
            .{ 1260, 0 },
            std.math.inf(f32),
            colors.wallColor,
            200.0,
            720.0,
        ));

        id = @intCast(self.bodies.items.len);
        try self.bodies.append(allocator, Base.initRectangle(
            id,
            .{ 0, 700 },
            std.math.inf(f32),
            colors.wallColor,
            1280.0,
            200.0,
        ));

        id = @intCast(self.bodies.items.len);
        try self.bodies.append(allocator, Base.initRectangle(
            id,
            .{ -180, 0 },
            std.math.inf(f32),
            colors.wallColor,
            200.0,
            720.0,
        ));

        // mouse pointer
        // id = @intCast(self.bodies.items.len);
        // try self.bodies.append(allocator, Base.initRectangle(
        //     id,
        //     .{ 0, -180 },
        //     std.math.inf(f32),
        //     colors.wallColor,
        //     36.0,
        //     36.0,
        // ));
        // self.mouseIndex = id;

        // id = @intCast(self.bodies.items.len);
        // try self.bodies.append(allocator, Base.initRectangle(
        //     id,
        //     .{ 0, -180 },
        //     40.0,
        //     colors.wallColor,
        //     36.0,
        //     36.0,
        // ));

        // id = @intCast(self.bodies.items.len);
        // try self.bodies.append(allocator, Base.initRectangle(
        //     id,
        //     .{ 0, 100 },
        //     30.0,
        //     colors.wallColor,
        //     36.0,
        //     36.0,
        // ));

        // try self.distanceConstraints.append(allocator, .{
        //     .s1 = @intCast(id),
        //     .s2 = @intCast(id - 1),
        //     .kind = .{
        //         .distance = .{
        //             .slack = 1.0,
        //             .restingLength = 75.0,
        //         },
        //     },
        // });

        // try self.angleConstraints.append(allocator, .{
        //     .s1 = @intCast(id),
        //     .s2 = @intCast(id - 1),
        //     .kind = .{
        //         .angle = .{
        //             .leeway = 0,
        //             .limit = 30,
        //         },
        //     },
        // });

        // grid here

        const cellSize: f32 = 20.0;

        self.columns = @intFromFloat(@ceil(self.width / cellSize));
        self.rows = @intFromFloat(@ceil(self.height / cellSize));

        self.cellWidth = cellSize;
        self.cellHeight = cellSize;

        self.grid = try allocator.alloc(std.ArrayList(u32), self.columns * self.rows);

        for (self.grid) |*cell| {
            cell.* = try std.ArrayList(u32).initCapacity(allocator, 0);
        }

        for (0..6) |_| {
            for (self.pentrationConstraints.items) |*cst| {
                cst.resolve(self.bodies.items);
            }

            for (self.distanceConstraints.items) |*cst| {
                cst.resolve(self.bodies.items);
            }

            for (self.angleConstraints.items) |*cst| {
                cst.resolve(self.bodies.items);
            }

            for (self.pinConstraints.items) |*cst| {
                cst.resolve(self.bodies.items);
            }
        }
    }

    pub fn update(self: *World, allocator: std.mem.Allocator, dt: f32) !void {
        const substeps = 2;
        const sub_dt = dt / @as(f32, substeps);
        const solver_iters = 4;

        // var seen = std.AutoArrayHashMap(u64, void).init(allocator);
        // defer seen.deinit();
        for (0..substeps) |_| {
            self.pentrationConstraints.clearRetainingCapacity();
            // 3.5 put fill in collision grid
            for (self.bodies.items) |*b| {
                try addShapeToGrid(self, allocator, b.*);
            }
            for (self.grid) |cell| {
                for (cell.items, 0..) |a, i| {
                    for (cell.items[i + 1 ..]) |b| {
                        // const min_id: u32 = @min(a, b);

                        if (a < b) {
                            try self.pentrationConstraints.append(allocator, .{
                                .s1 = a,
                                .s2 = b,
                                .kind = .{ .penetration = .{} },
                            });
                        }
                    }
                }
            }
            // seen.clearRetainingCapacity();
            for (self.grid) |*cell| {
                cell.clearRetainingCapacity();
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

            for (0..solver_iters) |_| {
                for (self.distanceConstraints.items) |*cst| {
                    cst.resolve(self.bodies.items);
                }
                for (self.pentrationConstraints.items) |*cst| {
                    cst.resolve(self.bodies.items);
                }
                for (self.angleConstraints.items) |*cst| {
                    cst.resolve(self.bodies.items);
                }

                for (self.pinConstraints.items) |*cst| {
                    cst.resolve(self.bodies.items);
                }
            }

            // 6. velocity reconstruction
            for (self.bodies.items) |*b| {
                if (std.math.isInf(b.mass)) continue;
                updateVelocity(b);
            }
        }
    }

    fn addRectToGrid(
        self: *World,
        allocator: std.mem.Allocator,
        topLeft: @Vector(2, f32),
        width: f32,
        height: f32,
        id: u32,
    ) !void {
        const invCellW = 1.0 / self.cellWidth;
        const invCellH = 1.0 / self.cellHeight;

        const minX: i32 = @intFromFloat(@floor(topLeft[0] * invCellW));
        const minY: i32 = @intFromFloat(@floor(topLeft[1] * invCellH));

        const maxX: i32 = @intFromFloat(@floor((topLeft[0] + width) * invCellW));
        const maxY: i32 = @intFromFloat(@floor((topLeft[1] + height) * invCellH));

        const maxCols: i32 = @intCast(self.columns - 1);
        const maxRows: i32 = @intCast(self.rows - 1);

        const clampedMinX = @max(0, @min(minX, maxCols));
        const clampedMinY = @max(0, @min(minY, maxRows));
        const clampedMaxX = @max(0, @min(maxX, maxCols));
        const clampedMaxY = @max(0, @min(maxY, maxRows));

        for (@as(usize, clampedMinX)..@as(usize, clampedMaxX) + 1) |x| {
            for (@as(usize, clampedMinY)..@as(usize, clampedMaxY) + 1) |y| {
                const idx = getArrayCoords(y, x, self.columns);
                try self.grid[idx].append(allocator, id);
            }
        }
    }

    fn addShapeToGrid(self: *World, allocator: std.mem.Allocator, b: Base) !void {
        switch (b.kind) {
            .circle => |circ| {
                try addRectToGrid(self, allocator, b.pos - @as(@Vector(2, f32), @splat(circ.radius)), circ.radius * 2, circ.radius * 2, b.objectID);
            },
            .rectangle => |r| {
                try addRectToGrid(self, allocator, b.pos, r.width, r.height, b.objectID);
            },
        }
    }

    pub fn updateMouse(self: *World, mouse: @Vector(2, f32)) void {
        var m = &self.bodies.items[self.mouseIndex];

        const new_prev = m.pos;
        m.pos = mouse;
        m.prev_pos = new_prev;

        return;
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
