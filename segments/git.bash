# shellcheck shell=bash

: "${_SP_BRANCH_MAX:=24}"

_sp_seg_git() {
  command -v git >/dev/null 2>&1 || return 0
  local branch mark=''
  branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null) || branch=''
  if [ -z "$branch" ]; then
    branch=$(git rev-parse --short HEAD 2>/dev/null) || return 0
  fi
  if [ "${#branch}" -gt "$_SP_BRANCH_MAX" ]; then
    branch="${branch:0:$((_SP_BRANCH_MAX - 1))}~"
  fi
  if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
    mark='*'
  fi
  printf '(%s%s) ' "$branch" "$mark"
}
