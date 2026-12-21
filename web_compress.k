namespace web_compress;
import std;
import .internal.web_compress_core;

// Encoding IDs: 0=identity, 1=gzip, 2=br, 3=zstd
struct CompressPlan {
    ok:                   bool = false,
    rc:                   i64  = 0,
    encoding:             i64  = 0,
    compressed:           bool = false,
    vary_accept_encoding: bool = false,
}

inline fn compress_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_body_or_threshold"; }
    if rc == 2 { return "not_acceptable_encoding"; }
    return "unknown_compress_error";
}

inline fn encode_body(
    accept_encoding: const u8[:],
    content_type:    const u8[:],
    body_len:        i64,
    min_bytes:       i64,
) -> CompressPlan {
    if body_len < 0 || min_bytes < 0 {
        return CompressPlan { ok: false, rc: 1, .. };
    }
    let q_zstd = web_compress_core::parse_q(accept_encoding, "zstd");
    let q_br = web_compress_core::parse_q(accept_encoding, "br");
    let q_gzip = web_compress_core::parse_q(accept_encoding, "gzip");
    let q_id = web_compress_core::parse_q(accept_encoding, "identity");

    var best_enc: i64 = 0;
    var best_q:   i64 = if q_id >= 0 { q_id } else { 1 };
    if q_gzip > best_q { best_q = q_gzip; best_enc = 1; }
    if q_br > best_q { best_q = q_br; best_enc = 2; }
    if q_zstd > best_q { best_q = q_zstd; best_enc = 3; }

    if best_enc == 0 && q_id == 0 {
        return CompressPlan { ok: false, rc: 2, .. };
    }
    if !web_compress_core::is_compressible_mime(content_type) || body_len < min_bytes || best_enc == 0 {
        if q_id == 0 {
            return CompressPlan { ok: false, rc: 2, .. };
        }
        return CompressPlan { ok: true, rc: 0, encoding: 0, compressed: false, vary_accept_encoding: true };
    }
    return CompressPlan { ok: true, rc: 0, encoding: best_enc, compressed: true, vary_accept_encoding: true };
}
