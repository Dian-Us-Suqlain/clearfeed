#!/usr/bin/env bash
# Fails if any file that would be committed contains personal data.
# Generic patterns live here; personal terms (your name, email, device name)
# live in scripts/.privacy-terms, which is gitignored (one term per line).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

SELF="scripts/privacy-check.sh"
TERMS="scripts/.privacy-terms"
fail=0

# Files that would be published: tracked + untracked-but-not-ignored.
files=$(git ls-files -co --exclude-standard | grep -v -x "$SELF" || true)
[ -z "$files" ] && { echo "privacy-check: no files"; exit 0; }

check() { # $1 label, $2 extended regex, $3 optional exclusion regex
  local hits
  hits=$(echo "$files" | tr '\n' '\0' | xargs -0 grep -nIE "$2" 2>/dev/null || true)
  [ -n "${3:-}" ] && hits=$(echo "$hits" | grep -vE "$3" || true)
  if [ -n "$hits" ]; then
    echo "✗ $1:"; echo "$hits" | sed 's/^/    /' | cut -c1-160; fail=1
  fi
}

check "email address"   '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' 'users\.noreply\.github\.com|@example\.(com|org)'
check "Apple team ID"   'DEVELOPMENT_TEAM *= *[A-Z0-9]{10}\b'
check "device UDID"     '\b[0-9A-F]{8}-[0-9A-F]{16}\b|\b[0-9a-f]{40}\b'
check "home path"       '/Users/[A-Za-z0-9._-]+' '/Users/(you|me|yourname|<[^>]+>)'
check "session cookie"  '(sessionid|c_user|xs|SAPISID|__Secure-[0-9A-Za-z-]+)=[A-Za-z0-9%:._-]{6,}'

if [ -f "$TERMS" ]; then
  while IFS= read -r term; do
    [ -z "$term" ] && continue
    check "personal term (from $TERMS)" "$(printf '%s' "$term" | sed 's/[][\.*^$(){}?+|/]/\\&/g')"
  done < "$TERMS"
else
  echo "privacy-check: note: $TERMS missing, only generic patterns checked"
fi

# Never commit these, whatever their content.
for f in Config/Local.xcconfig; do
  if echo "$files" | grep -qx "$f"; then echo "✗ $f must not be committed"; fail=1; fi
done

[ $fail -eq 0 ] && echo "privacy-check: clean" || { echo "privacy-check: FAILED"; exit 1; }
