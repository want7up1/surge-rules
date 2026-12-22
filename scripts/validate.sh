#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
rules_dir="$repo_root/rules"

expected_files=(
  Custom_Direct.list
  Custom_US.list
  Custom_JP.list
  Extra_CN_3.list
  Extra_Crypto.list
  Extra_AI.list
  Extra_Proxies.list
  Extra_CN.list
)

allowed_types='^(DOMAIN|DOMAIN-SUFFIX|DOMAIN-KEYWORD|IP-CIDR|IP-CIDR6|IP-ASN|PROCESS-NAME)$'

for name in "${expected_files[@]}"; do
  file="$rules_dir/$name"
  if [[ ! -s "$file" ]]; then
    echo "ERROR: missing or empty rule file: $name" >&2
    exit 1
  fi

  count="$({
    awk -F',' -v file_name="$name" -v allowed="$allowed_types" '
      BEGIN { count = 0 }
      {
        sub(/\r$/, "")
        line = $0
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", line)
        if (line == "" || line ~ /^#/) next

        if (seen[line]++) {
          printf "ERROR: %s:%d duplicate rule: %s\n", file_name, NR, line > "/dev/stderr"
          exit 1
        }

        type = $1
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", type)
        if (type == "FINAL" || type == "MATCH") {
          printf "ERROR: %s:%d remote rule sets cannot contain %s\n", file_name, NR, type > "/dev/stderr"
          exit 1
        }
        if (type !~ allowed) {
          printf "ERROR: %s:%d unsupported rule type: %s\n", file_name, NR, type > "/dev/stderr"
          exit 1
        }
        if (NF < 2) {
          printf "ERROR: %s:%d missing rule value\n", file_name, NR > "/dev/stderr"
          exit 1
        }

        value = $2
        gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
        if (value == "") {
          printf "ERROR: %s:%d empty rule value\n", file_name, NR > "/dev/stderr"
          exit 1
        }
        count++
      }
      END { print count }
    ' "$file"
  })"

  if [[ "$count" -eq 0 ]]; then
    echo "ERROR: no effective rules in $name" >&2
    exit 1
  fi
  printf 'OK: %-20s %s rules\n' "$name" "$count"
done

echo "All Surge rule sets passed validation."
