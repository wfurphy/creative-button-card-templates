# Creative Button-Card Templates

[![release](https://img.shields.io/github/v/release/wfurphy/creative-button-card-templates)](https://github.com/wfurphy/creative-button-card-templates/releases)
[![license](https://img.shields.io/badge/license-MIT-green)](https://github.com/wfurphy/creative-button-card-templates/blob/master/LICENSE)

A collection of [Button Card](https://github.com/custom-cards/button-card) templates to improve the build speed and quality of your Home Assistant Lovelace dashboards.

![Template Samples using Noctis theme](images/cbc-samples-animated.gif)

Examples above are shown in the default dark theme however they should work for most themes. They might require a couple of tweaks here and there. I prefer the excellent [Noctis theme](https://github.com/aFFekopp/noctis).

> "What card are you using for that? I want to use that on mine!"

I made this repo for my friends who were asking me the above question. If you're someone else who's managed to stumble across them then "hello" and you're welcome to use them. If you like them then please post some images of what you create on the [Home Assistant Forum](https://community.home-assistant.io/t/creative-button-card-templates-for-lovelace-dashboards/515667) and  remember to send kudos to [@RomRider](https://github.com/RomRider) and everyone who contributed to [Button Card](https://github.com/custom-cards/button-card) which is the only reason these templates were possible.

## Quick Links

[:material-download: Install](getting-started/index.md){ .md-button .md-button--primary }
[:material-view-dashboard: Browse Templates](templates.md){ .md-button }
[:material-puzzle: Addons](reference/addons.md){ .md-button }
[:material-image-multiple: Examples](examples.md){ .md-button }

## What You Get

- Ready-made Button Card templates for common Home Assistant dashboard controls.
- Visual cards for lights, covers, climate, selectors, smart plugs, info rows, and mini buttons.
- Shared addons for actions, dynamic icons, sizing, transparency, and helper functions.
- YAML-first docs with examples you can paste into your dashboard config.

## New In v0.3.4

- Storage (UI) mode dashboards can [load the templates from a URL](getting-started/index.md#option-1-load-the-templates-from-a-url) with `bin/export --www` (Button-Card 7.1.0+). This publishes the templates, so read the warning first.
- The installer and `bin/update` only install releases and leave out the docs, tests and other development files. Use `bin/update --pre-release` to try pre-releases.
- `bin/update` adds new settings (with their comments) to your `cbc_settings.yaml` without changing your values.

Follow the [Updating](updating.md#updating-to-v034) instructions. If you're updating from v0.3.3 or earlier, run `bin/update` twice.

## New In v0.3.3

- Fixed compatibility with Button-Card 7.1 ([#23](https://github.com/wfurphy/creative-button-card-templates/issues/23)).
- Fixed potential CSS conflicts with card-mod ([#24](https://github.com/wfurphy/creative-button-card-templates/pull/24)).
- Fixed the installer for non-interactive terminals and removed colour codes from redirected output.
- The update check can now show a short message about a new release in the console and update notification.

Follow the [Updating](updating.md) instructions. No dashboard config changes are needed.

## New In v0.3.0+

- Compatible with Button-Card 7.
- New templates, new features on existing cards and plenty of bug fixes.
- Easier Storage (UI) mode installation.
- Built-in update checking and optional usage stats.

If you're updating from a previous version, start with [Updating](updating.md).

## Visual Studio Code Extension

If you're using VSCode to work on your Button-Card YAML, check out [Button-Card Javascript Support in YAML for VSCode](https://marketplace.visualstudio.com/items?itemName=wfurphy.vscode-button-card-js). It adds embedded JavaScript support for `[[[ ... ]]]` Button-Card templates, including ESLint diagnostics when your workspace has ESLint configured.

[VSCode extension details](vscode.md){ .md-button }
