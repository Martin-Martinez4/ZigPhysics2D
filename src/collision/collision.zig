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

fn circleCircleIsColliding(s1: s.Base, c1: s.Circle, s2: s.Base, c2: s.Circle) ?CollisionData {
    const diff: @Vector(2, f32) = s2.pos - s1.pos;
    const dist2 = diff[0] * diff[0] + diff[1] * diff[1];
    const radius = c1.radius + c2.radius;

    if (dist2 > radius * radius) {
        return null;
    }

    const dist = @sqrt(dist2);

    // fallback
    var normal: @Vector(2, f32) = .{ 1, 0 };
    if (dist > 0.0001) {
        normal = diff / @as(@Vector(2, f32), @splat(dist));
    }

    return .{
        .normal = normal,
        .penetration = radius - dist,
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
    const cx = s2.pos[0];
    const cy = s2.pos[1];

    const left = s1.pos[0];
    const right = s1.pos[0] + r1.width;
    const top = s1.pos[1];
    const bottom = s1.pos[1] + r1.height;

    // closest point on rectangle
    const closestX = @max(left, @min(right, cx));
    const closestY = @max(top, @min(bottom, cy));

    const diff = s2.pos - @Vector(2, f32){ closestX, closestY };
    const dist2 = diff[0] * diff[0] + diff[1] * diff[1];

    const radius = c2.radius;

    if (dist2 > radius * radius) {
        return null;
    }

    const dist = @sqrt(dist2);

    var normal: @Vector(2, f32) = .{ 0, 1 };
    if (s2.pos[1] < s1.pos[1]) normal = .{ 0, -1 };

    if (dist > 0.0001) {
        normal = diff / @as(@Vector(2, f32), @splat(dist));
    } else {
        // choose smallest penetration axis
        const dx_left = cx - left;
        const dx_right = right - cx;
        const dy_top = cy - top;
        const dy_bottom = bottom - cy;

        const minX = if (dx_left < dx_right) dx_left else -dx_right;
        const minY = if (dy_top < dy_bottom) dy_top else -dy_bottom;

        if (@abs(minX) < @abs(minY)) {
            normal = .{ if (minX > 0) -1 else 1, 0 };
        } else {
            normal = .{ 0, if (minY > 0) -1 else 1 };
        }
    }

    const slop = 0.01;
    const penetration = radius - dist;

    if (penetration <= slop) return null;

    return .{
        .normal = normal,
        .penetration = penetration,
    };
}
