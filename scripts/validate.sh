#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
rules_dir="$repo_root/rules"

python3 - "$rules_dir" <<'PY'
import ipaddress
import sys
from pathlib import Path

rules_dir = Path(sys.argv[1])
expected_files = [
    "JP.list",
    "US.list",
    "Direct_Custom.list",
    "Direct_CN.list",
    "AI.list",
    "Proxies.list",
]
allowed_types = {"DOMAIN", "DOMAIN-SUFFIX", "DOMAIN-KEYWORD", "IP-CIDR", "IP-CIDR6"}

actual_files = sorted(p.name for p in rules_dir.glob("*.list"))
unexpected = sorted(set(actual_files) - set(expected_files))
if unexpected:
    print(f"ERROR: unexpected rule files: {unexpected}", file=sys.stderr)
    sys.exit(1)

global_seen: dict[str, tuple[str, int]] = {}
counts: dict[str, int] = {}

for name in expected_files:
    path = rules_dir / name
    if not path.is_file() or path.stat().st_size == 0:
        print(f"ERROR: missing or empty rule file: {name}", file=sys.stderr)
        sys.exit(1)

    local_seen: set[str] = set()
    count = 0
    for lineno, raw in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        line = raw.rstrip("\r").strip()
        if not line or line.startswith("#"):
            continue
        parts = [p.strip() for p in line.split(",")]
        rtype = parts[0]
        if rtype in ("FINAL", "MATCH"):
            print(f"ERROR: {name}:{lineno} remote rule sets cannot contain {rtype}", file=sys.stderr)
            sys.exit(1)
        if rtype not in allowed_types:
            print(f"ERROR: {name}:{lineno} non-universal rule type: {rtype} ({line})", file=sys.stderr)
            sys.exit(1)
        if len(parts) < 2 or not parts[1]:
            print(f"ERROR: {name}:{lineno} empty rule value", file=sys.stderr)
            sys.exit(1)
        value = parts[1]
        if rtype in ("IP-CIDR", "IP-CIDR6"):
            try:
                net = ipaddress.ip_network(value, strict=False)
            except ValueError:
                print(f"ERROR: {name}:{lineno} invalid CIDR: {value}", file=sys.stderr)
                sys.exit(1)
            if (rtype == "IP-CIDR" and net.version != 4) or (rtype == "IP-CIDR6" and net.version != 6):
                print(f"ERROR: {name}:{lineno} IP version mismatch: {line}", file=sys.stderr)
                sys.exit(1)
            if len(parts) != 3 or parts[2] != "no-resolve":
                print(f"ERROR: {name}:{lineno} IP rule must end with no-resolve: {line}", file=sys.stderr)
                sys.exit(1)
            norm = f"{rtype},{value},no-resolve"
        else:
            if len(parts) != 2:
                print(f"ERROR: {name}:{lineno} unexpected extra fields: {line}", file=sys.stderr)
                sys.exit(1)
            if any(ch.isspace() for ch in value) or value != value.lower() or value.startswith("."):
                print(f"ERROR: {name}:{lineno} invalid domain format: {line}", file=sys.stderr)
                sys.exit(1)
            norm = f"{rtype},{value}"

        if norm in local_seen:
            print(f"ERROR: {name}:{lineno} duplicate rule: {norm}", file=sys.stderr)
            sys.exit(1)
        local_seen.add(norm)

        if norm in global_seen:
            other_file, other_line = global_seen[norm]
            print(f"ERROR: {name}:{lineno} cross-file duplicate with {other_file}:{other_line}: {norm}", file=sys.stderr)
            sys.exit(1)
        global_seen[norm] = (name, lineno)
        count += 1

    if count == 0:
        print(f"ERROR: no effective rules in {name}", file=sys.stderr)
        sys.exit(1)
    counts[name] = count
    print(f"OK: {name:<20s} {count} rules")

print("All 3-client universal rule sets passed validation.")
PY
