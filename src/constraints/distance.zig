const std = @import("std");
const Base = @import("shapes").Base;
const Correction = @import("correction.zig").Correction;

pub const DistanceConstraint = struct {
    // has to be s1 to s2
    restingLength: f32,
    slack: f32,

    pub fn resolve(self: DistanceConstraint, s1: *Base, s2: *Base) Correction {
        const diff = s2.pos - s1.pos;

        const dist2 = diff[0] * diff[0] + diff[1] * diff[1];
        if (dist2 < 0.000001) return Correction{ .a_delta = .{ 0, 0 }, .b_delta = .{ 0, 0 } };

        const dist = @sqrt(dist2);

        const err = dist - self.restingLength;
        if (@abs(err) <= self.slack) return Correction{ .a_delta = .{ 0, 0 }, .b_delta = .{ 0, 0 } };

        const normal = diff / @as(@Vector(2, f32), @splat(dist));

        const w1 = if (std.math.isFinite(s1.mass) and s1.mass > 0) 1.0 / s1.mass else 0.0;
        const w2 = if (std.math.isFinite(s2.mass) and s2.mass > 0) 1.0 / s2.mass else 0.0;

        const wSum = w1 + w2;
        if (wSum == 0) return Correction{ .a_delta = .{ 0, 0 }, .b_delta = .{ 0, 0 } };

        const max_correction: f32 = 10.0;
        const clamped_error = std.math.clamp(err, -max_correction, max_correction);

        const stiffness: f32 = 0.2;

        const correction = normal *
            @as(@Vector(2, f32), @splat(clamped_error * stiffness));

        return .{
            .a_delta = correction * @as(@Vector(2, f32), @splat(w1 / wSum)),
            .b_delta = -correction * @as(@Vector(2, f32), @splat(w2 / wSum)),
        };
    }
};
