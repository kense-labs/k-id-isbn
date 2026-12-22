# 有限域契约验证

- 实现提交 `f9716ebc4941935d13266a1f6aa4b2d91ca65ccc`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为ISBN-10 与 ISBN-13 国际标准书号校验器，支持连字符与空格分隔、ISBN-10 末尾 X 校验位及 978/979 前缀规则。
- [独立判据及枚举](model.k) 生成 17 个观察值，期望为真的有 9 个，为假的有 8 个。
- 输入边界为覆盖合法与篡改校验位的 ISBN-10（含末尾 X）与 ISBN-13（含 978/979 及非法前缀）样本，核对精确校验结果。
- 契约文件 SHA-256 为 `459c2c20b403ef029d9c530d03d92e94a4c8b8ba4033b596715cb6b10f7eb277`。

## 结果

```text
states: 33 generated, 17 distinct, 0 left on queue, depth 2
actions (times enabled): Done=16 Evaluate=16
VERDICT: PASS
states: 35 generated, 18 distinct, 0 left on queue, depth 2
actions (times enabled): Done=17 Evaluate=17
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    if dlen == 13` 改为 `    if dlen == 12` 后，第 4 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
