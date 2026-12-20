import std;
import geo_simplify from "..";

fn main() {
    var line = geo_simplify::Polyline { n: 3, .. };
    line.xs[0] = 0; line.ys[0] = 0;
    line.xs[1] = 5; line.ys[1] = 2;
    line.xs[2] = 10; line.ys[2] = 0;
    let r1 = geo_simplify::simplify(line, 3);
    assert(r1.ok && r1.kept_count == 2);
    let r2 = geo_simplify::simplify(line, 1);
    assert(r2.ok && r2.kept_count == 3);

    let bad = geo_simplify::simplify(line, -1);
    assert(!bad.ok && bad.rc == 2);
    assert(geo_simplify::simplify_diagnostic(bad.rc) == "negative_tolerance");
    print("E2E OK");
}
