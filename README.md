# path-guard-sh

PATH Guard trims duplicate `PATH` entries and reports directories that no
longer exist. It ships as a bash CLI plus a sourced `.profile` snippet, and
reads its settings from a small YAML file so interactive shells and cron jobs
behave the same way.

## Quick start

git clone https://github.com/dtyke/path-guard-sh
cd path-guard-sh
./bin/path-guard --path "$PATH"

Source the profile hook to clean `PATH` in every new shell:

    . "$HOME/path-guard-sh/profiles/path-guard.sh"

## Flags

| Flag | Default | Description |
| --- | --- | --- |
| `--config PATH` | `config/path-guard.yml` | YAML settings file |
| `--path VALUE` | `$PATH` | Entry list to inspect |
| `--print` | off | Print the cleaned entry list only |
| `--fix` | off | Print an `export PATH=...` line |
| `--json` | off | Emit a single-line JSON report |
| `--quiet` | off | Hide missing-directory warnings |
| `-h`, `--help` | off | Print usage |

## Configuration

`config/path-guard.yml` holds flat scalar keys:

| Key | Default | Meaning |
| --- | --- | --- |
| `separator` | `:` | Delimiter used to split the entry list |
| `warn_missing` | `true` | Report entries that are not directories |
| `ignore` | empty | Colon-delimited entries to drop |
| `report_file` | empty | Reserved for cron wrappers that tee output |

## Sample input and output

    $ ./bin/path-guard --path "/usr/bin:/usr/bin:/opt/gone"
    entries: 2
    duplicates removed: 1
    missing directories:
      /opt/gone

JSON mode for cron mail:

    $ ./bin/path-guard --path "/usr/bin:/opt/gone" --json
    {"removed":0,"missing":["/opt/gone"]}

## Exit codes

| Code | Meaning |
| --- | --- |
| 0 | Entry list clean |
| 1 | Duplicates removed or missing directories found |
| 2 | Usage error |

## Tests

./tests/run_tests.sh

Tests use `mktemp` directories and need no network access.
