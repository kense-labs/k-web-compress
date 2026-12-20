namespace web_compress_core;
import std;

fn is_compressible_mime(mime: const u8[:]) -> bool {
    if mime.len >= 5 && mime[..5] == "text/" { return true; }
    if mime == "application/json" || mime == "application/javascript" || mime == "application/xml" || mime == "image/svg+xml" {
        return true;
    }
    return false;
}

// Parse quality 0..1000 for a token in Accept-Encoding; returns -1 if absent.
fn parse_q(hdr: const u8[:], token: const u8[:]) -> i64 {
    var start: i64 = 0;
    for i in 0..hdr.len + 1 {
        if i == hdr.len || hdr[i] == 44 {
            var l = start;
            var r = i;
            while l < r && hdr[l] == 32 { l += 1; }
            while r > l && hdr[r - 1] == 32 { r -= 1; }
            var semi = r;
            for j in l..r { if hdr[j] == 59 { semi = j; break; } }
            var tl = l;
            var tr = semi;
            while tr > tl && hdr[tr - 1] == 32 { tr -= 1; }
            if hdr[tl..tr] == token {
                if semi == r { return 1000; }
                // Look for q=0 or q=0.x or q=1
                var p = semi + 1;
                while p < r && hdr[p] == 32 { p += 1; }
                if p + 2 <= r && hdr[p] == 113 && hdr[p + 1] == 61 {
                    let qv = hdr[p + 2..r];
                    if qv.len == 0 { return 1000; }
                    if qv[0] == 49 { return 1000; }
                    if qv[0] == 48 {
                        if qv.len == 1 { return 0; }
                        if qv.len >= 3 && qv[1] == 46 {
                            let d1 = if qv[2] >= 48 && qv[2] <= 57 { (qv[2] - 48) as i64 } else { 0 };
                            let d2 = if qv.len >= 4 && qv[3] >= 48 && qv[3] <= 57 { (qv[3] - 48) as i64 } else { 0 };
                            return d1 * 100 + d2 * 10;
                        }
                        return 0;
                    }
                }
                return 1000;
            }
            start = i + 1;
        }
    }
    return -1;
}
