import std;
import ipc_local from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for high in 18 { for lo in 3 { for seq in 3 { for size in 5 {
        var raw: u8[4] = [1, high as u8, 0, lo as u8];
        let n = ipc_local::check_header(raw[0..size], seq);
        let want = size == 4 && seq == 1 && (high < 16 || (high == 16 && lo == 0));
        law(k, want, n >= 0, raw[0] == 1 && raw[1] == high && raw[2] == 0 && raw[3] == lo && (if want { n == high * 65536 + lo } else { n == -3 })); k += 1;
    } } } }
}
