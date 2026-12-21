namespace id_isbn_core;
import std;

inline fn extract_isbn(raw: const u8[:], digits: u8[16]&, len_out: i64&) -> bool {
    len_out = 0;
    let n = raw.len;
    for i in 0..n {
        let b = raw[i];
        if b == 45 || b == 32 { continue; }
        if len_out >= 14 { return false; }
        if b >= 48 && b <= 57 {
            digits[len_out & 15] = b - 48;
            len_out += 1;
        } else if (b == 88 || b == 120) && len_out == 9 {
            digits[len_out & 15] = 10;
            len_out += 1;
        } else {
            return false;
        }
    }
    return true;
}

inline fn check_isbn10(d: const u8[16]&) -> bool {
    var sum: i64 = 0;
    for i in 0..10 {
        sum += (10 - i) * (d[i] as i64);
    }
    return (sum % 11) == 0;
}

inline fn check_isbn13(d: const u8[16]&) -> bool {
    if d[0] != 9 || d[1] != 7 || (d[2] != 8 && d[2] != 9) { return false; }
    var sum: i64 = 0;
    for i in 0..13 {
        let v = d[i] as i64;
        if v > 9 { return false; }
        sum += if (i & 1) == 0 { v } else { 3 * v };
    }
    return (sum % 10) == 0;
}
