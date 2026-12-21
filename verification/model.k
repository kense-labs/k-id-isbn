import std;
import id_isbn from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var k: i64 = 0;
    for i in 0..16 {
        var s: const u8[:] = "";
        var want = true;
        var exp_kind: i64 = 10;
        if i == 0 { s = "0-306-40615-2"; exp_kind = 10; }
        else if i == 1 { s = "0-8044-2957-X"; exp_kind = 10; }
        else if i == 2 { s = "0451450523"; exp_kind = 10; }
        else if i == 3 { s = "0-19-852663-6"; exp_kind = 10; }
        else if i == 4 { s = "978-0-306-40615-7"; exp_kind = 13; }
        else if i == 5 { s = "9780140449136"; exp_kind = 13; }
        else if i == 6 { s = "979-10-90636-07-1"; exp_kind = 13; }
        else if i == 7 { s = "978 0 13 110362 7"; exp_kind = 13; }
        else if i == 8 { s = "0-306-40615-3"; want = false; }
        else if i == 9 { s = "0-8044-2957-9"; want = false; }
        else if i == 10 { s = "978-0-306-40615-0"; want = false; }
        else if i == 11 { s = "977-0-306-40615-0"; want = false; }
        else if i == 12 { s = "123456789"; want = false; }
        else if i == 13 { s = "97801404491361"; want = false; }
        else if i == 14 { s = "0-8044-X957-0"; want = false; }
        else { s = ""; want = false; }

        var info = id_isbn::IsbnInfo { .. };
        let rc = id_isbn::valid_isbn(s, info);
        var ok = true;
        if want {
            if rc != 0 || info.kind != exp_kind { ok = false; }
        } else {
            if rc == 0 || info.kind != 0 { ok = false; }
        }
        law(k, want, rc == 0, ok);
        k += 1;
    }
    var i13: u8[>..] = [];
    let crc = id_isbn::isbn10_to_isbn13("0-306-40615-2", i13);
    let post_c = crc == 0 && id_isbn::is_valid_isbn(i13[..])
        && id_isbn::isbn10_check_digit("0-8044-2957") == 88
        && id_isbn::isbn13_check_digit("978-0-306-40615") == 55;
    law(k, true, crc == 0, post_c);
}
