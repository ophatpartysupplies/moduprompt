# shellcheck shell=bash
# Modular prompt loader. Source from .bashrc, then call sp_install.

: "${PROMPT_ROOT:=$HOME/.config/shell-profiles}"
: "${PROMPT_CONFIG:=$PROMPT_ROOT/config.json}"

_SP_LAST_EXIT=0
_SP_ACTIVE=()

_sp_config_segments() {
  local file=$1 line
  [ -r "$file" ] || return 1
  line=$(tr -d '\n' < "$file" |
    sed -n 's/.*"segments"[[:space:]]*:[[:space:]]*\[\([^]]*\)\].*/\1/p')
  [ -n "$line" ] || return 1
  printf '%s\n' "$line" | tr -d '"' | tr ',' ' ' | tr -s ' ' | sed 's/^ //; s/ $//'
}

_sp_seg_path() {
  local dir=${PWD:-$HOME} base
  base=${dir##*/}
  [ -n "$base" ] || base=$dir
  printf '%s ' "$base"
}

_sp_load_segments() {
  local name
  for name in "$@"; do
    if [ -r "$PROMPT_ROOT/segments/$name.bash" ]; then
      # shellcheck source=/dev/null
      . "$PROMPT_ROOT/segments/$name.bash"
    fi
  done
}

sp_reload() {
  local names
  names=$(_sp_config_segments "$PROMPT_CONFIG" || printf 'path git exit_code')
  read -r -a _SP_ACTIVE <<< "$names"
  _sp_load_segments "${_SP_ACTIVE[@]}"
}

sp_prompt_build() {
  local out='' name fn
  for name in "${_SP_ACTIVE[@]}"; do
    fn="_sp_seg_$name"
    if declare -F "$fn" >/dev/null 2>&1; then
      out+=$("$fn")
    fi
  done
  printf '%s' "$out"
}

sp_refresh_prompt() {
  local code=$?
  _SP_LAST_EXIT=$code
  PS1=$(sp_prompt_build)
}

sp_install() {
  case ";${PROMPT_COMMAND:-};" in
    *";sp_refresh_prompt;"*) ;;
    *) PROMPT_COMMAND="sp_refresh_prompt${PROMPT_COMMAND:+;$PROMPT_COMMAND}" ;;
  esac
}

sp_reload
