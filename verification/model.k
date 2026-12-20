import std;
import web_compress from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let aes = ["gzip", "br, gzip;q=0.5", "identity;q=0", ""];
    let mimes = ["text/html", "image/png"];
    let lens = [-1, 100, 256, 512];
    for ai in 4 {
        for mi in 2 {
            for li in 4 {
                let r = web_compress::encode_body(aes[ai], mimes[mi], lens[li], 256);
                let exp = lens[li] >= 0 && ai != 2;
                let want_comp = exp && mi == 0 && lens[li] >= 256 && ai < 2;
                let post = if exp {
                    r.rc == 0 && r.compressed == want_comp && (if want_comp { r.encoding > 0 } else { r.encoding == 0 })
                } else {
                    r.rc != 0 && !r.compressed
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
