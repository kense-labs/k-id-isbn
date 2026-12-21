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
    var dlen: i64 = 0;
    var sum10: i64 = 0;
    var sum13: i64 = 0;
    var d0: i64 = 0;
    var d1: i64 = 0;
    var d2: i64 = 0;
    var has_x = false;
    let n = raw.len;
    for i in 0..n {
        let b = raw[i];
        if b == 45 || b == 32 { continue; }
        if dlen >= 13 { return 1; }
        var v: i64 = 0;
        if b >= 48 && b <= 57 {
            v = (b - 48) as i64;
        } else if (b == 88 || b == 120) && dlen == 9 {
            v = 10;
            has_x = true;
        } else {
            return 1;
        }
        if dlen == 0 { d0 = v; }
        else if dlen == 1 { d1 = v; }
        else if dlen == 2 { d2 = v; }
        if dlen < 10 { sum10 += (10 - dlen) * v; }
        sum13 += if (dlen & 1) == 0 { v } else { 3 * v };
        dlen += 1;
    }
    if dlen == 10 {
        if (sum10 % 11) != 0 { return 2; }
        info = IsbnInfo { kind: 10 };
        return 0;
    }
    if dlen == 13 {
        if has_x || d0 != 9 || d1 != 7 || (d2 != 8 && d2 != 9) || (sum13 % 10) != 0 { return 2; }
        info = IsbnInfo { kind: 13 };
        return 0;
    }
    return 1;
}

inline fn is_valid_isbn(raw: const u8[:]) -> bool {
    var info = IsbnInfo { .. };
    return valid_isbn(raw, info) == 0;
}

inline fn isbn10_check_digit(first9: const u8[:]) -> u8 {
    var dlen: i64 = 0;
    var sum: i64 = 0;
    for i in 0..first9.len {
        let b = first9[i];
        if b == 45 || b == 32 { continue; }
        if b < 48 || b > 57 || dlen >= 9 { return 0; }
        sum += (10 - dlen) * ((b - 48) as i64);
        dlen += 1;
    }
    if dlen != 9 { return 0; }
    let rem = (11 - (sum % 11)) % 11;
    return if rem == 10 { 88 } else { (48 + rem) as u8 };
}

inline fn isbn13_check_digit(first12: const u8[:]) -> u8 {
    var dlen: i64 = 0;
    var sum: i64 = 0;
    for i in 0..first12.len {
        let b = first12[i];
        if b == 45 || b == 32 { continue; }
        if b < 48 || b > 57 || dlen >= 12 { return 0; }
        let v = (b - 48) as i64;
        sum += if (dlen & 1) == 0 { v } else { 3 * v };
        dlen += 1;
    }
    if dlen != 12 { return 0; }
    let rem = (10 - (sum % 10)) % 10;
    return (48 + rem) as u8;
}

inline fn normalize_isbn(raw: const u8[:], out: u8[>..]&) -> i64 {
    var digits: u8[16] = [0; 16];
    var dlen: i64 = 0;
    if !id_isbn_core::extract_isbn(raw, digits, dlen) { return 1; }
    if dlen == 10 {
        if !id_isbn_core::check_isbn10(digits) { return 2; }
    } else if dlen == 13 {
        if !id_isbn_core::check_isbn13(digits) { return 2; }
    } else {
        return 1;
    }
    for i in 0..dlen {
        let v = digits[i];
        out.push(if v == 10 { 88 } else { 48 + v });
    }
    return 0;
}

inline fn isbn10_to_isbn13(raw: const u8[:], out: u8[>..]&) -> i64 {
    var digits: u8[16] = [0; 16];
    var dlen: i64 = 0;
    if !id_isbn_core::extract_isbn(raw, digits, dlen) { return 1; }
    if dlen != 10 { return 1; }
    if !id_isbn_core::check_isbn10(digits) { return 2; }
    out.push(57); out.push(55); out.push(56); // "978"
    // 9*1 + 7*3 + 8*1 = 38
    var sum: i64 = 38;
    for i in 0..9 {
        let v = digits[i] as i64;
        out.push(48 + digits[i]);
        let idx = i + 3;
        sum += if (idx & 1) == 0 { v } else { 3 * v };
    }
    let chk = (10 - (sum % 10)) % 10;
    out.push((48 + chk) as u8);
    return 0;
}
