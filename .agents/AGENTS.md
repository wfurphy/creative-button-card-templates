# Agent Guide: Creative Button-Card Templates

Applies to any agent or model. Overrides global agent rules where more specific.

## Project

- YAML templates for [button-card](https://github.com/custom-cards/button-card) 7.x in Home Assistant. Loaded with `!include_dir_merge_named`, so every top-level key in every `.yaml` is a global template name and must be unique.
- Root `*.yaml`: card templates. `addons/`: shared templates. `bin/`: install/update/export scripts run on users' HA hosts. `docs/`: MkDocs site (`site/` is build output).
- `custom/` belongs to users (git ignored except `example.yaml`, `cbc_settings.sample`). Never edit or commit user files there.

## Git

- Uncommitted changes before you start? Stop and ask the maintainer. Never stash, commit or discard them yourself.
- Never commit to `master`, `main` or `develop`. Branch off an up-to-date `master`.
- Every fix needs a GitHub issue. Search existing issues first (`gh issue list --search ...`); if none exists, create one (`gh issue create`) before branching.
- Fix branches: `fix/<issue-number>-<short-name>` (eg. `fix/23-button-card-7-1-compat`). Feature branches: `feature/<short-name>`. Anything else: ask.
- Commit progressively and on completion, referencing the issue (`(#23)`).
- PR titles end with the issue number in brackets (eg. `Fix Button-Card 7.1 compatibility (#23)`). PR descriptions: link the issue (`Fixes #23`), summarise changes and testing. Never mention AI or agents.

## Safety

- **Never push to, create, delete or otherwise modify any branch or tag on `origin` without the maintainer's express permission for that action.** Permission covers only what was asked; ask again next time.
- Never force-push, or rewrite (rebase, amend, reset) commits that have been pushed.
- Never merge PRs, publish releases or change repository settings. Other GitHub changes (issues, PRs, labels) only as these rules require or when asked.
- Ask before destructive local commands (`git reset --hard`, `git clean`, `git checkout -- <path>`, deleting files you didn't create).
- Never commit secrets, tokens or `.env` files. Never run `bin/*` against a real Home Assistant config; use temp dirs like the tests do.

## Versioning

- Beta, `v0.MAJOR.MINOR` until `1.0.0`: breaking or significant changes bump the second number (`v0.3.x` to `v0.4.0`); fixes and non-breaking changes bump the third (`v0.3.2` to `v0.3.3`).
- Version lives in `addons/cbcjs.yaml` `__cbc_version` (must start with `v`). Change it only when asked.
- Note template changes in headers: `# :: @Changes v0.3.3::> ...`, `@Breaking` for breaking changes.

## Testing

- `bash tests/run.sh` must pass before handoff. Needs `bash`, `rg`, `node`.
- Tests run non-interactively (`TERM` may be `dumb` or unset); scripts must not need a terminal.
- Test observable behaviour only, not wording, icons or defaults.
- Docs changes: `mkdocs build --strict` (CI runs it).

## Templates

- Read button-card config via `variables.__config` (`bc_config` addon), never button-card internals on `this`. Internal access broke nearly every card in button-card 7.1 (#23).
- Shared JS goes in `addons/` and is reused via `template:`, documented with JSDoc. Guard values with `?.`/`??`.
- Style with `styles`/`extra_styles`, never `card_mod` (tested).
- Investigating a button-card release: diff source between tags, then confirm against the real release builds.

## Scripts and Writing

- `bin/*` must be safe under `set -e` and non-destructive to user config. Use `bin/install`'s `info`/`warn`/`error` helpers for messages.
- Local commands for the maintainer must work in Fish.
- Australian English, metric, AUD, AEST/AEDT. No em or en dashes.
