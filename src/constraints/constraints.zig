const Base = @import("shapes").Base;
const PenetrationConstraint = @import("penetration.zig").PenetrationConstraint;
const DistanceConstraint = @import("distance.zig").DistanceConstraint;
const Correction = @import("correction.zig").Correction;

pub const Constraint = struct {
    s1: usize,
    s2: usize,

    kind: Kind,

    pub const Kind = union(enum) {
        penetration: PenetrationConstraint,
        distance: DistanceConstraint,
    };

    pub fn resolve(self: Constraint, bodies: []Base, corrections: []@Vector(2, f32)) void {
        switch (self.kind) {
            .penetration => |p| {
                const delta = p.resolve(&bodies[self.s1], &bodies[self.s2]);

                corrections[self.s1] += delta.a_delta;
                corrections[self.s2] += delta.b_delta;
            },
            .distance => |d| {
                const delta = d.resolve(&bodies[self.s1], &bodies[self.s2]);

                corrections[self.s1] += delta.a_delta;
                corrections[self.s2] += delta.b_delta;
            },
        }
    }
};
