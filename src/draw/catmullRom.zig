pub fn catmullRom(
    p0: @Vector(2, f32),
    p1: @Vector(2, f32),
    p2: @Vector(2, f32),
    p3: @Vector(2, f32),
    t: f32,
) @Vector(2, f32) {
    const t2 = t * t;
    const t3 = t2 * t;

    const tVec: @Vector(2, f32) = .{ t, t };
    const t3Vec: @Vector(2, f32) = .{ t3, t3 };

    return .{ 0.5, 0.5 } * ((.{ 2, 0, 2.0 } * p1) + (-p0 + p2) * tVec + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 +
        (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3Vec);
}
