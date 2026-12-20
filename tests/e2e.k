import std;
import web_compress from "..";

fn main() {
    // 01: negotiate br over gzip by q-weight, skip incompressible image/png
    let r1 = web_compress::encode_body("gzip;q=0.5, br;q=0.9", "application/json", 1024, 256);
    assert(r1.ok && r1.compressed && r1.encoding == 2 && r1.vary_accept_encoding);
    let r2 = web_compress::encode_body("br, gzip", "image/png", 4096, 256);
    assert(r2.ok && !r2.compressed && r2.encoding == 0);

    // 02: diagnostics for identity;q=0 with no supported codec, and negative body_len
    let e1 = web_compress::encode_body("identity;q=0", "text/html", 1024, 256);
    assert(!e1.ok && e1.rc == 2 && web_compress::compress_diagnostic(e1.rc) == "not_acceptable_encoding");
    let e2 = web_compress::encode_body("gzip", "text/plain", -1, 256);
    assert(!e2.ok && e2.rc == 1 && web_compress::compress_diagnostic(e2.rc) == "invalid_body_or_threshold");

    // 03: exact min_bytes boundary compresses
    let r3 = web_compress::encode_body("zstd", "text/html", 256, 256);
    assert(r3.ok && r3.compressed && r3.encoding == 3);
    // diagnostic coverage
    assert(web_compress::compress_diagnostic(0) == "ok");
    assert(web_compress::compress_diagnostic(1) == "invalid_body_or_threshold");
    assert(web_compress::compress_diagnostic(2) == "not_acceptable_encoding");
    assert(web_compress::compress_diagnostic(99) == "unknown_compress_error");
    assert(web_compress::compress_diagnostic(-1) == "unknown_compress_error");
    // edge coverage
    let e3 = web_compress::encode_body("gzip, identity;q=0", "image/png", 1024, 256);
    assert(!e3.ok && e3.rc == 2);
    let r4 = web_compress::encode_body("gzip;q=0x, br;foo=1", "text/html", 1024, 256);
    assert(r4.ok && r4.compressed && r4.encoding == 2);
    print("E2E OK");
}
