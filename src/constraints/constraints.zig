const Base = @import("shapes").Base;

pub const Constraint = struct {
    s1: *Base,
    s2: *Base,

    kind: Kind,

    pub const Kind = union(enum) {};

    pub fn resolve() void {}
};
