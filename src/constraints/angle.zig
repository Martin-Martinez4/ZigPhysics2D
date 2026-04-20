const std = @import("std");
const Base = @import("shapes").Base;
const Correction = @import("correction.zig").Correction;

pub const AngleConstraint = struct {
    // has to be s1 to s2
    limit: f32,
    leeway: f32,
    refDir: @Vector(2, f32) = .{ 1, 0 },

    pub fn resolve(self: AngleConstraint, s1: *Base, s2: *Base) Correction {
        const dir = s2.pos - s1.pos;

        const dot = dir[0] * self.refDir[0] + dir[1] * self.refDir[1];
        const cross = dir[0] * self.refDir[1] - dir[1] * self.refDir[0];

        const angle = std.math.atan2(cross, dot);

        const clamped = std.math.clamp(angle, -self.limit, self.limit);
        var correction = angle - clamped;

        const max_corr: f32 = 0.15;
        correction = std.math.clamp(correction, -max_corr, max_corr);

        const perp = @Vector(2, f32){ -dir[1], dir[0] };

        const percent: f32 = 0.2;

        const delta = perp * @as(@Vector(2, f32), @splat(-correction * percent));

        return .{
            .a_delta = @splat(0.0),
            .b_delta = delta,
        };
    }
};
