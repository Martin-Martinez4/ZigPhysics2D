const s = @import("shapes");

pub const CollisionData = struct {
    normal: @Vector(2, f32),
    penetration: f32,
};

pub fn isColliding(s1: s.Base, s2: s.Base) ?CollisionData {
    return switch (s1.kind) {
        .circle => |c1| switch (s2.kind) {
            .circle => |c2| circleCircleIsColliding(s1, c1, s2, c2),
            .rectangle => |r2| rectangleCircleIsColliding(s2, r2, s1, c1),
        },

        .rectangle => |r1| switch (s2.kind) {
            .circle => |c2| rectangleCircleIsColliding(s1, r1, s2, c2),
            .rectangle => |r2| rectangleRectangleIsColliding(s1, r1, s2, r2),
        },
    };
}

fn circleCircleIsColliding(
    s1: s.Base,
    c1: s.Circle,
    s2: s.Base,
    c2: s.Circle,
) ?CollisionData {
    const diff: @Vector(2, f32) = s1.pos - s2.pos;

    const dist2 = diff[0] * diff[0] + diff[1] * diff[1];
    const radius = c1.radius + c2.radius;

    if (dist2 > radius * radius) return null;

    const dist = @sqrt(dist2);

    const slop: f32 = 0.01;

    const penetration = radius - dist - slop;
    if (penetration <= 0) return null;

    var normal: @Vector(2, f32) = .{ 1, 0 };

    if (dist > 0.000001) {
        normal = diff / @as(@Vector(2, f32), @splat(dist));
    } else {
        // stable fallback direction (important!)
        normal = .{ 0, 1 };
    }

    return .{
        .normal = normal,
        .penetration = penetration,
    };
}

fn rectangleRectangleIsColliding(
    s1: s.Base,
    r1: s.Rectangle,
    s2: s.Base,
    r2: s.Rectangle,
) ?CollisionData {
    const center1 = s1.pos + @Vector(2, f32){ r1.width * 0.5, r1.height * 0.5 };
    const center2 = s2.pos + @Vector(2, f32){ r2.width * 0.5, r2.height * 0.5 };

    const diff = center1 - center2;

    const half1 = @Vector(2, f32){ r1.width * 0.5, r1.height * 0.5 };
    const half2 = @Vector(2, f32){ r2.width * 0.5, r2.height * 0.5 };

    const overlap = half1 + half2 - @abs(diff);

    if (overlap[0] <= 0 or overlap[1] <= 0) {
        return null;
    }

    if (overlap[0] < overlap[1]) {
        return .{
            .normal = if (diff[0] > 0) .{ 1, 0 } else .{ -1, 0 },
            .penetration = overlap[0],
        };
    } else {
        return .{
            .normal = if (diff[1] > 0) .{ 0, 1 } else .{ 0, -1 },
            .penetration = overlap[1],
        };
    }
}

fn rectangleCircleIsColliding(
    s1: s.Base,
    r1: s.Rectangle,
    s2: s.Base,
    c2: s.Circle,
) ?CollisionData {
    const rx = s1.pos[0];
    const ry = s1.pos[1];

    const cx = s2.pos[0];
    const cy = s2.pos[1];

    const half = @Vector(2, f32){ r1.width * 0.5, r1.height * 0.5 };
    const center = @Vector(2, f32){ rx + half[0], ry + half[1] };

    // ALWAYS rectangle → circle vector (canonical direction)
    // const diff = s2.pos - center;

    const closest = @Vector(2, f32){
        @max(rx, @min(cx, rx + r1.width)),
        @max(ry, @min(cy, ry + r1.height)),
    };

    const closestDiff = s2.pos - closest;

    const dist2 = closestDiff[0] * closestDiff[0] + closestDiff[1] * closestDiff[1];

    const radius = c2.radius;

    if (dist2 > radius * radius) return null;

    const dist = @sqrt(dist2);

    var normal: @Vector(2, f32) = undefined;

    if (dist > 0.000001) {
        normal = closestDiff / @as(@Vector(2, f32), @splat(dist));
    } else {
        // fallback: use rectangle center direction ONLY
        const dir = s2.pos - center;
        const len2 = dir[0] * dir[0] + dir[1] * dir[1];

        if (len2 > 0.000001) {
            const len = @sqrt(len2);
            normal = dir / @as(@Vector(2, f32), @splat(len));
        } else {
            normal = .{ 0, 1 };
        }
    }

    const penetration = c2.radius - dist;
    const slop: f32 = 0.01;

    if (penetration <= slop) return null;

    return .{
        .normal = normal,
        .penetration = penetration - slop,
    };
}
