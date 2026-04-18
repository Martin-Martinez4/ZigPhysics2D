const std = @import("std");
const math = std.math;
const c = @import("cRaylib").c;
const colors = @import("colors.zig");

const Circle = struct {
    radius: f32,
};

const Rectangle = struct {
    width: f32,
    height: f32,
};

pub const ShapeData = struct {
    pos: @Vector(2, f32),
    mass: f32 = 1.0,
    color: c.Color = colors.pacificBlue,

    kind: ShapeKind,

    pub const ShapeKind = union(enum) {
        circle: Circle,
        rectangle: Rectangle,
    };
};

const Penetration = struct {};
const Distance = struct {
    restingLength: f32,
    slack: f32,
};

pub const ConstraintData = struct {
    kind: ConstraintKind,
    index1: u32,
    index2: u32,

    pub const ConstraintKind = union(enum) {
        penetration: Penetration,
        distance: Distance,
    };
};

pub const WorldData = struct {
    shapes: []ShapeData,
    constraints: []ConstraintData,
};

pub const initialShapes = [110]ShapeData{
    .{
        .pos = .{ 600, 100 },
        .mass = std.math.inf(f32),
        .color = colors.rustySpice,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 200, 200 },
        .mass = 10.0,
        .color = colors.oxidizedIron,
        .kind = .{ .circle = .{ .radius = 15.0 } },
    },

    .{
        .pos = .{ 220, 220 },
        .mass = 20.0,
        .color = colors.royalGold,
        .kind = .{ .rectangle = .{ .width = 25.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.seaGreen,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 400, 500 },
        .mass = 10.0,
        .color = colors.deepLilac,
        .kind = .{ .circle = .{ .radius = 20.0 } },
    },
    .{
        .pos = .{ 400, 100 },
        .mass = 15.0,
        .color = colors.burntTangerine,
        .kind = .{ .rectangle = .{ .width = 20.0, .height = 50.0 } },
    },
    .{
        .pos = .{ 620, 25 },
        .mass = 55.0,
        .color = colors.darkWalnut,
        .kind = .{ .rectangle = .{ .width = 35.0, .height = 25.0 } },
    },

    // walls
    .{
        .pos = .{ 0, -180 },
        .mass = std.math.inf(f32),
        .color = colors.wallColor,
        .kind = .{ .rectangle = .{ .width = 1280.0, .height = 200.0 } },
    },
    .{
        .pos = .{ 1260, 0 },
        .mass = std.math.inf(f32),
        .color = colors.wallColor,
        .kind = .{ .rectangle = .{ .width = 200.0, .height = 720.0 } },
    },
    .{
        .pos = .{ 0, 700 },
        .mass = std.math.inf(f32),
        .color = colors.wallColor,
        .kind = .{ .rectangle = .{ .width = 1280.0, .height = 200.0 } },
    },
    .{
        .pos = .{ -180, 0 },
        .mass = std.math.inf(f32),
        .color = colors.wallColor,
        .kind = .{ .rectangle = .{ .width = 200.0, .height = 720.0 } },
    },
};

// pub const initialConstraits = []ConstraintData{
//     .{
//       .
//     }
// };
