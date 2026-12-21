# 环境文件解析接口草案

建议导入名为 `config_dotenv`。以下为讨论用伪签名，未承诺 K ABI。

```text
reset(cfg)
count(cfg) -> i64
find_key(cfg, name) -> i64
has(cfg, name) -> bool
lookup(cfg, name) -> const u8[:]
lookup_or(cfg, name, fallback) -> const u8[:]
lookup_i64(cfg, name, fallback) -> i64
read_env(cfg, text, layer, err) -> bool
replace_env(cfg, text, err) -> i64
load_env(path, cfg, err) -> i64
dotenv_diagnostic(err) -> u8[>..]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 配置层与字段声明，首个夹具使用「为环境文件解析构造最小有效配置层与字段声明，调用 read_env。对照组覆盖默认值、空文件和显式覆盖」 |
| 成功 | 返回配置结果及来源，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。同层冲突返回键路径 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## 当前单文件接口

load_env(path, cfg, err) 从单个打开的文件读取，最多检查 65537 字节。replace_env(cfg, text, err) 接受内存内容。成功时以第 0 层整体替换，包括清除已删除的键。返回 0 表示成功，1 表示路径或读取错误，2 表示超过 65536 字节，3 表示包含 NUL 或语法错误。失败保留 cfg。lookup(cfg, name) 返回借用视图，配置变更前使用。缺失和空值均返回空串，需区分时使用 find_key。
