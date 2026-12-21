import os;
import std;
import config_dotenv from "..";

fn main() {
    var c = config_dotenv::Config { .. };
    var e = config_dotenv::Error { .. };
    assert(config_dotenv::count(c) == 0 && !config_dotenv::has(c, "x"));
    assert(config_dotenv::lookup_or(c, "x", "0") == "0" && config_dotenv::lookup_i64(c, "x", -1) == -1);

    assert(config_dotenv::read_env(c, "", 0, e) && config_dotenv::read_env(c, "export x=42 # note\n", 1, e));
    let j = config_dotenv::find_key(c, "x");
    assert(j >= 0 && c.items[j].value[..] == "42");
    assert(config_dotenv::has(c, "x") && config_dotenv::lookup_or(c, "x", "0") == "42" && config_dotenv::lookup_i64(c, "x", 0) == 42);
    assert(config_dotenv::read_env(c, "a=\"old\"", 2, e));
    assert(!config_dotenv::read_env(c, "a=1\na=2", 3, e) && e.line == 2 && e.key[..] == "a");
    assert(c.items[1].value[..] == "old" && config_dotenv::read_env(c, "a='new'", 3, e));
    assert(c.items[1].layer == 3 && c.items[1].value[..] == "new");
    assert(config_dotenv::count(c) == 2);

    var tmp = str("");
    assert(temp_dir(tmp));
    let path = str(tmp, "/dotenv-", clock_ns());
    assert(config_dotenv::load_env(path, c, e) == 1 && c.last == 3);
    assert(write_file_atomic(path, "FLANNEL_SUBNET=10.42.0.1/24\r\nFLANNEL_IPV6_SUBNET='fd00::1/64'\r\n"));
    defer delete_file(path);
    assert(config_dotenv::load_env(path, c, e) == 0 && c.n == 2 && config_dotenv::lookup(c, "x") == "");
    assert(config_dotenv::lookup(c, "FLANNEL_IPV6_SUBNET") == "fd00::1/64");
    assert(write_file_atomic(path, "X=1\nX=2") && config_dotenv::load_env(path, c, e) == 3);
    assert(config_dotenv::dotenv_diagnostic(e) == "line 2 key X" && c.n == 2);
    var data = str("Y=2\n#");
    while data.len < 65536 { data.push(65); }
    assert(write_file_atomic(path, data) && config_dotenv::load_env(path, c, e) == 0 && c.n == 1);
    data.push(66);
    assert(write_file_atomic(path, data) && config_dotenv::load_env(path, c, e) == 2 && config_dotenv::lookup(c, "Y") == "2");
    assert(write_file_atomic(path, "") && config_dotenv::load_env(path, c, e) == 0 && c.n == 0);

    config_dotenv::reset(c);
    assert(config_dotenv::count(c) == 0);
    print("E2E OK");
}
