#!/usr/bin/env bash

# Shared helpers for tests that run bin/install and bin/update against real local git
# repositories. Source this file after setting repository_root.

# Keep git isolated from the developer's configuration (signing, hooks, default branch).
export GIT_CONFIG_GLOBAL=/dev/null
export GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME='CBC Tests' GIT_AUTHOR_EMAIL='tests@example.com'
export GIT_COMMITTER_NAME='CBC Tests' GIT_COMMITTER_EMAIL='tests@example.com'

# Create a source repository with the scripts and settings sample from the working tree,
# plus development files (dot folders, docs, tests) that installs must leave out.
# @param $1 Repository directory to create.
create_source_repository() {
  mkdir -p "$1/bin" "$1/custom" "$1/.github" "$1/addons/.hidden" "$1/docs" "$1/tests"
  cp "$repository_root/.gitignore" "$1/"
  cp "$repository_root/bin/install" "$repository_root/bin/update" "$repository_root/bin/export" "$1/bin/"
  cp "$repository_root/custom/cbc_settings.sample" "$1/custom/"
  touch "$1/button_landscape.yaml" "$1/addons/addon.yaml" "$1/addons/.hidden/file" \
    "$1/.github/CODEOWNERS" "$1/docs/index.md" "$1/tests/run.sh"
  git -C "$1" init -q -b master
  commit_all "$1" 'Initial commit'
}

# Fail unless an install has the release files, without development files and with a clean
# git status (ignored user files such as custom/cbc_settings.yaml stay ignored).
# @param $1 Installed directory.
assert_release_files_only() {
  test -f "$1/addons/addon.yaml"
  test -f "$1/bin/update"
  test ! -e "$1/.gitignore"
  test ! -e "$1/.github"
  test ! -e "$1/addons/.hidden"
  test ! -e "$1/docs"
  test ! -e "$1/tests"
  test -z "$(git -C "$1" status --porcelain)"
}

# Commit every change in a repository.
# @param $1 Repository directory.
# @param $2 Commit message.
commit_all() {
  git -C "$1" add -A
  git -C "$1" commit -q --allow-empty -m "$2"
}

# Commit every change in a repository and tag the commit.
# @param $1 Repository directory.
# @param $2 Tag name (eg. v0.1.0).
tag_release() {
  commit_all "$1" "Release $2"
  git -C "$1" tag "$2"
}

# Print the commit a revision points to.
# @param $1 Repository directory.
# @param $2 Revision (eg. HEAD, v0.1.0).
commit_of() {
  git -C "$1" rev-parse "$2^{commit}"
}

# Run bin/install from the working tree in a directory, cloning a source repository and
# answering each prompt from the remaining arguments (no answers counts as no).
# @param $1 Directory to install into (the Home Assistant config directory).
# @param $2 Source repository URL or path.
# @param ... Prompt answers (eg. y).
run_installer() {
  (
    cd "$1"
    printf '%s\n' "${@:3}" | CBC_REPOSITORY_URL="$2" bash "$repository_root/bin/install"
  )
}

# Assert that two files have identical content.
# @param $1 Expected file.
# @param $2 Actual file.
assert_files_equal() {
  if ! cmp -s "$1" "$2"; then
    diff -u "$1" "$2"
    exit 1
  fi
}

# Fail when a file contains terminal escape codes.
# @param $1 File to check.
assert_no_colour_codes() {
  if grep -q $'\e' "$1"; then
    echo "Terminal colour codes were written to redirected output in $1." >&2
    exit 1
  fi
}
