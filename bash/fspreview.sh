#!/usr/bin/env bash

fspreview() {
  local port="${1:-3000}"
  local input="${2:-}"
  local query=""
  local local_url=""

  local reset="\033[0m"
  local bold="\033[1m"
  local dim="\033[2m"
  local pink="\033[38;5;198m"
  local green="\033[38;5;78m"
  local blue="\033[38;5;117m"
  local yellow="\033[38;5;221m"

  # 1. Read clipboard if no input provided
  if [ -z "$input" ]; then
    if command -v powershell.exe >/dev/null 2>&1; then
      input="$(powershell.exe -NoProfile -Command "Get-Clipboard" | tr -d '\r')"
    elif command -v wl-paste >/dev/null 2>&1; then
      input="$(wl-paste)"
    elif command -v xclip >/dev/null 2>&1; then
      input="$(xclip -o -selection clipboard)"
    elif command -v xsel >/dev/null 2>&1; then
      input="$(xsel --clipboard --output)"
    else
      echo -e "${yellow}[fspreview]${reset} No clipboard reader available"
      return 1
    fi
  fi

  # 2. Normalize input to a single line
  input="$(printf '%s' "$input" | head -n 1 | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"

  # 3. Extract query if input is a preview URL
  if [[ "$input" =~ /api/preview/\?(.*)$ ]]; then
    query="${BASH_REMATCH[1]}"
  elif [[ "$input" =~ /api/preview\?(.*)$ ]]; then
    query="${BASH_REMATCH[1]}"
  # 4. Or accept raw query string only if it contains the 3 required keys
  elif [[ "$input" == *"contentType="* && "$input" == *"documentId="* && "$input" == *"versionId="* ]]; then
    query="$input"
  else
    echo -e "${yellow}[fspreview]${reset} Clipboard does not contain a valid FastStore preview URL"
    return 1
  fi

  # 5. Final safety check on extracted query
  if [[ ! "$query" == *"contentType="* || ! "$query" == *"documentId="* || ! "$query" == *"versionId="* ]]; then
    echo -e "${yellow}[fspreview]${reset} Missing required preview parameters"
    return 1
  fi

  # 6. Build local URL
  local_url="http://localhost:${port}/api/preview?${query}"

  echo
  echo -e "${green}${bold}FastStore Preview${reset}"
  echo -e "${blue}Port:${reset}      ${port}"
  echo -e "${blue}Endpoint:${reset}  ${pink}${local_url}${reset}"
  echo

  # 7. Open in browser
  if command -v wslview >/dev/null 2>&1; then
    wslview "$local_url"
    echo -e "${green}[fspreview]${reset} Opened in browser"
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$local_url" >/dev/null 2>&1
    echo -e "${green}[fspreview]${reset} Opened in browser"
  elif command -v powershell.exe >/dev/null 2>&1; then
    powershell.exe -NoProfile -Command "Start-Process '$local_url'"
    echo -e "${green}[fspreview]${reset} Opened in browser"
  else
    echo -e "${yellow}[fspreview]${reset} Open manually:"
    echo -e "${pink}${local_url}${reset}"
  fi

  echo
}