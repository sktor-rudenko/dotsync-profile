# shellcheck shell=bash

die() {
  printf 'dotsync: %s\n' "$*" >&2
  exit 2
}

log() {
  printf '%s\n' "$*"
}

is_safe_rel_path() {
  local path=$1
  [[ -n $path ]] || return 1
  [[ $path != /* ]] || return 1
  [[ $path != *..* ]] || return 1
  [[ $path != *//* ]] || return 1
  [[ $path != */ ]] || return 1
  [[ $path =~ ^[A-Za-z0-9._][A-Za-z0-9._/-]*$ ]] || return 1
  return 0
}

read_whitelist() {
  local file=$1
  [[ -f $file ]] || die "whitelist not found: $file"
  awk '
    BEGIN { in_list = 0 }
    /"include"[[:space:]]*:/ { in_list = 1; next }
    in_list && /]/ { in_list = 0 }
    in_list {
      line = $0
      while (match(line, /"[^"]+"/)) {
        item = substr(line, RSTART + 1, RLENGTH - 2)
        print item
        line = substr(line, RSTART + RLENGTH)
      }
    }
  ' "$file"
}

copy_one() {
  local source_root=$1
  local target_root=$2
  local backup_root=$3
  local force=$4
  local dry_run=$5
  local rel=$6
  local src="$source_root/$rel"
  local dest="$target_root/$rel"
  local backup="$backup_root/$rel"

  if [[ ! -e $src ]]; then
    log "skip missing $rel"
    return 0
  fi
  if [[ -e $dest ]] && cmp -s "$src" "$dest"; then
    log "same $rel"
    return 0
  fi
  if [[ -e $dest ]] && (( force == 0 )); then
    log "keep existing $rel"
    return 0
  fi
  if (( dry_run == 1 )); then
    log "copy $rel"
    return 0
  fi
  mkdir -p -- "$(dirname -- "$dest")"
  if [[ -e $dest ]]; then
    mkdir -p -- "$(dirname -- "$backup")"
    cp -p -- "$dest" "$backup"
  fi
  cp -p -- "$src" "$dest"
  log "copied $rel"
}
