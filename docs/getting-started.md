# Getting Started

## Prerequisites

You will need to ensure you have the following components installed. They are both available in the Home Assistant [Marketplace](https://www.home-assistant.io/integrations/marketplace) (**Settings** > **Marketplace**) from Home Assistant 2026.11, or [HACS](https://hacs.xyz/) on older versions. The Marketplace is HACS built into Home Assistant, so anything you installed with HACS carries over when you upgrade.

### [custom-cards/button-card](https://github.com/custom-cards/button-card)

The very first step is to ensure you have [Button Card](https://github.com/custom-cards/button-card) installed and working in home assistant. These templates are not going to work without it!

> 🙋‍♂️ _If you plan to further extend these templates or create your own then it is **essential** that you read the [button-card documentation](https://custom-cards.github.io/button-card/stable/). In fact, I recommend you read it regardless._

### [thomasloven/lovelace-card-mod](https://github.com/thomasloven/lovelace-card-mod)

I've used card-mod for a few tweaks here and there. It's required for most decent custom cards and themes anyway so you may have it already.

## Installation

### YAML Mode

If you are using your lovelace dashboards in [yaml mode](https://www.home-assistant.io/dashboards/dashboards/) (Recommended):



#### Automated Installation

1. Open a terminal on your Home Assistant host and navigate to the config directory where you keep your `ui-lovelace.yaml`, in Home Assistant OS this is usually `/config`.
2. Run the following command to install the latest release of Creative Button-Card Templates. The installer leaves out files that are only used to develop the templates (`docs`, `tests` and dot folders such as `.github`):

     ```sh
     curl -fsSL https://raw.githubusercontent.com/wfurphy/creative-button-card-templates/refs/heads/master/bin/install | bash
     ```

#### Manual Installation

1. Open a terminal on your Home Assistant host and navigate to the config directory where you keep your `ui-lovelace.yaml`, in Home Assistant OS this is usually `/config`.
2. Clone this repository, leave out the files that are only used to develop the templates (`docs`, `tests` and dot folders such as `.github`) and check out the latest release:

     ```sh
     git clone --no-checkout https://github.com/wfurphy/creative-button-card-templates.git && \
     cd creative-button-card-templates && \
     git sparse-checkout set --no-cone '/*' '!.*' '!/docs/' '!/tests/' && \
     git checkout "$(git tag --list 'v*' --sort=-v:refname | grep -Em1 '^v[0-9]+\.[0-9]+\.[0-9]+$')"
     ```

3. Copy `custom/cbc_settings.sample` to `custom/cbc_settings.yaml`. If you like you can open it and change any settings or leave them as default.

     ```sh
     cp custom/cbc_settings.sample custom/cbc_settings.yaml
     ```

4. Include the following snippet **before any other content** in your `ui-lovelace.yaml` or any dashboard file where you wish to use the templates. _If you've used a custom directory then obviously replace `creative-button-card-templates/` with a relative path to your chosen installation directory._

      ```yaml
      ####| Creative Button-Card Templates |#################################################>
      ####| Will Furphy | https://github.com/wfurphy/creative-button-card-templates
      button_card_templates: !include_dir_merge_named creative-button-card-templates/
      #################################################################################/
      ```

### Storage (UI) Mode

If you're using storage mode (or editing your dashboards using the UI), there are two ways to add the templates to a dashboard:

1. [Load them from a URL](#option-1-load-the-templates-from-a-url) (Recommended): every dashboard loads the same file, so there's nothing to paste and updates reach all your dashboards at once.
2. [Copy and paste them](#option-2-copy-and-paste) into each dashboard's Raw Configuration Editor. Use this option if your templates contain anything sensitive.

#### Option 1: Load the templates from a URL

!!! danger "This publishes your templates"
    This option copies the templates to `/config/www/cbc.yml`. Home Assistant serves everything in `/config/www` at `/local/` **without logging in**, so anyone who can reach your Home Assistant (including over the internet, eg. with remote access) can read the file.

    If your templates (including your custom templates and `cbc_settings`) contain anything sensitive, such as names, addresses, access codes or tokens, use [Option 2: Copy and paste](#option-2-copy-and-paste) instead. See the [Button-Card security warning](https://custom-cards.github.io/button-card/stable/advanced/config-templates/#loading-templates-files-from-a-url) for details.

This option needs Button-Card 7.1.0 or later.

1. Open a terminal on your Home Assistant host and navigate to your config directory, in Home Assistant OS this is usually `/config`.
2. Run the installer. When it asks whether to publish the templates to `/config/www/cbc.yml`, read the warning and answer `y`. It will also warn that `ui-lovelace.yaml` wasn't found, that's expected in Storage (UI) mode.

    ```sh
    curl -fsSL https://raw.githubusercontent.com/wfurphy/creative-button-card-templates/refs/heads/master/bin/install | bash
    ```

    _Already installed? Run `bin/export --www` from the `creative-button-card-templates` directory instead._

3. If the installer says it created the `www` folder, restart Home Assistant. It only serves `/local/` when the folder exists at startup.
4. Open a browser and navigate to your Home Assistant dashboard.
5. Click the three dots in the top right corner and choose `Edit Dashboard`.
6. Click three dots again and choose `Raw Configuration Editor`.
7. Add the following line at the very top, before any other content (usually `views:`):

    ```yaml
    button_card_templates_url: /local/cbc.yml
    ```

8. Click **Save**, close the raw configuration editor and reload the page.

Whenever you change your custom templates or `custom/cbc_settings.yaml`, run `bin/export --www` again and reload your dashboards.

#### Option 2: Copy and paste

1. A. If you have no custom templates, B if you do!
  - A. Open the [`cbc.yml` file from the latest release](https://github.com/wfurphy/creative-button-card-templates/releases/latest/download/cbc.yml) and copy the contents.
  - OR
  - B. Open a terminal on your Home Assistant host, navigate to your config directory (usually `/config`) and run the installer. Answer `n` when it asks whether to publish the templates to `/config/www`, then `y` to export `cbc.yml`. (If you plan to create custom templates then this is the way for you!):

    ```sh
    curl -fsSL https://raw.githubusercontent.com/wfurphy/creative-button-card-templates/refs/heads/master/bin/install | bash
    ```

    _Already installed? Run `bin/export` from the `creative-button-card-templates` directory instead._

  > 🙋‍♂️ _There are some advanced options like excluding custom templates, use `bin/export --help` to see them._

2. Open `cbc.yml` in your chosen text editor, **select all** and **copy** the entire contents to the clipboard.
3. Open a browser and navigate to your Home Assistant dashboard.
4. Click the three dots in the top right corner and choose `Edit Dashboard`.
5. Click three dots again and choose `Raw Configuration Editor`.
6. Put your cursor on the very first line before any content (usually `views:`) and hit return to move it down so the first line is now blank.
7. On that blank first line, **paste** the copied text from `cbc.yml`.
8. Click **Save** and close the raw configuration editor.

Once installed, head to [Using the Templates](reference/using-the-templates.md) to add your first card.
