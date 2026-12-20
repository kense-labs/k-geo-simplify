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

fn simplify_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "polyline_too_short"; }
    return "negative_tolerance";
}

fn simplify(line: Polyline&, epsilon: i64) -> SimplifyResult {
    if line.n < 2 || line.n > 16 {
        return SimplifyResult { ok: false, rc: 1, .. };
    }
    if epsilon < 0 {
        return SimplifyResult { ok: false, rc: 2, .. };
    }
    var keep: bool[16] = [false; 16];
    keep[0] = true;
    keep[line.n - 1] = true;
    // Iterative DP stack over [start, end] index ranges
    var st_a: i64[32] = [0; 32];
    var st_b: i64[32] = [0; 32];
    var top:  i64     = 0;
    st_a[0] = 0;
    st_b[0] = line.n - 1;
    top = 1;
    let eps2 = epsilon * epsilon;
    while top > 0 {
        top -= 1;
        let a = st_a[top];
        let b = st_b[top];
        var best_i: i64 = -1;
        var max_d2: i64 = 0;
        var eps_sq: i64 = 0;
        for i in (a + 1)..b {
            let num, den = geo_simplify_core::perp_dist_sq_scaled(line.xs[i], line.ys[i], line.xs[a], line.ys[a], line.xs[b], line.ys[b]);
            let scaled_eps = eps2 * den;
            if best_i < 0 || num > max_d2 {
                max_d2 = num;
                eps_sq = scaled_eps;
                best_i = i;
            }
        }
        if best_i > 0 {
            if max_d2 > eps_sq {
                keep[best_i] = true;
                if top + 2 <= 32 {
                    st_a[top] = a; st_b[top] = best_i; top += 1;
                    st_a[top] = best_i; st_b[top] = b; top += 1;
                }
            }
        }
    }
    var out = Polyline { n: 0, .. };
    for i in 0..line.n {
        if keep[i] {
            out.xs[out.n] = line.xs[i];
            out.ys[out.n] = line.ys[i];
            out.n += 1;
        }
    }
    return SimplifyResult { ok: true, rc: 0, kept_count: out.n, out: out };
}
