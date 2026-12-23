# surge-rules

个人维护的 Surge 规则集。仓库初始内容来自本机 Surge 已成功缓存的 7 份机场规则，现已按用途合并并加入个人自定义规则，由本仓库独立维护，不再依赖原机场地址。

## 规则集

| 文件 | 策略用途 | 当前有效规则数 | 原始来源 |
| --- | --- | ---: | --- |
| `Custom_Direct.list` | 强制 Direct（个人域名及 Typeless） | 5 | 个人维护 |
| `Custom_US.list` | 美国节点（JavDB，需在 Surge 配置中绑定美国策略或节点） | 1 | 个人维护 |
| `Custom_JP.list` | 强制日本（FANZA 与相关服务） | 14 | 个人维护 |
| `Extra_CN_3.list` | Direct | 13 | `nexitallyy/ProxyRules` |
| `Extra_Crypto.list` | Proxies | 264 | `nexitallyy/ProxyRules` |
| `Extra_AI.list` | AI（含 Codex、OpenRouter、Meta Muse、Cursor / Grok Bot） | 65 | `nexitallyy/ProxyRules`、个人维护 |
| `Extra_Proxies.list` | Proxies（含 Disney+、Modal） | 17 | `nexitallyy/ProxyRules`、`naiixi.com` |
| `Extra_CN.list` | Direct（腾讯补充及中国列表） | 3951 | `naiixi.com`、`blackmatrix7` |

初始快照完整保留缓存内容和文件内注释。原始来源的版权与许可归各自维护者；本仓库没有替原作者追加许可声明。

## 合并说明

- `DisneyPlus.list` 已合入 `Extra_Proxies.list`。
- `Extra_CN_2.list` 已合入 `Extra_CN.list`。
- 原配置中的 9 条强制直连规则已迁入 `Custom_Direct.list`，Codex 和 OpenRouter 规则已迁入 `Extra_AI.list`。
- 合并及维护过程中只删除同一文件内完全相同的规则，保留首次出现的位置；不同策略文件之间的重复项仍保留，用于维持原有优先级和兜底行为。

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

校验内容包括文件完整性、有效规则数量、文件内重复规则、规则类型、字段格式，以及禁止在远程规则集中使用 `FINAL`/`MATCH`。
