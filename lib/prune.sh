#!/usr/bin/env bash
# Shared helpers for cache-prune.

trim() {
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}

expand_home() {
  local value="$1"
  case "$value" in
    "~") echo "$HOME" ;;
    "~/"*) echo "$HOME/${value#\~/}" ;;
    "\$HOME"|"\$HOME/"*) echo "$HOME${value#\$HOME}" ;;
    *) echo "$value" ;;
  esac
}

normalize_bool() {
  case "$1" in
    true|yes|1) echo true ;;
    false|no|0) echo false ;;
    *) return 1 ;;
  esac
}

load_config() {
  local file="$1"
  if [[ ! -f "$file" ]]; then
    echo "config not found: $file" >&2
    return 1
  fi

  while IFS= read -r raw || [[ -n "$raw" ]]; do
    local line key value
    line="$(trim "${raw%%#*}")"
    [[ -z "$line" ]] && continue
    [[ "$line" != *:* ]] && continue
    key="$(trim "${line%%:*}")"
    value="$(trim "${line#*:}")"
    case "$key" in
      dry_run) DRY_RUN="$value" ;;
      max_age_days) MAX_AGE_DAYS="$value" ;;
      model_cache) MODEL_CACHE="$(expand_home "$value")" ;;
      package_cache) PACKAGE_CACHE="$(expand_home "$value")" ;;
    esac
  done < "$file"
}

prune_root() {
  local label="$1"
  local root="$2"
  local max_age="$3"
  local dry_run="$4"
  local path rel count=0

  if [[ ! -d "$root" ]]; then
    echo "$label: missing $root"
    return 0
  fi

  while IFS= read -r -d '' path; do
    rel="${path#"$root"/}"
    if [[ "$dry_run" == "true" ]]; then
      echo "would remove $label/$rel"
    else
      rm -rf -- "$path"
      echo "removed $label/$rel"
    fi
    count=$((count + 1))
  done < <(find "$root" -mindepth 1 -maxdepth 1 -mtime +"$max_age" -print0)

  echo "$label: $count candidate(s)"
}
