# surge-rules

个人维护的 Surge 规则集。仓库初始内容来自本机 Surge 已成功缓存的 7 份机场规则，后续由本仓库独立维护，不再依赖原机场地址。

## 规则集

| 文件 | 策略用途 | 初始有效规则数 | 原始来源 |
| --- | --- | ---: | --- |
| `Extra_CN_3.list` | Direct | 14 | `nexitallyy/ProxyRules` |
| `Extra_Crypto.list` | Proxies | 271 | `nexitallyy/ProxyRules` |
| `Extra_AI.list` | AI | 67 | `nexitallyy/ProxyRules` |
| `Extra_Proxies.list` | Proxies | 8 | `nexitallyy/ProxyRules` |
| `DisneyPlus.list` | Proxies | 9 | `naiixi.com` |
| `Extra_CN.list` | Direct | 505 | `naiixi.com` |
| `Extra_CN_2.list` | Direct | 3719 | `naiixi.com` |

初始快照完整保留缓存内容和文件内注释。原始来源的版权与许可归各自维护者；本仓库没有替原作者追加许可声明。

## Surge 地址

规则文件通过以下固定格式访问：

```text
https://raw.githubusercontent.com/want7up1/surge-rules/main/rules/<文件名>
```

示例：

```ini
RULE-SET,https://raw.githubusercontent.com/want7up1/surge-rules/main/rules/Extra_AI.list,AI,"update-interval=86400"
```

## 校验

每次提交和 Pull Request 都会运行：

```bash
./scripts/validate.sh
```

校验内容包括文件完整性、有效规则数量、规则类型、字段格式，以及禁止在远程规则集中使用 `FINAL`/`MATCH`。
