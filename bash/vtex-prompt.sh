#!/usr/bin/env bash

VTEX_CONFIG_FILE="${HOME}/.config/configstore/vtex.json"

parse_vtex_config() {
  [ -f "$VTEX_CONFIG_FILE" ] || return 1
  sed -n "s/^.*\"$1\": \"\([^\"]*\)\".*$/\1/p" "$VTEX_CONFIG_FILE" | head -n 1
}

vtex_context() {
  local account=""
  local workspace=""

  account="$(parse_vtex_config account)"
  workspace="$(parse_vtex_config workspace)"

  if [ -n "$account" ] && [ -n "$workspace" ]; then
    printf '[%s:%s]' "$account" "$workspace"
  elif [ -n "$account" ]; then
    printf '[%s]' "$account"
  fi
}

vtex_project_root() {
  git rev-parse --show-toplevel 2>/dev/null
}

vtex_is_project() {
  local root=""
  root="$(vtex_project_root)" || return 1

  # VTEX IO / Store Framework
  if [ -f "$root/manifest.json" ] && {
    [ -d "$root/store" ] ||
    [ -d "$root/react" ] ||
    [ -d "$root/styles" ] ||
    [ -d "$root/checkout-ui-settings" ] ||
    [ -d "$root/store-components" ];
  }; then
    return 0
  fi

  # FastStore
  if [ -d "$root/.faststore" ] ||
     [ -f "$root/discovery.config.js" ] ||
     [ -f "$root/discovery.config.ts" ] ||
     [ -f "$root/vtex.env" ] ||
     [ -f "$root/cms/faststore/sections.json" ]; then
    return 0
  fi

  return 1
}

__vtex_prompt_segment() {
  local ctx=""
  vtex_is_project || return 0

  ctx="$(vtex_context)"
  [ -n "$ctx" ] || return 0

  printf ' \[\033[38;5;198m\]%s\[\033[00m\]' "$ctx"
}

__vtex_prompt_apply() {
  [ -n "${__VTEX_PS1_BAK:-}" ] || __VTEX_PS1_BAK="$PS1"

  local base="$__VTEX_PS1_BAK"
  local len=${#base}
  local prefix="$base"
  local suffix=""
  local segment=""

  segment="$(__vtex_prompt_segment)"

  # If the base prompt ends with "\$ ", insert the VTEX segment before it
  if [ "$len" -ge 3 ] && [ "${base: -3}" = '\$ ' ]; then
    prefix="${base:0:len-3}"
    suffix="${base: -3}"
  fi

  PS1="${prefix}${segment}${suffix}"
}

__vtex_prompt_install() {
  local current="${PROMPT_COMMAND:-}"

  current="${current#;}"
  current="${current%;}"

  case "$current" in
    *"__vtex_prompt_apply"*)
      PROMPT_COMMAND="$current"
      ;;
    "")
      PROMPT_COMMAND="__vtex_prompt_apply"
      ;;
    *)
      PROMPT_COMMAND="${current};__vtex_prompt_apply"
      ;;
  esac
}

__vtex_prompt_install