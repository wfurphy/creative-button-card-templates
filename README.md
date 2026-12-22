# Creative Button-Card Templates

> ‼️ Update to v0.3.3+ to fix cards breaking on Button-Card v7.1.x

![release](https://img.shields.io/github/v/release/wfurphy/creative-button-card-templates)
![license](https://img.shields.io/github/license/wfurphy/creative-button-card-templates)

A collection of [Button Card](https://github.com/custom-cards/button-card) templates to improve the build speed and quality of your Home Assistant Lovelace dashboards.

![Template Samples using Noctis theme](images/cbc-samples-animated.gif)

_Examples above are shown in the default dark theme however they should work for most themes. They might require a couple of tweaks here and there. I prefer the excellent [Noctis theme](https://github.com/aFFekopp/noctis)._

> "What card are you using for that? I want to use that on mine!"

I made this repo for my friends who were asking me the above question. If you're someone else who's managed to stumble across them then hello and you're welcome to use them.

## Docs

The docs have grown up a little and now live in a GitHub Pages site so they're easier to browse, search and keep tidy. You can find them here:

[Documentation](https://wfurphy.github.io/creative-button-card-templates/)

## v0.3.4

- Storage (UI) mode dashboards can now [load the templates from a URL](https://wfurphy.github.io/creative-button-card-templates/getting-started/#option-1-load-the-templates-from-a-url) with `bin/export --www` (Button-Card 7.1.0+). This makes the templates publicly readable, so read the warning first and use copy and paste if they contain anything sensitive.
- The installer and `bin/update` only install releases (not unreleased changes) and leave out the docs, tests and other development files. Use `bin/update --pre-release` to try pre-releases.
- `bin/update` adds new settings (with their comments) to your `cbc_settings.yaml` without changing your values.

Follow the [Updating](https://wfurphy.github.io/creative-button-card-templates/updating/#updating-to-v034) instructions. If you're updating from v0.3.3 or earlier, run `bin/update` twice.

## v0.3.3

- Fixed compatibility with Button-Card 7.1 ([#23](https://github.com/wfurphy/creative-button-card-templates/issues/23)).
- Fixed potential CSS conflicts with card-mod ([#24](https://github.com/wfurphy/creative-button-card-templates/pull/24)).
- Fixed the installer for non-interactive terminals and removed colour codes from redirected output.

Follow the [Updating](https://wfurphy.github.io/creative-button-card-templates/updating) instructions. No dashboard config changes are needed.

## v0.3.0+

It's been a long time coming! I'll _try_ to make the updates more frequent, plenty in this release to keep you busy though...

- Now compatible with Button-Card 7!
- New templates, new features on existing cards and ALL the bug fixes!
- There are a few little breaking changes which I've tried to call out in the docs.
- There's a much easier way to install for Storage (UI) mode.
- There's an update checker so you'll know when there's an update available.
- It's still home-ware so expect some glitches, log issues here and I will try my best to fix them.
- Feature suggestions are welcome and please show me what you're building with them! I really want to see what you're creating!

If you're updating from a previous version, check out the [Updating](https://wfurphy.github.io/creative-button-card-templates/updating) section in [the new Documentation](https://wfurphy.github.io/creative-button-card-templates) for instructions.

> 🙋‍♂️ If you're updating then make sure to keep an eye out for the breaking changes which are highlighted throughout the docs like this: 🧨 _Breaking Change:_

## Thanks

Massive thanks to [@RomRider](https://github.com/RomRider) and everyone who contributed to [Button Card](https://github.com/custom-cards/button-card) which is the only reason these templates were possible.

And thanks to all of you for your patience while it's been too long between updates! I'd love to see what you're building with the templates. Post some images of your dashboards on the [Home Assistant Forum thread](https://community.home-assistant.io/t/creative-button-card-templates-for-lovelace-dashboards/515667).

## Visual Studio Code Extension

If you're using VSCode to work on your Button-Card YAML, check out [Button-Card Javascript Support in YAML for VSCode](https://marketplace.visualstudio.com/items?itemName=wfurphy.vscode-button-card-js). It adds embedded JavaScript support for `[[[ ... ]]]` Button-Card templates, including ESLint.
