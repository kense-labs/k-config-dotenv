import std;
import config_dotenv from "..";

fn main() {
    var c = config_dotenv::Config { .. }; var e = config_dotenv::Error { .. };
    assert(config_dotenv::read_env(c, "", 0, e) && config_dotenv::read_env(c, "export x=42 # note\n", 1, e));
    let j = config_dotenv::find_key(c, "x"); assert(j >= 0 && c.items[j].value[..] == "42");
    assert(config_dotenv::read_env(c, "a=\"old\"", 2, e));
    assert(!config_dotenv::read_env(c, "a=1\na=2", 3, e) && e.line == 2 && e.key[..] == "a");
    assert(c.items[1].value[..] == "old" && config_dotenv::read_env(c, "a='new'", 3, e));
    assert(c.items[1].layer == 3 && c.items[1].value[..] == "new");
    print("E2E OK");
}
