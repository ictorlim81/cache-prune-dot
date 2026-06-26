#!/usr/bin/env bash
set -eu

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

MODEL_DIR="$TMP_DIR/model"
PACKAGE_DIR="$TMP_DIR/package"
mkdir -p "$MODEL_DIR/old-model" "$MODEL_DIR/new-model" "$PACKAGE_DIR/old-pkg"
touch -d '30 days ago' "$MODEL_DIR/old-model"
touch -d '30 days ago' "$PACKAGE_DIR/old-pkg"

cat > "$TMP_DIR/config.yml" <<EOF
dry_run: true
max_age_days: 14
model_cache: $MODEL_DIR
package_cache: $PACKAGE_DIR
EOF

output="$("$ROOT_DIR/bin/cache-prune" --config "$TMP_DIR/config.yml")"
echo "$output" | grep -Fq 'would remove model/old-model'
if echo "$output" | grep -Fq 'new-model'; then
  echo "new cache was listed" >&2
  exit 1
fi

"$ROOT_DIR/bin/cache-prune" --config "$TMP_DIR/config.yml" --apply >/dev/null
if [[ -d "$MODEL_DIR/old-model" ]]; then
  echo "old model cache was not removed" >&2
  exit 1
fi
if [[ ! -d "$MODEL_DIR/new-model" ]]; then
  echo "new model cache was removed" >&2
  exit 1
fi

echo ok
