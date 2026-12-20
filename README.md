# k-config-dotenv

K0203 · 环境文件解析 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

dotenv 赋值、export、单双引号和注释，不展开变量。最多 128 项，保留行号和层号，整层提交，不解码反斜线转义。 新增单文件整份替换，读取上限 65536 字节，拒绝 NUL，失败保留旧配置。

## 架构与安装

公开接口与实现位于 [`config_dotenv.k`](config_dotenv.k)。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import config_dotenv;`：

```sh
k add kense-labs/k-config-dotenv --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](config_dotenv.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：8 个键的所有二元组合，同层重复诊断及跨层回滚。 追加 128 项，枚举五个键的存在组合、重复项和 NUL，验证删除已消失键和失败保持。文件边界另用端到端测试，不覆盖任意 I/O 故障和并发写。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
