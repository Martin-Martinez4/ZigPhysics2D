const Base = @import("shapes").Base;

pub const DistanceConstraint = struct {
    pub fn resolve(_: DistanceConstraint, _: *Base, _: *Base) void {
        return;
    }
};
