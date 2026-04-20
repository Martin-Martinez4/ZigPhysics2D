const Base = @import("shapes").Base;
const PenetrationConstraint = @import("penetration.zig").PenetrationConstraint;
const DistanceConstraint = @import("distance.zig").DistanceConstraint;
const PinConstraint = @import("pin.zig").PinConstraint;
const AngleConstraint = @import("angle.zig").AngleConstraint;

const Correction = @import("correction.zig").Correction;

pub const Constraint = struct {
    s1: usize,
    s2: usize,

    kind: Kind,

    pub const Kind = union(enum) {
        penetration: PenetrationConstraint,
        distance: DistanceConstraint,
        pin: PinConstraint,
        angle: AngleConstraint,
    };

    pub fn resolve(
        self: Constraint,
        bodies: []Base,
    ) void {
        switch (self.kind) {
            .penetration => |p| {
                const delta = p.resolve(&bodies[self.s1], &bodies[self.s2]);

                bodies[self.s1].pos += delta.a_delta;
                bodies[self.s2].pos += delta.b_delta;
            },
            .distance => |d| {
                const delta = d.resolve(&bodies[self.s1], &bodies[self.s2]);

                bodies[self.s1].pos += delta.a_delta;
                bodies[self.s2].pos += delta.b_delta;
            },
            .pin => |pin| {
                const delta = pin.resolve(&bodies[self.s1]);

                bodies[self.s1].pos += delta.a_delta;
                bodies[self.s2].pos += delta.b_delta;
            },
            .angle => |a| {
                const delta = a.resolve(&bodies[self.s1], &bodies[self.s2]);
                bodies[self.s1].pos += delta.a_delta;
                bodies[self.s2].pos += delta.b_delta;
            },
        }
    }
};
