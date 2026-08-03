# shellcheck shell=bash

_sp_seg_exit_code() {
  local code=${_SP_LAST_EXIT:-0}
  if [ "$code" -eq 0 ] 2>/dev/null; then
    return 0
  fi
  printf '[%s] ' "$code"
}
