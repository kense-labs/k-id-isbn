# 书号校验接口草案

建议导入名为 `id_isbn`。以下为讨论用伪签名，未承诺 K ABI。

```text
valid_isbn(raw: const u8[:], info: IsbnInfo&) -> i64
is_valid_isbn(raw: const u8[:]) -> bool
isbn10_check_digit(first9: const u8[:]) -> u8
isbn13_check_digit(first12: const u8[:]) -> u8
normalize_isbn(raw: const u8[:], out: u8[>..]&) -> i64
isbn10_to_isbn13(raw: const u8[:], out: u8[>..]&) -> i64
isbn_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 标识参数与数据源，首个夹具使用「为书号校验构造最小有效标识参数与数据源，调用 valid_isbn。对照组覆盖固定输入和两种数据长度」 |
| 成功 | 返回标识或采样结果，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。熵源或输入不足时不返回伪造结果 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
