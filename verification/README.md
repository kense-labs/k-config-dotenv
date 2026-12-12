# 有限域契约验证

- 实现提交 `28b76281191d1350e53d5845f178bf29e1e94dd8`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为dotenv 赋值、export、单双引号和注释，不展开变量。最多 128 项，保留行号和层号，整层提交，不解码反斜线转义。 新增单文件整份替换，读取上限 65536 字节，拒绝 NUL，失败保留旧配置。
- [独立判据及枚举](model.k) 生成 192 个观察值，期望为真的有 88 个，为假的有 104 个。
- 输入边界为8 个键的所有二元组合，同层重复诊断及跨层回滚。 追加 128 项，枚举五个键的存在组合、重复项和 NUL，验证删除已消失键和失败保持。文件边界另用端到端测试，不覆盖任意 I/O 故障和并发写。
- 契约文件 SHA-256 为 `cd23735def4e6139b5335b0de5b3f0209f039be395df1be1cb086bdf9c831b5a`。

## 结果

```text
states: 383 generated, 192 distinct, 0 left on queue, depth 2
actions (times enabled): Done=191 Evaluate=191
VERDICT: PASS
states: 385 generated, 193 distinct, 0 left on queue, depth 2
actions (times enabled): Done=192 Evaluate=192
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if contains(text, 0) { return 3; }` 改为 `if false { return 3; }` 后，第 96 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
