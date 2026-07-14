# cache-prune-dot

Small cache cleanup helper for AI workstations. It walks the top level of model
and package cache directories and removes entries older than a configured age.
Dry-run is the default so the first run is safe.

## What it does

- Reads a flat YAML file with `dry_run`, `max_age_days`, `model_cache`, and
  `package_cache`.
- Checks only direct children of each cache root; it does not recurse into a
  cache entry.
- Compares modification time with `find -mtime`.
- Prints `would remove ...` during a dry run and `removed ...` with `--apply`.
- Treats a missing cache root as a normal skip.

## Usage

```sh
bin/cache-prune --config config/cache-prune.yml
bin/cache-prune --config config/cache-prune.yml --apply
```

Override the age or a cache path without editing the file:

```sh
bin/cache-prune --max-age 7 --model-cache ~/.cache/huggingface
```

## Config shape

The config file is intentionally flat so it stays easy to read:

```yaml
dry_run: true
max_age_days: 14
model_cache: $HOME/.cache/huggingface
package_cache: $HOME/.cache/pip
```

## Edge cases

- `--apply` is required before anything is deleted.
- Age is in whole days and must be a positive integer.
- Symlinked cache roots are followed by `find`; inspect dry-run output first.
- Empty or missing roots are reported and skipped.

## Tests

```sh
tests/run-tests.sh
```
