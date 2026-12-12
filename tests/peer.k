import std;
import ipc_local from "..";
import net;
fn main() {
    let l = ipc_local::listen_local(0); assert(l > 0); defer net::close(l);
    print(net::local_port(l));
    var fd = net::accept(l, 5000); assert(fd > 0);
    for i in 3 { var data = str(""); let n = ipc_local::receive(fd, i, data); assert(n >= 0 && ipc_local::send_frame(fd, i, data) == n); }
    assert(net::write_all(fd, "\x03\x00")); ipc_local::disconnect(fd);
}
