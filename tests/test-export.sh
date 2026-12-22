#!/usr/bin/env bash

# Exercise bin/export: the copy and paste cbc.yml, and the public /config/www copy loaded
# with button_card_templates_url.
set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
temporary_root="$(mktemp -d)"
trap 'rm -rf "$temporary_root"' EXIT

config="$temporary_root/config"
installed="$config/creative-button-card-templates"
mkdir -p "$installed/custom"
cp -R "$repository_root/bin" "$repository_root/addons" "$installed/"
cp "$repository_root"/*.yaml "$installed/"
cp "$repository_root/custom/example.yaml" "$installed/custom/"
cp "$repository_root/custom/cbc_settings.sample" "$installed/custom/cbc_settings.yaml"

# Run bin/export in the installed copy.
# @param ... Export options.
run_export() {
  (
    cd "$installed"
    bash bin/export "$@"
  )
}

# The default export wraps every template under button_card_templates and publishes nothing.
run_export > "$temporary_root/default.log"
test "$(head -n 1 "$installed/cbc.yml")" = 'button_card_templates:'
grep -q '^  bc_config:$' "$installed/cbc.yml"
grep -q '^  cbc_settings:$' "$installed/cbc.yml"
test ! -e "$config/www"

# --www also publishes the same templates as top-level keys, creating the www folder.
run_export --www > "$temporary_root/www.log"
tail -n +2 "$installed/cbc.yml" | sed 's/^  //' > "$temporary_root/expected-www.yml"
cmp -s "$temporary_root/expected-www.yml" "$config/www/cbc.yml" || {
  diff -u "$temporary_root/expected-www.yml" "$config/www/cbc.yml" | head -20
  exit 1
}
grep -q '^bc_config:$' "$config/www/cbc.yml"
if grep -q 'button_card_templates' "$config/www/cbc.yml"; then
  echo 'The published templates must not be wrapped in button_card_templates.' >&2
  exit 1
fi

# --no-custom leaves custom templates out of both files.
run_export --www --no-custom > "$temporary_root/no-custom.log"
if grep -q '^cbc_settings:$' "$config/www/cbc.yml" || grep -q '^  cbc_settings:$' "$installed/cbc.yml"; then
  echo 'Custom templates were exported with --no-custom.' >&2
  exit 1
fi

# Unknown options fail without exporting.
rm "$installed/cbc.yml"
if run_export --unknown > "$temporary_root/unknown.log" 2>&1; then
  echo 'Export unexpectedly accepted an unknown option.' >&2
  exit 1
fi
test ! -e "$installed/cbc.yml"

echo 'Export tests passed.'
