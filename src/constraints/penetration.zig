const std = @import("std");
const Base = @import("shapes").Base;
const collision = @import("collision");
const Correction = @import("correction.zig").Correction;

var prng = std.Random.DefaultPrng.init(12345);
const rand = prng.random();

pub const PenetrationConstraint = struct {
    pub fn resolve(_: PenetrationConstraint, s1: *Base, s2: *Base) Correction {
        const col = collision.isColliding(s1.*, s2.*) orelse return .{
            .a_delta = .{ 0, 0 },
            .b_delta = .{ 0, 0 },
        };

        const w1 = if (std.math.isFinite(s1.mass) and s1.mass > 0) 1.0 / s1.mass else 0.0;
        const w2 = if (std.math.isFinite(s2.mass) and s2.mass > 0) 1.0 / s2.mass else 0.0;

        const wSum = w1 + w2;
        if (wSum == 0) return .{
            .a_delta = .{ 0, 0 },
            .b_delta = .{ 0, 0 },
        };

        const slop: f32 = 0.01;
        const penetration = col.penetration - slop;
        const threshold: f32 = 0.1;
        const scale = @min(penetration / threshold, 1.0);
        const effective = penetration * scale;

        var correction = col.normal * @as(@Vector(2, f32), @splat(effective));

        const maxLen = 200.0;
        const maxLen2 = maxLen * maxLen;

        const len2 = correction[0] * correction[0] + correction[1] * correction[1];
        if (len2 > maxLen2) {
            const len = @sqrt(len2);
            correction *= @as(@Vector(2, f32), @splat(maxLen / len));
        }

        const jitter = 0.001;
        correction += .{
            (rand.float(f32) * 0.999 - 0.5) * jitter,
            (rand.float(f32) * 0.999 - 0.5) * jitter,
        };

        const percent: f32 = 0.65;

        return .{
            .a_delta = correction * @as(@Vector(2, f32), @splat((w1 / wSum) * percent)),
            .b_delta = correction * @as(@Vector(2, f32), @splat(-(w2 / wSum) * percent)),
        };
    }
};
