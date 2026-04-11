const Base = @import("shapes").Base;
const PenetrationConstraint = @import("penetration.zig").PenetrationConstraint;
const DistanceConstraint = @import("distance.zig").DistanceConstraint;

pub const Constraint = struct {
    s1: usize,
    s2: usize,

    kind: Kind,

    pub const Kind = union(enum) {
        penetration: PenetrationConstraint,
        distance: DistanceConstraint,
    };

    pub fn resolve(self: Constraint, bodies: []Base) void {
        switch (self.kind) {
            .penetration => |p| {
                p.resolve(&bodies[self.s1], &bodies[self.s2]);
            },
            .distance => |d| {
                d.resolve(&bodies[self.s1], &bodies[self.s2]);
            },
        }
    }
};
