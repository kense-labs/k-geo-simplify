namespace geo_simplify_core;

import std;

inline fn farthest_point(xs: i64[16]&, ys: i64[16]&, a: i64, b: i64) -> i64, i64, i64 {
    let ax = xs[a & 15];
    let ay = ys[a & 15];
    let dx = xs[b & 15] - ax;
    let dy = ys[b & 15] - ay;
    let len2 = dx * dx + dy * dy;
    var best_i: i64 = -1;
    var max_d2: i64 = -1;
    if len2 == 0 {
        for i in (a + 1)..b {
            let ex = xs[i & 15] - ax;
            let ey = ys[i & 15] - ay;
            let d2 = ex * ex + ey * ey;
            if d2 > max_d2 { max_d2 = d2; best_i = i; }
        }
        return best_i, max_d2, 1;
    }
    for i in (a + 1)..b {
        let cross = (xs[i & 15] - ax) * dy - (ys[i & 15] - ay) * dx;
        let d2 = cross * cross;
        if d2 > max_d2 { max_d2 = d2; best_i = i; }
    }
    return best_i, max_d2, len2;
}
