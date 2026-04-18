const Base = @import("shapes").Base;
const Correction = @import("correction.zig").Correction;

pub const PinConstraint = struct {
    position: @Vector(2, f32),
    stiffness: @Vector(2, f32) = .{ 1.0, 1.0 },

    pub fn resolve(self: PinConstraint, s1: *Base) Correction {
        const diff = (self.position - s1.pos) * self.stiffness;

        return .{
            .a_delta = diff,
            .b_delta = .{ 0, 0 },
        };
    }
};
