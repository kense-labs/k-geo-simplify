namespace geo_simplify;

import std;
import .internal.geo_simplify_core;

struct Polyline {
    n:  i64     = 0,
    xs: i64[16] = [0; 16],
    ys: i64[16] = [0; 16],
}

struct SimplifyResult {
    ok:         bool     = false,
    rc:         i64      = 0,
    kept_count: i64      = 0,
    out:        Polyline = Polyline { .. },
}

inline fn simplify_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "polyline_too_short"; }
    return "negative_tolerance";
}

inline fn simplify(line: Polyline&, epsilon: i64) -> SimplifyResult {
    let n = line.n;
    if n < 2 || n > 16 {
        return SimplifyResult { ok: false, rc: 1, .. };
    }
    if epsilon < 0 {
        return SimplifyResult { ok: false, rc: 2, .. };
    }
    var keep_mask: i64     = 1 | (1 << ((n - 1) & 15));
    var st:        i64[16] = [0; 16];
    var top:       i64     = 1;
    st[0] = (n - 1) << 8;
    let eps2 = epsilon * epsilon;
    while top > 0 {
        top -= 1;
        let pair = st[top & 15];
        let a = pair & 255;
        let b = pair >> 8;
        let best_i, max_d2, den = geo_simplify_core::farthest_point(line.xs, line.ys, a, b);
        if best_i > 0 {
            let eps_sq = eps2 * den;
            if max_d2 > eps_sq {
                keep_mask = keep_mask | (1 << (best_i & 15));
                if best_i - a > 1 { st[top & 15] = a | (best_i << 8); top += 1; }
                if b - best_i > 1 { st[top & 15] = best_i | (b << 8); top += 1; }
            }
        }
    }
    var out = Polyline { n: 0, .. };
    var out_n: i64 = 0;
    for i in 0..n {
        if ((keep_mask >> i) & 1) != 0 {
            out.xs[out_n & 15] = line.xs[i & 15];
            out.ys[out_n & 15] = line.ys[i & 15];
            out_n += 1;
        }
    }
    out.n = out_n;
    return SimplifyResult { ok: true, rc: 0, kept_count: out_n, out: out };
}
