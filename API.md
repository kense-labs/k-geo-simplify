# 边界简化接口草案

建议导入名为 `geo_simplify`。以下为讨论用伪签名，未承诺 K ABI。

```text
simplify(input, options) -> Result
simplify_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 空间数据和参考系，首个夹具使用「为边界简化构造最小有效空间数据和参考系，调用 simplify。对照组覆盖赤道、极区和跨日界线样本」 |
| 成功 | 返回地理结果及单位，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。非法坐标不得作为有效定位 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
