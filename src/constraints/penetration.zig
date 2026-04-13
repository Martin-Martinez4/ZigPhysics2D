const std = @import("std");
const Base = @import("shapes").Base;
const collision = @import("collision");

pub const PenetrationConstraint = struct {
    pub fn resolve(_: PenetrationConstraint, s1: *Base, s2: *Base) void {
        const col = collision.isColliding(s1.*, s2.*) orelse return;

        const w1 = if (std.math.isFinite(s1.mass) and s1.mass > 0) 1.0 / s1.mass else 0.0;

        const w2 = if (std.math.isFinite(s2.mass) and s2.mass > 0) 1.0 / s2.mass else 0.0;

        const wSum = w1 + w2;

        if (wSum == 0) return;

        const slop: f32 = 0.01;
        const penetration = col.penetration - slop;

        if (penetration <= 0) return;

        var correction = col.normal * @as(@Vector(2, f32), @splat(penetration));

        const maxCorr: @Vector(2, f32) = .{ 200.0, 200.0 };
        correction = @min(correction, maxCorr);

        const percent: f32 = 0.8;

        var factor1: f32 = 1.0;
        var factor2: f32 = 1.0;

        if (!std.math.isFinite(s1.mass) and !std.math.isFinite(s2.mass)) {
            factor1 = 0.0;
            factor2 = 0.0;
        } else if (!std.math.isFinite(s1.mass)) {
            factor2 = 0.5;
        } else if (!std.math.isFinite(s2.mass)) {
            factor1 = 0.5;
        }

        s1.pos += correction * @as(@Vector(2, f32), @splat((w1 / wSum) * percent * factor1));
        s2.pos -= correction * @as(@Vector(2, f32), @splat((w2 / wSum) * percent * factor2));

        var v1 = s1.pos - s1.prev_pos;
        var v2 = s2.pos - s2.prev_pos;

        const normal = col.normal;

        const rv = v1 - v2;
        const vn = rv[0] * normal[0] + rv[1] * normal[1];

        if (vn < 0) {
            const restitution: f32 = 0.0;

            const impulse = -(1.0 + restitution) * vn * 0.5;
            const impulse_vec = normal * @as(@Vector(2, f32), @splat(impulse));

            v1 += impulse_vec;
            v2 -= impulse_vec;

            s1.prev_pos = s1.pos - v1;
            s2.prev_pos = s2.pos - v2;
        }
    }
};
