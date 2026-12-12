import std;
import ipc_local from "..";
import net;
import os;
fn main() {
    let server = proc_spawn_ex("k\0run\0tests/peer.k\0\0", "", "", true, "", true, false); assert(server > 0); defer proc_close(server);
    var port = str(""); for tick in 500 { let flags = proc_poll(server, 20); if (flags & 1) != 0 { let n = proc_read_out(server, port, 80); if n > 0 && contains(port, 10) { break; } } }
    assert(port.len > 0);
    let p, ok = parse_int(trim(port)); assert(ok);
    var fd = net::connect_tcp("127.0.0.1", p as i32, 3000); assert(fd > 0);
    assert(ipc_local::local_diagnostic(ipc_local::listen_local(65536)) == "invalid input");
    var payload = str("");
    for i in 3 {
        if i == 1 { payload.append("a\0b"); }
        if i == 2 { for j in 16384 { payload.append("abcdefgh"); } }
        assert(ipc_local::send_frame(fd, i, payload) == payload.len);
        var data = str(""); assert(ipc_local::receive(fd, i, data) == payload.len && data[..] == payload[..]);
    }
    var keep = str("keep"); assert(ipc_local::receive(fd, 3, keep) == -1 && fd == 0 && keep[..] == "keep");
    assert(proc_wait(server) == 0); print("E2E OK");
}
