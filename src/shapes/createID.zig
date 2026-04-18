var next_id: u32 = 0;

pub fn createObjectID() u32 {
    next_id += 1;
    return next_id - 1;
}
