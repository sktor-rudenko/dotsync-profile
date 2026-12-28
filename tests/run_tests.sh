#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

source_root="$tmp_dir/home"
target_root="$tmp_dir/target"
backup_root="$tmp_dir/backup"
mkdir -p "$source_root" "$target_root"
cp "$ROOT_DIR/tests/fixtures/home/.bashrc" "$source_root/.bashrc"
cp "$ROOT_DIR/tests/fixtures/home/.vimrc" "$source_root/.vimrc"

run_dotsync() {
  "$ROOT_DIR/bin/dotsync" \
    --source "$source_root" \
    --target "$target_root" \
    --whitelist "$ROOT_DIR/conf/whitelist.json" \
    --backup "$backup_root" \
    "$@"
}

run_dotsync --dry-run > "$tmp_dir/dry.txt"
grep -q '^copy .bashrc$' "$tmp_dir/dry.txt"
[[ ! -e "$target_root/.bashrc" ]]

run_dotsync > "$tmp_dir/first.txt"
cmp "$source_root/.bashrc" "$target_root/.bashrc"
cmp "$source_root/.vimrc" "$target_root/.vimrc"
grep -q '^skip missing missing.conf$' "$tmp_dir/first.txt"

run_dotsync > "$tmp_dir/second.txt"
grep -q '^same .bashrc$' "$tmp_dir/second.txt"

printf 'changed\n' > "$target_root/.bashrc"
run_dotsync --force > "$tmp_dir/third.txt"
grep -q '^copied .bashrc$' "$tmp_dir/third.txt"
[[ -f "$backup_root/.bashrc" ]]
cmp "$source_root/.bashrc" "$target_root/.bashrc"

unsafe_file="$tmp_dir/unsafe.json"
printf '{"include":["../secret"]}\n' > "$unsafe_file"
if "$ROOT_DIR/bin/dotsync" --source "$source_root" --target "$target_root" --whitelist "$unsafe_file" --backup "$backup_root" > "$tmp_dir/unsafe.txt" 2>&1; then
  printf 'unsafe path was accepted\n' >&2
  exit 1
fi
grep -q 'unsafe whitelist path' "$tmp_dir/unsafe.txt"

printf 'all tests passed\n'
