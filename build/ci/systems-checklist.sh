#!/usr/bin/env bash
set -euo pipefail

failures=0

pass() {
  printf 'PASS: %s\n' "$1"
}

fail() {
  printf 'FAIL: %s\n' "$1" >&2
  failures=$((failures + 1))
}

run_check() {
  local description=$1
  shift
  if "$@"; then
    pass "$description"
  else
    fail "$description"
  fi
}

changed_files() {
  if [[ -n "${CHECK_BASE_REF:-}" ]] && git cat-file -e "${CHECK_BASE_REF}^{commit}" 2>/dev/null; then
    git diff --name-only --diff-filter=ACMR "${CHECK_BASE_REF}...HEAD"
  else
    git diff-tree --no-commit-id --name-only -r HEAD
  fi
}

check_go_format() {
  local files=()
  while IFS= read -r file; do
    [[ -n "$file" && -f "$file" ]] && files+=("$file")
  done < <(changed_files | grep -E '\.go$' || true)

  ((${#files[@]} == 0)) && return 0

  local unformatted
  unformatted=$(gofmt -l "${files[@]}")
  if [[ -n "$unformatted" ]]; then
    printf '%s\n' "$unformatted" >&2
    return 1
  fi
}

check_relative_markdown_links() {
  local file target path
  while IFS= read -r file; do
    [[ -f "$file" ]] || continue
    while IFS= read -r target; do
      target=${target%%#*}
      target=${target%%\?*}
      [[ -z "$target" ]] && continue
      case "$target" in
        <scrubbed-url-domain>) continue ;;
      esac
      target=${target#<}
      target=${target%>}
      path=$(dirname "$file")/$target
      if [[ ! -e "$path" ]]; then
        printf '%s: missing relative link target: %s\n' "$file" "$target" >&2
        return 1
      fi
    done < <(grep -Eo '\]\([^)]+' "$file" | sed 's/^](//' || true)
  done < <(find . -type f -name '*.md' -not -path './vendor/*' -not -path './.git/*' -print)
}

check_for_private_keys() {
  ! git grep -n -I -E -- 'BEGIN (RSA |EC |OPENSSH |DSA )?PRIVATE KEY|(^|[^[:alnum:]_])(seed phrase|mnemonic)[[:space:]]*[:=][[:space:]]*[^[:space:]]+' -- . \
    ':(exclude)vendor/**' ':(exclude)build/ci/systems-checklist.sh'
}

check_conflict_markers() {
  ! git grep -n -I -E -- '^(<<<<<<<|=======|>>>>>>>)' -- . ':(exclude)vendor/**'
}

run_check 'no whitespace errors' git diff --check
run_check 'changed Go files are gofmt formatted' check_go_format
run_check 'Markdown relative links resolve' check_relative_markdown_links
run_check 'no obvious private keys or seed phrases are committed' check_for_private_keys
run_check 'no unresolved merge-conflict markers' check_conflict_markers

if ((failures > 0)); then
  printf '\nAutomated checklist failed with %d error(s).\n' "$failures" >&2
  exit 1
fi

printf '\nAll automated checklist checks passed.\n'
