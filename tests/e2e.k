import std;
import id_isbn from "..";

fn main() {
    var info = id_isbn::IsbnInfo { .. };
    // 01: valid ISBN-10 with X and valid ISBN-13
    assert(id_isbn::valid_isbn("0-8044-2957-X", info) == 0 && info.kind == 10);
    assert(id_isbn::valid_isbn("978-0-306-40615-7", info) == 0 && info.kind == 13);

    // 02: bad checksum diagnostic
    let rc_chk = id_isbn::valid_isbn("978-0-306-40615-8", info);
    assert(rc_chk == 2 && info.kind == 0 && id_isbn::isbn_diagnostic(rc_chk) == "isbn checksum mismatch");

    // 03: bad length rejected
    let rc_len = id_isbn::valid_isbn("12345", info);
    assert(rc_len == 1 && id_isbn::isbn_diagnostic(rc_len) == "malformed isbn length or character");

    // 04: illegal character rejected by extract_isbn & ok diagnostic
    assert(id_isbn::valid_isbn("0-8044-2957-Q", info) == 1);
    assert(id_isbn::isbn_diagnostic(0) == "ok");
    print("E2E OK");
}
