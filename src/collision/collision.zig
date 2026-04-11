const s = @import("shapes");

pub fn isColliding(s1: s.Base, s2: s.Base) bool {
    return switch (s1.kind) {
        .circle => |c1| switch (s2.kind) {
            .circle => |c2| circleCircleIsColliding(s1, c1, s2, c2),
            .rectangle => |r2| reactangleCircleIsColliding(s2, r2, s1, c1),
        },

        .rectangle => |r1| switch (s2.kind) {
            .circle => |c2| reactangleCircleIsColliding(s1, r1, s2, c2),
            .rectangle => |r2| rectangleRectangleIsColliding(s1, r1, s2, r2),
        },
    };
}

fn circleCircleIsColliding(s1: s.Base, c1: s.Circle, s2: s.Base, c2: s.Circle) bool {
    const diff: @Vector(2, f32) = s1.pos - s2.pos;
    const dist2 = diff[0] * diff[0] + diff[1] * diff[1];
    const radius = c1.radius + c2.radius;
    return dist2 <= radius * radius;
}

fn rectangleRectangleIsColliding(s1: s.Base, r1: s.Rectangle, s2: s.Base, r2: s.Rectangle) bool {
    const right1 = r1.width + s1.pos[0];
    const bottom1 = s1.pos[1] + r1.height;
    const top1 = s1.pos[1];
    const left1 = s1.pos[0];

    const right2 = r2.width + s2.pos[0];
    const bottom2 = s2.pos[1] + r2.height;
    const top2 = s2.pos[1];
    const left2 = s2.pos[0];

    return !(right1 < left2 or
        left1 > right2 or
        bottom1 < top2 or
        top1 > bottom2);
}

fn reactangleCircleIsColliding(s1: s.Base, r1: s.Rectangle, s2: s.Base, c2: s.Circle) bool {
    const cx = s2.pos[0];
    const cy = s2.pos[1];

    var closestX: f32 = cx;
    var closestY: f32 = cy;

    const left = s1.pos[0];
    const right = s1.pos[0] + r1.width;
    const top = s1.pos[1];
    const bottom = s1.pos[1] + r1.height;

    if (cx < left) {
        closestX = left;
    } else if (cx > right) {
        closestX = right;
    }

    if (cy < top) {
        closestY = top;
    } else if (cy > bottom) {
        closestY = bottom;
    }

    const diff: @Vector(2, f32) = .{ closestX - s2.pos[0], closestY - s2.pos[1] };
    const dist2 = diff[0] * diff[0] + diff[1] * diff[1];
    const radius = c2.radius;
    return dist2 <= radius * radius;
}
