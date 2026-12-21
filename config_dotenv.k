namespace config_dotenv;

import std;
import os;

struct Entry { key: u8[..127] = "", value: u8[..255] = "", layer: i64 = 0, line: i64 = 0 }
struct Config { items: Entry[128] = [Entry { .. }; 128], n: i64 = 0, last: i64 = -1 }
struct Error { line: i64 = 0, key: u8[..127] = "" }

inline fn reset(cfg: Config&) {
    cfg.n = 0;
    cfg.last = -1;
}

inline fn count(cfg: Config&) -> i64 { return cfg.n; }

inline fn dotenv_diagnostic(err: Error&) -> u8[>..] { return str("line ", err.line, " key ", err.key); }

inline fn find_key(cfg: Config&, name: const u8[:]) -> i64 {
    for i in cfg.n {
        if cfg.items[i & 127].key[..] == name { return i; }
    }
    return -1;
}

inline fn has(cfg: Config&, name: const u8[:]) -> bool { return find_key(cfg, name) >= 0; }

inline fn lookup(cfg: Config&, name: const u8[:]) -> const u8[:] {
    let i = find_key(cfg, name);
    if i < 0 { return ""; }
    return cfg.items[i & 127].value[..];
}

inline fn lookup_or(cfg: Config&, name: const u8[:], fallback: const u8[:]) -> const u8[:] {
    let i = find_key(cfg, name);
    if i < 0 { return fallback; }
    return cfg.items[i & 127].value[..];
}

inline fn lookup_i64(cfg: Config&, name: const u8[:], fallback: i64) -> i64 {
    let i = find_key(cfg, name);
    if i < 0 { return fallback; }
    let v = cfg.items[i & 127].value[..];
    if v.len == 0 { return fallback; }
    var neg = false;
    var p = 0;
    if v[0] == '-' {
        neg = true;
        p = 1;
        if p == v.len { return fallback; }
    }
    var acc: i64 = 0;
    while p < v.len {
        let ch = v[p];
        if ch < '0' || ch > '9' { return fallback; }
        acc = acc * 10 + (ch - '0');
        p += 1;
    }
    return if neg { -acc } else { acc };
}

inline fn valid_name(s: const u8[:]) -> bool {
    if s.len == 0 || s.len > 127 { return false; }
    for j in s.len {
        let c = s[j];
        if j == 0 && c >= '0' && c <= '9' { return false; }
        if !((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9') || c == '_') { return false; }
    }
    return true;
}

inline fn trim_ws(s: const u8[:]) -> const u8[:] {
    var a = 0;
    var b = s.len;
    while a < b && (s[a] == ' ' || s[a] == '\t' || s[a] == '\r') { a += 1; }
    while b > a && (s[b - 1] == ' ' || s[b - 1] == '\t' || s[b - 1] == '\r') { b -= 1; }
    return s[a..b];
}

inline fn strip(s: const u8[:]) -> const u8[:] {
    var quote: u8 = 0;
    for i in s.len {
        let c = s[i];
        if quote != 0 {
            if c == quote { quote = 0; }
        } else if c == 34 || c == 39 {
            quote = c;
        } else if c == 35 {
            return trim_ws(s[..i]);
        }
    }
    return trim_ws(s);
}

fn parse_staged(cfg: Config&, text: const u8[:], layer: i64, replace_mode: bool, err: Error&) -> bool {
    err.line = 0;
    err.key = "";
    if !replace_mode && layer <= cfg.last { return false; }
    let empty_s = text[0..0];
    var s_id: i64[128] = [0; 128];
    var s_line: i64[128] = [0; 128];
    var s_k: const u8[:][128] = [empty_s; 128];
    var s_v: const u8[:][128] = [empty_s; 128];
    var sn = 0;
    var cur_n = if replace_mode { 0 } else { cfg.n };

    var pos = 0;
    let tn = text.len;
    while pos <= tn {
        var end = pos;
        while end < tn && text[end] != '\n' { end += 1; }
        let row = text[pos..end];
        err.line += 1;
        err.key = "";
        var line = strip(row);
        if line.len > 0 {
            if line.len >= 7 && line[0] == 'e' && line[1] == 'x' && line[2] == 'p' && line[3] == 'o' && line[4] == 'r' && line[5] == 't' && line[6] == ' ' {
                line = trim_ws(line[7..]);
                if line.len == 0 { return false; }
            }
            var eq = -1;
            for q in line.len {
                if line[q] == '=' { eq = q; break; }
            }
            if eq < 0 { return false; }
            let name = trim_ws(line[..eq]);
            let raw = trim_ws(line[(eq + 1)..]);
            if !valid_name(name) { return false; }
            err.key = name;
            var value = raw;
            if raw.len > 0 && (raw[0] == 34 || raw[0] == 39) {
                if raw.len < 2 || raw[raw.len - 1] != raw[0] { return false; }
                value = raw[1..raw.len - 1];
                for q in value.len {
                    if value[q] == raw[0] { return false; }
                }
            }
            if value.len > 255 { return false; }
            for j in sn {
                if s_k[j & 127] == name { return false; }
            }
            var id = if replace_mode { -1 } else { find_key(cfg, name) };
            if id < 0 {
                if cur_n == 128 { return false; }
                id = cur_n;
                cur_n += 1;
            }
            let sj = sn & 127;
            s_id[sj] = id;
            s_line[sj] = err.line;
            s_k[sj] = name;
            s_v[sj] = value;
            sn += 1;
        }
        if end == tn { break; }
        pos = end + 1;
    }
    for j in sn {
        let jj = j & 127;
        let id = s_id[jj] & 127;
        cfg.items[id] = Entry { s_k[jj], s_v[jj], layer, s_line[jj] };
    }
    cfg.n = cur_n;
    cfg.last = layer;
    err.line = 0;
    err.key = "";
    return true;
}

inline fn read_env(cfg: Config&, text: const u8[:], layer: i64, err: Error&) -> bool {
    return parse_staged(cfg, text, layer, false, err);
}

// Reload one complete file. A successful reload drops keys removed by the writer.
fn replace_env(cfg: Config&, text: const u8[:], err: Error&) -> i64 {
    err.line = 0;
    err.key = "";
    if text.len > 65536 { return 2; }
    for i in text.len {
        if text[i] == 0 { return 3; }
    }
    if !parse_staged(cfg, text, 0, true, err) { return 3; }
    return 0;
}

fn load_env(path: const u8[:], cfg: Config&, err: Error&) -> i64 {
    err.line = 0;
    err.key = "";
    if path.len == 0 || contains(path, 0) { return 1; }
    var data = str("");
    var failed = false;
    let opened = with_read_file(path) {
        while data.len <= 65536 {
            let count = it(data, 65537 - data.len);
            if count < 0 { failed = true; break; }
            if count == 0 { break; }
        }
    };
    if !opened || failed { return 1; }
    return replace_env(cfg, data, err);
}
