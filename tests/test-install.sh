#!/usr/bin/env bash

# Exercise installer release selection, configuration detection and failure handling.
set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
temporary_root="$(mktemp -d)"
trap 'rm -rf "$temporary_root"' EXIT
source "$repository_root/tests/helpers.sh"

# Releases v0.9.0 and v0.10.0 (newest by version, not text), then a pre-release and an
# unreleased master commit that must never be installed.
source_repository="$temporary_root/source"
create_source_repository "$source_repository"
tag_release "$source_repository" v0.9.0
touch "$source_repository/released.yaml"
tag_release "$source_repository" v0.10.0
touch "$source_repository/prerelease.yaml"
tag_release "$source_repository" v0.11.0-beta.1
touch "$source_repository/unreleased.yaml"
commit_all "$source_repository" 'Unreleased change'

already_configured="$temporary_root/already-configured"
mkdir -p "$already_configured"
cat > "$already_configured/ui-lovelace.yaml" <<'EOF'
button_card_templates: !include_dir_merge_named creative-button-card-templates/
views: []
EOF
cp "$already_configured/ui-lovelace.yaml" "$already_configured/expected.yaml"
run_installer "$already_configured" "$source_repository" > "$already_configured/output.log"
assert_files_equal "$already_configured/expected.yaml" "$already_configured/ui-lovelace.yaml"
grep -q '^[^|]*|::CBC::> Creative Button-Card Templates is already configured.*No changes were made' "$already_configured/output.log"
# Declining (or not answering) the export questions exports nothing.
test ! -e "$already_configured/www"
test ! -e "$already_configured/creative-button-card-templates/cbc.yml"

existing_templates="$temporary_root/existing-templates"
mkdir -p "$existing_templates"
cat > "$existing_templates/ui-lovelace.yaml" <<'EOF'
button_card_templates:
  local_template:
    color: red
views: []
EOF
cp "$existing_templates/ui-lovelace.yaml" "$existing_templates/expected.yaml"
run_installer "$existing_templates" "$source_repository" n y > "$existing_templates/output.log"
assert_files_equal "$existing_templates/expected.yaml" "$existing_templates/ui-lovelace.yaml"
grep -q '^[^|]*|::CBC::> button_card_templates.*does not include Creative Button-Card Templates.*No changes were made' "$existing_templates/output.log"
# Declining to publish, then accepting copy and paste, exports only cbc.yml.
test -f "$existing_templates/creative-button-card-templates/cbc.yml"
test ! -e "$existing_templates/www"

new_configuration="$temporary_root/new-configuration"
mkdir -p "$new_configuration"
printf 'views: []\n' > "$new_configuration/ui-lovelace.yaml"
run_installer "$new_configuration" "$source_repository" y > "$new_configuration/output.log"
installed="$new_configuration/creative-button-card-templates"
test "$(grep -c '^button_card_templates:' "$new_configuration/ui-lovelace.yaml")" -eq 1
grep -q '^views: \[\]$' "$new_configuration/ui-lovelace.yaml"
grep -q '^[^|]*|::CBC::> Installing Creative Button-Card Templates' "$new_configuration/output.log"
grep -q '^[^|]*|::CBC::> Adding Creative Button-Card Templates' "$new_configuration/output.log"
assert_no_colour_codes "$new_configuration/output.log"
test "$(commit_of "$installed" HEAD)" = "$(commit_of "$source_repository" v0.10.0)"
test -f "$installed/released.yaml"
test ! -e "$installed/prerelease.yaml"
test ! -e "$installed/unreleased.yaml"
assert_files_equal "$repository_root/custom/cbc_settings.sample" "$installed/custom/cbc_settings.yaml"
assert_release_files_only "$installed"
# Accepting the publish question writes the public copy to the config directory's www.
test -f "$new_configuration/www/cbc.yml"
test -f "$installed/cbc.yml"

no_release="$temporary_root/no-release"
mkdir -p "$no_release"
create_source_repository "$no_release/source"
if run_installer "$no_release" "$no_release/source" > "$no_release/output.log" 2>&1; then
  echo 'Installer unexpectedly succeeded without a release tag.' >&2
  exit 1
fi
test ! -e "$no_release/creative-button-card-templates/custom/cbc_settings.yaml"

clone_failure="$temporary_root/clone-failure"
mkdir -p "$clone_failure"
if run_installer "$clone_failure" "$temporary_root/missing-repository" > "$clone_failure/output.log" 2>&1; then
  echo 'Installer unexpectedly succeeded after a clone failure.' >&2
  exit 1
fi
grep -q '^[^|]*|::CBC::> Failed to clone repository' "$clone_failure/output.log"

echo 'Installer tests passed.'
