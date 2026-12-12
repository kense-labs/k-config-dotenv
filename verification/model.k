import std;
import config_dotenv from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    for i in 64 { var c = config_dotenv::Config { .. }; var e = config_dotenv::Error { .. };
        assert(config_dotenv::read_env(c, "k0=12", 0, e));
        let text = str("k", i / 8, "=1\nk", i % 8, "=2");
        let ok = config_dotenv::read_env(c, text, 1, e); let k = str("k", i % 8); let id = config_dotenv::find_key(c, k);
        law(i, i / 8 != i % 8, ok, if ok { id >= 0 && c.items[id].value[..] == "2" && c.items[id].line == 2 && c.items[id].layer == 1 } else { c.last == 0 && c.n == 1 && c.items[0].value[..] == "12" && e.line == 2 && e.key[..] == k[..] }); }
}
