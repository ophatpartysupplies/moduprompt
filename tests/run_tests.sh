#!/usr/bin/env bash
# Test runner for the prompt modules. No network, no dependencies.
set -uo pipefail

ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
PROMPT_ROOT=$ROOT
PROMPT_CONFIG=$ROOT/config.json
export PROMPT_ROOT PROMPT_CONFIG
# shellcheck source=/dev/null
. "$ROOT/prompt.bash"

fails=0

check() {
  local label=$1 want=$2 got=$3
  if [ "$want" = "$got" ]; then
    printf 'ok   %s\n' "$label"
  else
    printf 'FAIL %s want=[%s] got=[%s]\n' "$label" "$want" "$got"
    fails=$((fails + 1))
  fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/work"

check 'config list' 'path git exit_code' "$(_sp_config_segments "$PROMPT_CONFIG")"
check 'config absent' '' "$(_sp_config_segments "$tmp/absent.json" || true)"

got=$(cd "$tmp/work" && _sp_seg_path)
check 'path basename' 'work ' "$got"

_SP_LAST_EXIT=0
check 'exit ok hidden' '' "$(_sp_seg_exit_code)"
_SP_LAST_EXIT=7
check 'exit code shown' '[7] ' "$(_sp_seg_exit_code)"

git init -q "$tmp/repo"
branch=$(cd "$tmp/repo" && git symbolic-ref --short HEAD)
got=$(cd "$tmp/repo" && _sp_seg_git)
check 'git clean branch' "($branch) " "$got"

: > "$tmp/repo/untracked.txt"
got=$(cd "$tmp/repo" && _sp_seg_git)
check 'git dirty mark' "($branch*) " "$got"

got=$(cd "$tmp/work" && GIT_CEILING_DIRECTORIES="$tmp" _SP_LAST_EXIT=3 sp_prompt_build)
check 'prompt assembly' 'work [3] ' "$got"

PROMPT_CONFIG=$tmp/absent.json
sp_reload
check 'fallback order' 'path git exit_code' "${_SP_ACTIVE[*]}"
PROMPT_CONFIG=$ROOT/config.json
sp_reload

if [ "$fails" -ne 0 ]; then
  printf '%d check(s) failed\n' "$fails"
  exit 1
fi
printf 'all checks passed\n'
