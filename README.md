# surge-rules

个人维护的 **Surge / Surfboard / Mihomo（`classical` / `text`）三端通用规则源**。

所有规则均通过 CI 严格校验，**仅允许 5 种三端原生通用类型**：`DOMAIN`、`DOMAIN-SUFFIX`、`DOMAIN-KEYWORD`、`IP-CIDR`、`IP-CIDR6`（所有 IP 规则强制 `no-resolve`，禁止 `PROCESS-NAME`、`IP-ASN`、`USER-AGENT`、`URL-REGEX`、`FINAL`/`MATCH` 以及跨文件重复）。

## 规则集

| 文件 | 策略用途 | 当前有效规则数 | 说明 |
| --- | --- | ---: | --- |
| `JP.list` | `JP` | 14 | FANZA / DMM 及共享登录、支付、媒体域 |
| `US.list` | `US` | 1 | 强锁美国的非 AI 站点（JavDB） |
| `Direct_Custom.list` | `DIRECT` | 25 | 个人域名、国产 AI 直连（DeepSeek / Kimi / MiniMax 国内 / Qwen）、私密 DNS、检测与直连 IP |
| `Direct_CN.list` | `DIRECT` | 3950 | 大体量国内与腾讯补充列表 |
| `AI.list` | `AI`（走 `US`） | 120 | 全部海外 AI 服务（OpenAI / Codex、Anthropic / Claude、Google Gemini / Antigravity / 美区账号域名、Meta Muse / AI、Cursor / Grok Bot、xAI、Perplexity、OpenRouter、Hugging Face、Hermes / NousResearch、MiniMax 国际站等） |
| `Proxies.list` | `Proxies` | 281 | Disney+、Modal、Typeless、Crypto 等通用海外补充 |

*注：推荐匹配顺序为 `JP` → `US` → `Direct_Custom` → `AI` → 第三方基础规则 → `Proxies` → `Direct_CN` → `GEOIP,CN` → `FINAL`。*

## 仓库地址

```text
https://raw.githubusercontent.com/want7up1/surge-rules/main/rules/<文件名>
```

（若配合 `vps-sub-hub` 部署在 `TXY-HK`，各客户端可改走国内直连中转地址 `/rules/<tier>/<id>.list?token=...`。）

## 校验

每次提交和 Pull Request 都会运行：

```bash
./scripts/validate.sh
```

校验内容：文件完整性、仅允许 5 种三端通用规则类型、域名格式（小写/无空格/无前导点）、CIDR 合法性与 IPv4/IPv6 版本匹配、IP 规则必须带 `no-resolve`、文件内与跨文件去重、禁止 `FINAL`/`MATCH`。

*(历史备注：仓库初期曾来自个人 Surge 缓存规则集，现已按用途合并为 6 份三端通用列表并移除全部 `PROCESS-NAME` / `IP-ASN`。仓库名保持 `surge-rules` 不变以兼容既有链接。)*
