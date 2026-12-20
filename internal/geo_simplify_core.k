namespace geo_simplify_core;

import std;

fn perp_dist_sq_scaled(px: i64, py: i64, ax: i64, ay: i64, bx: i64, by: i64) -> i64, i64 {
    let dx = bx - ax;
    let dy = by - ay;
    let len2 = dx * dx + dy * dy;
    if len2 == 0 {
        let ex = px - ax;
        let ey = py - ay;
        return ex * ex + ey * ey, 1;
    }
    let cross = (px - ax) * dy - (py - ay) * dx;
    return cross * cross, len2;
}
