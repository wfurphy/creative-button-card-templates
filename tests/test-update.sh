#!/usr/bin/env bash

# Exercise bin/update: updating to the latest release or pre-release, asking before going
# back to an older version, preserving local files and adding new settings (with their
# comments) to an existing cbc_settings.yaml.
set -euo pipefail

repository_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
temporary_root="$(mktemp -d)"
trap 'rm -rf "$temporary_root"' EXIT
source "$repository_root/tests/helpers.sh"

# Run bin/update with an option in the installed copy, answering each prompt from the
# remaining arguments.
# @param $1 Update option (eg. --pre-release), or "" for none.
# @param ... Prompt answers (eg. n).
run_update_with() {
  local option="$1"
  shift
  (
    cd "$installed"
    printf '%s\n' "$@" | bash bin/update "$option"
  )
}

# Run bin/update without options, answering each prompt from the arguments.
# @param ... Prompt answers (eg. n).
run_update() {
  run_update_with '' "$@"
}

source_repository="$temporary_root/source"
installed="$temporary_root/config/creative-button-card-templates"
settings="$installed/custom/cbc_settings.yaml"
create_source_repository "$source_repository"

# Install v0.9.0, then customise its settings.
cat > "$source_repository/custom/cbc_settings.sample" <<'EOF'
# Header
cbc_settings:
  variables:
    _cbc_settings:
      # :: Version Checking ::>
      check_version:
        # :: Enable ::>
        auto: true

        # :: Notify ::>
        notify: true

# Footer
EOF
tag_release "$source_repository" v0.9.0
mkdir -p "$temporary_root/config"
run_installer "$temporary_root/config" "$source_repository" > "$temporary_root/install.log"
sed -i.bak 's/auto: true/auto: false/' "$settings"
rm "$settings.bak"

# Release v0.10.0 with new settings, then a pre-release and an unreleased master commit.
cat > "$source_repository/custom/cbc_settings.sample" <<'EOF'
# Header
cbc_settings:
  variables:
    _cbc_settings:
      # :: Version Checking ::>
      check_version:
        # :: Enable ::>
        auto: true

        # Frequency details
        # :: Check Frequency ::>
        frequency: 14

        # :: Notify ::>
        notify: true

        # :: Message Notification ::>
        notify_message: false

      # :: Stats ::>
      stats:
        # :: Generate ::>
        generate: false

        # :: Anonymise ::>
        hash_panels: false

# Footer
EOF
touch "$source_repository/released.yaml"
tag_release "$source_repository" v0.10.0
touch "$source_repository/prerelease.yaml"
tag_release "$source_repository" v0.11.0-beta.1
touch "$source_repository/unreleased.yaml"
commit_all "$source_repository" 'Unreleased change'

# Declining to discard modified core files cancels the update and keeps the changes.
echo 'local change' >> "$installed/button_landscape.yaml"
if run_update n > "$temporary_root/cancelled.log"; then
  echo 'Update unexpectedly continued after declining to discard modified files.' >&2
  exit 1
fi
test "$(commit_of "$installed" HEAD)" = "$(commit_of "$source_repository" v0.9.0)"
grep -q 'local change' "$installed/button_landscape.yaml"
git -C "$installed" checkout -q -- button_landscape.yaml

# Update a full checkout (as older installs were) to the latest release: development files
# are removed, untracked files survive and new settings are added with their comments in
# sample order, keeping the customised value.
git -C "$installed" sparse-checkout disable
test -d "$installed/docs"
touch "$installed/my_template.yaml"
run_update n > "$temporary_root/update.log"
test "$(commit_of "$installed" HEAD)" = "$(commit_of "$source_repository" v0.10.0)"
test -f "$installed/released.yaml"
test ! -e "$installed/prerelease.yaml"
test ! -e "$installed/unreleased.yaml"
test -f "$installed/my_template.yaml"
sed 's/auto: true/auto: false/' "$source_repository/custom/cbc_settings.sample" > "$temporary_root/expected-settings.yaml"
assert_files_equal "$temporary_root/expected-settings.yaml" "$settings"
grep -q '^[^|]*|::CBC::> Updating Creative Button-Card Templates' "$temporary_root/update.log"
assert_no_colour_codes "$temporary_root/update.log"
test ! -e "$installed/cbc.yml"

# Updating again leaves complete settings untouched.
run_update n > "$temporary_root/current.log"
assert_files_equal "$temporary_root/expected-settings.yaml" "$settings"

# A missing settings file is created from the sample.
rm "$settings"
run_update n > "$temporary_root/created.log"
assert_files_equal "$installed/custom/cbc_settings.sample" "$settings"

# Exporting after the update also refreshes templates published to /config/www.
mkdir -p "$temporary_root/config/www"
echo 'stale: {}' > "$temporary_root/config/www/cbc.yml"
run_update y > "$temporary_root/export.log"
test -f "$installed/cbc.yml"
if grep -q '^stale:' "$temporary_root/config/www/cbc.yml"; then
  echo 'Update did not refresh the published templates.' >&2
  exit 1
fi
grep -q '^__END_CBC_TEMPLATES__: {}$' "$temporary_root/config/www/cbc.yml"

# --pre-release picks the newest pre-release by version, not tag date.
touch "$source_repository/beta_10.yaml"
tag_release "$source_repository" v0.11.0-beta.10
touch "$source_repository/beta_2.yaml"
tag_release "$source_repository" v0.11.0-beta.2
run_update_with --pre-release n > "$temporary_root/pre-release.log"
test "$(commit_of "$installed" HEAD)" = "$(commit_of "$source_repository" v0.11.0-beta.10)"
assert_files_equal "$installed/custom/cbc_settings.sample" "$settings"

# A plain update asks before going back to the older release. Declining keeps the
# pre-release, accepting switches back.
run_update n > "$temporary_root/downgrade-declined.log"
test "$(commit_of "$installed" HEAD)" = "$(commit_of "$source_repository" v0.11.0-beta.10)"
run_update y n > "$temporary_root/downgrade-accepted.log"
test "$(commit_of "$installed" HEAD)" = "$(commit_of "$source_repository" v0.10.0)"

# Once the release is out, --pre-release moves to it rather than staying on a pre-release.
tag_release "$source_repository" v0.11.0
run_update_with --pre-release n > "$temporary_root/released.log"
test "$(commit_of "$installed" HEAD)" = "$(commit_of "$source_repository" v0.11.0)"

# --beta needs a checked out branch, and unknown options are rejected. Neither changes HEAD.
for option in --beta --unknown; do
  if run_update_with "$option" > "$temporary_root/rejected.log" 2>&1; then
    echo "Update unexpectedly accepted $option on a release." >&2
    exit 1
  fi
done
test "$(commit_of "$installed" HEAD)" = "$(commit_of "$source_repository" v0.11.0)"

# Unreleased commits after the latest release (eg. master after a merge, before tagging)
# aren't replaced by the older release without asking, with or without --pre-release.
touch "$source_repository/merged.yaml"
commit_all "$source_repository" 'Merged, not yet released'
git -C "$installed" fetch -q origin
git -C "$installed" checkout -q -B master origin/master
unreleased="$(commit_of "$installed" HEAD)"
for option in '' --pre-release; do
  run_update_with "$option" n > "$temporary_root/unreleased-declined.log"
  test "$(commit_of "$installed" HEAD)" = "$unreleased"
done
run_update y n > "$temporary_root/unreleased-accepted.log"
test "$(commit_of "$installed" HEAD)" = "$(commit_of "$source_repository" v0.11.0)"

rm "$installed/my_template.yaml"
assert_release_files_only "$installed"

echo 'Update tests passed.'