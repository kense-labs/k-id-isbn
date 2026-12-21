import std;
import id_isbn from "..";

fn main() {
    var info = id_isbn::IsbnInfo { .. };
    // 01: valid ISBN-10 with X and valid ISBN-13
    assert(id_isbn::valid_isbn("0-8044-2957-X", info) == 0 && info.kind == 10);
    assert(id_isbn::is_valid_isbn("0-8044-2957-X"));
    assert(id_isbn::valid_isbn("978-0-306-40615-7", info) == 0 && info.kind == 13);

    // 02: bad checksum diagnostic
    let rc_chk = id_isbn::valid_isbn("978-0-306-40615-8", info);
    assert(rc_chk == 2 && info.kind == 0 && id_isbn::isbn_diagnostic(rc_chk) == "isbn checksum mismatch");
    assert(!id_isbn::is_valid_isbn("978-0-306-40615-8"));

    // 03: bad length rejected
    let rc_len = id_isbn::valid_isbn("12345", info);
    assert(rc_len == 1 && id_isbn::isbn_diagnostic(rc_len) == "malformed isbn length or character");

    // 04: illegal character rejected & ok diagnostic
    assert(id_isbn::valid_isbn("0-8044-2957-Q", info) == 1);
    assert(id_isbn::isbn_diagnostic(0) == "ok");

    // 05: check digits, normalize_isbn, isbn10_to_isbn13
    assert(id_isbn::isbn10_check_digit("0-8044-2957") == 88); // 'X'
    assert(id_isbn::isbn10_check_digit("0-306-40615") == 50); // '2'
    assert(id_isbn::isbn13_check_digit("978-0-306-40615") == 55); // '7'
    var norm: u8[>..] = [];
    assert(id_isbn::normalize_isbn("0-8044-2957-x", norm) == 0 && norm[..] == "080442957X");
    var i13: u8[>..] = [];
    assert(id_isbn::isbn10_to_isbn13("0-306-40615-2", i13) == 0 && i13[..] == "9780306406157");
    assert(id_isbn::is_valid_isbn(i13[..]));

    print("E2E OK");
}
