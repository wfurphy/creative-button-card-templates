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

??? note "Manual Installation"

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

If you're using storage mode (or editing your dashboards using the UI), first choose where your `cbc.yml` comes from:

1. [Download the latest release](#option-1-download-the-latest-release): the quickest way to get started, with the default settings and no custom templates.
2. [Install the templates](#option-2-install-to-customise): if you want to change the settings or create custom templates.

Either way, you then add the templates to your dashboards in one of two ways:

- [Load them from a URL](#load-the-templates-from-a-url) (Recommended): every dashboard loads the same file, so there's nothing to paste and updates reach all your dashboards at once.
- [Copy and paste them](#copy-and-paste) into each dashboard's Raw Configuration Editor. Use this if your templates contain anything sensitive.

#### Option 1: Download the latest release

1. Download the [`cbc.yml` file from the latest release](https://github.com/wfurphy/creative-button-card-templates/releases/latest/download/cbc.yml).
2. Add it to your dashboards:

    **1A.** Copy `cbc.yml` to the `www` folder in your Home Assistant config directory (`/config/www/cbc.yml`), eg. with the File editor, Studio Code Server or Samba share app. Create the `www` folder if it doesn't exist. Then [load the templates from a URL](#load-the-templates-from-a-url).

    **OR**

    **1B.** [Copy and paste](#copy-and-paste) it into your dashboards.

To update, download `cbc.yml` from the new release and repeat these steps.

#### Option 2: Install to customise

1. Open a terminal on your Home Assistant host and navigate to your config directory, in Home Assistant OS this is usually `/config`.
2. Run the installer. It will warn that `ui-lovelace.yaml` wasn't found, that's expected in Storage (UI) mode.

    ```sh
    curl -fsSL https://raw.githubusercontent.com/wfurphy/creative-button-card-templates/refs/heads/master/bin/install | bash
    ```

3. Answer the installer's questions to choose how to add the templates to your dashboards:

    **2A.** When it asks whether to publish the templates to `/config/www/cbc.yml`, read the warning and answer `y`. Then [load the templates from a URL](#load-the-templates-from-a-url).

    **OR**

    **2B.** Answer `n` when it asks whether to publish the templates to `/config/www`, then `y` to export `cbc.yml` into the `creative-button-card-templates` directory. Then [copy and paste](#copy-and-paste) it into your dashboards.

Whenever you change your custom templates or `custom/cbc_settings.yaml`, run `bin/export --www` (2A) or `bin/export` (2B) from the `creative-button-card-templates` directory again. _Already installed? Run the same commands instead of the installer._

> 🙋‍♂️ _There are some advanced options like excluding custom templates, use `bin/export --help` to see them._

#### Load the templates from a URL

!!! danger "This publishes your templates"
    Home Assistant serves everything in `/config/www` at `/local/` **without logging in**, so anyone who can reach your Home Assistant (including over the internet, eg. with remote access) can read `cbc.yml`.

    If your templates (including your custom templates and `cbc_settings`) contain anything sensitive, such as names, addresses, access codes or tokens, [copy and paste](#copy-and-paste) them instead. See the [Button-Card security warning](https://custom-cards.github.io/button-card/stable/advanced/config-templates/#loading-templates-files-from-a-url) for details.

This needs Button-Card 7.1.0 or later.

1. If you just created the `www` folder (or the installer says it did), restart Home Assistant. It only serves `/local/` when the folder exists at startup.
2. Open a browser and navigate to your Home Assistant dashboard.
3. Click the three dots in the top right corner and choose `Edit Dashboard`.
4. Click three dots again and choose `Raw Configuration Editor`.
5. Add the following line at the very top, before any other content (usually `views:`):

    ```yaml
    button_card_templates_url: /local/cbc.yml
    ```

6. Click **Save**, close the raw configuration editor and reload the page.

#### Copy and paste

1. Open `cbc.yml` in your chosen text editor, **select all** and **copy** the entire contents to the clipboard.
2. Open a browser and navigate to your Home Assistant dashboard.
3. Click the three dots in the top right corner and choose `Edit Dashboard`.
4. Click three dots again and choose `Raw Configuration Editor`.
5. Put your cursor on the very first line before any content (usually `views:`) and hit return to move it down so the first line is now blank.
6. On that blank first line, **paste** the copied text from `cbc.yml`.
7. Click **Save** and close the raw configuration editor.

Repeat this for each dashboard, and again whenever `cbc.yml` changes.

Once installed, head to [Using the Templates](using-the-templates.md) to add your first card.
