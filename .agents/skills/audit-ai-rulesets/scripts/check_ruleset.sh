#!/usr/bin/env bash
# Validate Mihomo classical .list rulesets (syntax, duplicates, line endings)
# and optionally probe DNS + HTTP/2 response headers for every DOMAIN/DOMAIN-SUFFIX entry.
#
# Usage:
#   check_ruleset.sh [--probe] <file.list> [file2.list ...]

set -euo pipefail

PROBE=0
FILES=()

for arg in "$@"; do
    case "$arg" in
        --probe) PROBE=1 ;;
        -h|--help)
            echo "Usage: $0 [--probe] <file.list> [file2.list ...]"
            exit 0
            ;;
        *) FILES+=("$arg") ;;
    esac
done

if [[ ${#FILES[@]} -eq 0 ]]; then
    echo "Error: provide at least one .list file." >&2
    exit 1
fi

VALID_TYPES='^(DOMAIN|DOMAIN-SUFFIX|DOMAIN-KEYWORD|DOMAIN-REGEX|IP-CIDR|IP-CIDR6|IP-ASN|PROCESS-NAME)$'
ERRORS=0

for file in "${FILES[@]}"; do
    echo "=== Checking: $file ==="
    if [[ ! -f "$file" ]]; then
        echo "  [FAIL] File not found: $file" >&2
        ERRORS=$((ERRORS + 1))
        continue
    fi

    # 1. CRLF check
    if grep -q $'\r' "$file"; then
        echo "  [FAIL] Contains CRLF line endings (expected LF)" >&2
        ERRORS=$((ERRORS + 1))
    fi

    # 2. Syntax check
    line_no=0
    rule_count=0
    while IFS= read -r line || [[ -n "$line" ]]; do
        line_no=$((line_no + 1))
        [[ -z "$line" || "$line" == \#* ]] && continue
        rule_count=$((rule_count + 1))

        if [[ "$line" == *[[:space:]] ]]; then
            echo "  [FAIL] Line $line_no has trailing whitespace: $line" >&2
            ERRORS=$((ERRORS + 1))
        fi

        rule_type="${line%%,*}"
        if [[ ! "$rule_type" =~ $VALID_TYPES ]]; then
            echo "  [FAIL] Line $line_no unknown rule type '$rule_type': $line" >&2
            ERRORS=$((ERRORS + 1))
        fi

        if [[ "$rule_type" == IP-* && "$line" != *",no-resolve" ]]; then
            echo "  [WARN] Line $line_no IP rule missing ',no-resolve': $line" >&2
        fi
    done < "$file"

    # 3. Duplicate check
    dups=$(grep -vE '^(#|$)' "$file" | sort | uniq -d || true)
    if [[ -n "$dups" ]]; then
        echo "  [FAIL] Duplicate rules detected:" >&2
        echo "$dups" | sed 's/^/    /' >&2
        ERRORS=$((ERRORS + 1))
    fi

    echo "  [OK] Parsed $rule_count active rules."

    # 4. Optional live DNS + HTTP/2 header probe
    if [[ $PROBE -eq 1 ]]; then
        echo "  --- Live DNS & HTTP/2 probe ---"
        while IFS= read -r line || [[ -n "$line" ]]; do
            [[ -z "$line" || "$line" == \#* ]] && continue
            rule_type="${line%%,*}"
            rest="${line#*,}"
            target="${rest%%,*}"
            if [[ "$rule_type" == "DOMAIN" || "$rule_type" == "DOMAIN-SUFFIX" ]]; then
                dns=$(dig +short "$target" A "$target" AAAA "$target" CNAME 2>/dev/null | head -n 1 || true)
                hdr=$(curl -sI --max-time 4 "https://$target/" 2>/dev/null \
                    | tr -d '\r' \
                    | awk 'BEGIN{IGNORECASE=1} /^HTTP\/|^server:|^location:/{printf "%s | ", $0}' \
                    | sed 's/ | $//' || true)
                printf "  %-52s DNS=%-24s HTTP=[%s]\n" "$target" "${dns:-EMPTY}" "${hdr:-TIMEOUT/ERR}"
            fi
        done < "$file"
    fi
done

if [[ $ERRORS -gt 0 ]]; then
    echo "Validation finished with $ERRORS error(s)." >&2
    exit 1
fi
echo "All checks passed."
