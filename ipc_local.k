namespace ipc_local;
import std;
import net;
import os;
fn listen_local(port: i64) -> i64 {
    if port < 0 || port > 65535 { return -2; }
    return net::listen_tcp("127.0.0.1", port as i32);
}
fn local_diagnostic(rc: i64) -> const u8[:] {
    if rc == -2 { return "invalid input"; } if rc == -3 { return "bad frame"; } if rc < 0 { return "transport closed"; } return "ok";
}
fn check_header(h: const u8[:], seq: i64) -> i64 {
    if h.len != 4 || seq < 0 || seq > 255 || h[0] != seq { return -3; }
    let n = (h[1] as i64) * 65536 + (h[2] as i64) * 256 + h[3];
    if n > 1048576 { return -3; } return n;
}
fn disconnect(fd: i64&) -> i64 {
    if fd > 0 { net::close(fd); } fd = 0; return -1;
}
fn send_frame(fd: i64&, seq: i64, data: const u8[:]) -> i64 {
    let n = data.len;
    if fd <= 0 || seq < 0 || seq > 255 || n > 1048576 { return -2; }
    var h: u8[4] = [seq as u8, (n >> 16) as u8, ((n >> 8) & 255) as u8, (n & 255) as u8];
    if !net::set_timeout(fd, 3000, 3000) || !net::write_all(fd, h[..]) || (n > 0 && !net::write_all(fd, data)) { return disconnect(fd); }
    return n;
}
fn exact(fd: i64, n: i64, out: u8[>..]&, start: i64) -> bool {
    while out.len < n {
        if clock_ns() - start >= 3000000000 || net::read(fd, out, n - out.len) <= 0 { return false; }
    } return true;
}
fn receive(fd: i64&, seq: i64, out: u8[>..]&) -> i64 {
    if fd <= 0 || seq < 0 || seq > 255 { return -2; }
    let start = clock_ns(); var h = str("");
    if !net::set_timeout(fd, 3000, 3000) || !exact(fd, 4, h, start) { return disconnect(fd); }
    let n = check_header(h, seq);
    if n < 0 { disconnect(fd); return -3; }
    var data = str(""); if !exact(fd, n, data, start) { return disconnect(fd); }
    out.append(data); return n;
}
