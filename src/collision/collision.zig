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
            .rectangle => |r2| rectangleRectangleIsColliding(s1, r1, s2, r2),
            .circle => |c2| block: {
                const col = rectangleCircleIsColliding(s1, r1, s2, c2);
                if (col != null) {
                    break :block CollisionData{
                        .normal = col.?.normal * @as(@Vector(2, f32), @splat(-1.0)),
                        .penetration = col.?.penetration,
                    };
                } else {
                    break :block null;
                }
            },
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
    const rect = s1.pos;
    const circle = s2.pos;

    const min = rect;
    const max = @Vector(2, f32){
        rect[0] + r1.width,
        rect[1] + r1.height,
    };

    // ---- STEP 1: check if circle center is inside rectangle
    const inside =
        circle[0] >= min[0] and circle[0] <= max[0] and
        circle[1] >= min[1] and circle[1] <= max[1];

    var normal: @Vector(2, f32) = .{ 0, 0 };
    var penetration: f32 = 0;

    if (inside) {

        // INSIDE CASE: compute shortest escape direction

        const left = circle[0] - min[0];
        const right = max[0] - circle[0];
        const top = circle[1] - min[1];
        const bottom = max[1] - circle[1];

        const min_dist = @min(@min(left, right), @min(top, bottom));

        if (min_dist == left) {
            normal = .{ -1, 0 };
            penetration = c2.radius + left;
        } else if (min_dist == right) {
            normal = .{ 1, 0 };
            penetration = c2.radius + right;
        } else if (min_dist == top) {
            normal = .{ 0, -1 };
            penetration = c2.radius + top;
        } else {
            normal = .{ 0, 1 };
            penetration = c2.radius + bottom;
        }

        return .{
            .normal = normal,
            .penetration = penetration,
        };
    }

    // ---- OUTSIDE CASE existing closest-point used

    const closest = @Vector(2, f32){
        @max(min[0], @min(circle[0], max[0])),
        @max(min[1], @min(circle[1], max[1])),
    };

    const diff = circle - closest;

    const dist2 = diff[0] * diff[0] + diff[1] * diff[1];
    const r2 = c2.radius * c2.radius;

    if (dist2 > r2) return null;

    const dist = @sqrt(@max(dist2, 1e-8));

    return .{
        .normal = diff / @as(@Vector(2, f32), @splat(dist)),
        .penetration = c2.radius - dist,
    };
}
