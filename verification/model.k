import std;
import config_dotenv from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var c = config_dotenv::Config { .. };
    var e = config_dotenv::Error { .. };
    for i in 64 {
        config_dotenv::reset(c);
        assert(config_dotenv::read_env(c, "k0=12", 0, e));
        let text = str("k", i / 8, "=1\nk", i % 8, "=2");
        let ok = config_dotenv::read_env(c, text, 1, e);
        let k = str("k", i % 8);
        let id = config_dotenv::find_key(c, k);
        law(
            i,
            i / 8 != i % 8,
            ok,
            if ok {
                id >= 0
                    && config_dotenv::has(c, k)
                    && config_dotenv::lookup_i64(c, k, 0) == 2
                    && c.items[id].value[..] == "2"
                    && c.items[id].line == 2
                    && c.items[id].layer == 1
            } else {
                c.last == 0
                    && config_dotenv::count(c) == 1
                    && config_dotenv::lookup_or(c, "k0", "") == "12"
                    && e.line == 2
                    && e.key[..] == k[..]
            },
        );
    }
    for i in 128 {
        config_dotenv::reset(c);
        assert(config_dotenv::read_env(c, "old=prior", 0, e));
        var text = str("");
        for j in 5 { if (i & (1 << j)) != 0 { format(text, "k", j, "=", j, "\n"); } }
        if i >= 64 { text.append("bad=1\nbad=2\n"); }
        else if i >= 32 { text.append("#\0"); }
        let ok = config_dotenv::replace_env(c, text, e) == 0;
        var post = config_dotenv::lookup(c, "old") == (if i < 32 { "" } else { "prior" });
        var count = 0;
        for j in 5 {
            let want = i < 32 && (i & (1 << j)) != 0;
            if want { count += 1; }
            let value = config_dotenv::lookup(c, str("k", j));
            if (want && value != str(j)) || (!want && value.len > 0) { post = false; }
        }
        law(64 + i, i < 32, ok, post && config_dotenv::count(c) == (if i < 32 { count } else { 1 }));
    }
}
