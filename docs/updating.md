# Updating

## Updating to v0.3.4

v0.3.4 changes how Creative Button-Card Templates is installed and updated ([#27](https://github.com/wfurphy/creative-button-card-templates/issues/27)). No changes to your dashboard's card settings are needed.

- `bin/update` now updates to the latest release and adds any new settings to your `custom/cbc_settings.yaml`. If you're updating from v0.3.3 or earlier, run `bin/update` **twice**: the first run still uses your old update script, and the second switches to the release, leaves out the development files and adds the new settings. If the second run says you're on unreleased changes made after the release, answer `y` to switch to the release.
- In Storage (UI) mode you can now [load the templates from a URL](getting-started/index.md#load-the-templates-from-a-url) instead of copying and pasting them. Read the warning there first: the templates become publicly readable.

## Updating to v0.3.3

v0.3.3 fixes cards broken by Button-Card 7.1 ([#23](https://github.com/wfurphy/creative-button-card-templates/issues/23)). No changes to your dashboard's card settings are needed. Follow the YAML or Storage (UI) mode steps below. In Storage (UI) mode, you must copy the new `cbc.yml` into your dashboard to get the fix.

> 🙋‍♂️ If your custom templates copied the old `getOwnPropertySymbols` snippet from `bc_config`, switch them to [`variables.__config`](reference/advanced-usage.md#button-card-config-bc_config).

## YAML Mode

1. Open a terminal on your HA install.
2. Navigate to where you installed Creative Button-Card Templates (eg. `/config/creative-button-card-templates/`)

> 🙋‍♂️ If you're updating then make sure to keep an eye out for the breaking changes which are highlighted throughout the docs like this: 🧨 _Breaking Change:_

> 🙋‍♂️ _If you have made any changes to the source files (eg. modified files outside of the `custom` folder) then make sure to run `git stash` to stash them before you pull the latest changes. If you don't do this then you will lose those changes when you pull the latest files._

### Updating from v0.2.x (Updating from v0.3+ skip this step)

3. navigate to the installation directory (`/config/creative-button-card-templates/` or wherever you installed it) and run the following command to update:

    ```sh
    curl -fsSL https://raw.githubusercontent.com/wfurphy/creative-button-card-templates/refs/heads/master/bin/update | bash
    ```

### Updating from v0.3+

4. navigate to the installation directory (`/config/creative-button-card-templates/` or wherever you installed it) and run

```
bin/update
```

`bin/update` (and the v0.2.x command above):

- Updates to the latest release. Unreleased changes and pre-releases are skipped unless you ask for them:
    - `bin/update --pre-release` updates to the newest release or pre-release (eg. `v0.4.0-beta.1`). Pre-releases may include breaking changes. Once a newer release is out, `bin/update --pre-release` moves you to it.
    - `bin/update --beta` updates the branch you have checked out (eg. `develop`) to its latest commit.
- Asks before going back to an older version. For example, a plain `bin/update` on `v0.4.0-beta.1` while the latest release is `v0.3.4`, or on unreleased changes made after the latest release (eg. on `master`), asks before switching you back to that release. Answer `n` to stay where you are.
- Asks whether to publish the templates to `/config/www/cbc.yml` (with a warning that it's public) or export `cbc.yml` for Storage (UI) mode. If you've already published them, `/config/www/cbc.yml` is refreshed without asking.
- Leaves out files that are only used to develop the templates (`docs`, `tests` and dot folders such as `.github`).
- Adds any new settings, with their comments, to your `custom/cbc_settings.yaml`. Your existing settings and values aren't changed.

## Storage (UI) Mode

### Templates loaded from a URL

If your dashboards load the templates with `button_card_templates_url: /local/cbc.yml` (see [Getting Started](getting-started/index.md#load-the-templates-from-a-url)):

1. Update `/config/www/cbc.yml`:
    - If you downloaded `cbc.yml` from a release, replace `/config/www/cbc.yml` with the [`cbc.yml` from the latest release](https://github.com/wfurphy/creative-button-card-templates/releases/latest/download/cbc.yml).
    - If you used the installer, follow the [YAML Mode](#yaml-mode) steps above to run `bin/update`. It refreshes `/config/www/cbc.yml` automatically. You can also run `bin/export --www` at any time.
2. Reload your dashboards.

!!! danger "Your templates are public"
    `/config/www/cbc.yml` can be read by anyone who can reach your Home Assistant, without logging in. If you've added anything sensitive to your custom templates or `cbc_settings`, delete `/config/www/cbc.yml`, remove `button_card_templates_url` from your dashboards and switch to copy and paste below.

### Templates copied and pasted

> If you have custom templates follow the instructions above for Upgrade and then run `bin/export` to create an updated `cbc.yml` file with your custom templates included. If you have no custom templates then simply download the latest `cbc.yml` from the releases page.

<ol>
  <li>Choose the update source:
    <ol type="A">
      <li>If you have no custom templates, copy the contents of <a href="https://github.com/wfurphy/creative-button-card-templates/releases/latest/download/cbc.yml"><code>cbc.yml</code> from the latest release</a>.</li>
      <li>If you installed Creative Button-Card Templates with the install script and/or created custom templates, run <code>bin/update</code> from your local install. Answer <code>n</code> when asked to publish to <code>/config/www</code>, then <code>y</code> to export <code>cbc.yml</code>. If you skipped the prompt, run <code>bin/export</code> afterwards and copy the contents of the resulting <code>cbc.yml</code>.</li>
    </ol>
  </li>
  <li>Open a browser and navigate to your Home Assistant dashboard.</li>
  <li>Click the three dots in the top right corner and choose <code>Edit Dashboard</code>.</li>
  <li>Click three dots again and choose <code>Raw Configuration Editor</code>.</li>
  <li>Highlight all of the existing content of <code>button_card_templates:</code>. This will probably be from the first line to just above <code>views:</code>.</li>
  <li>Replace the highlighted text with the copied text.</li>
  <li>Click <strong>Save</strong> and close the raw configuration editor.</li>
</ol>
