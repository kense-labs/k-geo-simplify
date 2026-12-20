import std;
import geo_simplify from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let mids: const i64[4] = [0, 2, 5, 8];
    let epss: const i64[4] = [-1, 0, 2, 5];
    for mi in 0..4 {
        for ei in 0..4 {
            var line = geo_simplify::Polyline { n: 3, .. };
            line.xs[0] = 0; line.ys[0] = 0;
            line.xs[1] = 5; line.ys[1] = mids[mi];
            line.xs[2] = 10; line.ys[2] = 0;
            let exp = epss[ei] >= 0;
            let r = geo_simplify::simplify(line, epss[ei]);
            let want_kept = if mids[mi] > epss[ei] { 3 } else { 2 };
            let post = if exp {
                r.rc == 0 && r.kept_count == want_kept && r.out.xs[0] == 0 && r.out.xs[r.kept_count - 1] == 10
            } else {
                r.rc == 2 && r.kept_count == 0
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
