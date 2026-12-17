# dotsync-profile

A whitelist-driven dotfile sync tool for moving a small set of config files between machines.

## Quick start

```sh
git clone https://github.com/sktor-rudenko/dotsync-profile.git
cd dotsync-profile
./bin/dotsync --source "$HOME" --target ./machine-b --dry-run
```

The first run prints a plan. Remove `--dry-run` when the list looks right.

## Flags

| Flag | Default | Purpose |
| --- | --- | --- |
| `--source DIR` | `$HOME` | Root holding current dotfiles. |
| `--target DIR` | required | Root that receives copied files. |
| `--whitelist FILE` | `conf/whitelist.json` | JSON list of relative paths. |
| `--backup DIR` | `TARGET/.dotsync-backup` | Where replaced files are saved. |
| `--dry-run` | off | Print actions without writing. |
| `--force` | off | Replace a target file when contents differ. |
| `--help` | - | Print usage and exit. |

## Environment

| Variable | Effect |
| --- | --- |
| `HOME` | Default source root when `--source` is omitted. |

## Exit codes

| Code | Meaning |
| --- | --- |
| `0` | Run completed; skipped files are reported. |
| `2` | Bad flags, missing roots, or an unsafe whitelist path. |

## Example

Whitelist:

```json
{
  "include": [
    ".bashrc",
    ".vimrc",
    "config/git/ignore"
  ]
}
```

Dry run output:

```text
copy .bashrc
copy .vimrc
skip missing config/git/ignore
```

## Tests

```sh
./tests/run_tests.sh
```

The test script builds temporary source and target roots, checks dry-run behaviour, verifies a normal copy, then confirms that `--force` writes a backup before replacing a file.

## Notes

The tool copies regular files only. It does not follow symlinks or create directories outside the target root. Keep the whitelist short; every entry is validated before any copy starts.
