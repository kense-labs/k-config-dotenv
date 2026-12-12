# k-config-dotenv

K0203 · 环境文件解析 · **实验性实现** · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

dotenv 赋值、export、单双引号和注释，不展开变量。最多 128 项，保留行号和层号，整层提交，不解码反斜线转义。 新增单文件整份替换，读取上限 65536 字节，拒绝 NUL，失败保留旧配置。

## 使用与验证

在消费项目运行 `k add kense-labs/k-config-dotenv` 和 `k lock`，然后在源码中使用 `import config_dotenv;`。

[实现](config_dotenv.k) · [端到端示例](tests/e2e.k) · [验证记录与反例](verification/README.md)

~~~sh
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
~~~

8 个键的所有二元组合，同层重复诊断及跨层回滚。 追加 128 项，枚举五个键的存在组合、重复项和 NUL，验证删除已消失键和失败保持。文件边界另用端到端测试，不覆盖任意 I/O 故障和并发写。

[设计](DESIGN.md)、[接口草案](API.md)和[验收规划](ACCEPTANCE.md)保留立项时的约定。已验证边界以当前证据为准。
