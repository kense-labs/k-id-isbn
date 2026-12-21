namespace id_isbn;
import std;
import .internal.id_isbn_core;

struct IsbnInfo {
    kind: i64 = 0,
}

inline fn isbn_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed isbn length or character"; }
    return "isbn checksum mismatch";
}

inline fn valid_isbn(raw: const u8[:], info: IsbnInfo&) -> i64 {
    info = IsbnInfo { .. };
    var digits: i64[16] = [0; 16];
    var dlen:   i64     = 0;
    if !id_isbn_core::extract_isbn(raw, digits, dlen) {
        return 1;
    }
    if dlen == 10 {
        if !id_isbn_core::check_isbn10(digits) { return 2; }
        info = IsbnInfo { kind: 10 };
        return 0;
    }
    if dlen == 13 {
        if !id_isbn_core::check_isbn13(digits) { return 2; }
        info = IsbnInfo { kind: 13 };
        return 0;
    }
    return 1;
}
