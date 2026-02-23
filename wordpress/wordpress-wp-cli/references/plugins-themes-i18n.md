# Plugins, Themes, Scaffolding, Translations & Packages

Complete reference for managing plugins, themes, code scaffolding, language packs,
internationalization, and WP-CLI packages.

---

## wp plugin

Manages WordPress plugins: install, activate, update, delete, search, and verify integrity.

### wp plugin install

Installs one or more plugins from wordpress.org, a ZIP file, or a URL.

```
wp plugin install <plugin|zip|url>... [--version=<version>] [--force] [--activate]
    [--activate-network] [--insecure]
```

| Option | Description |
|--------|-------------|
| `<plugin\|zip\|url>...` | Plugin slug, local ZIP path, or remote URL |
| `--version=<version>` | Specific version to install (default: latest) |
| `--force` | Overwrite existing installation |
| `--activate` | Activate after install |
| `--activate-network` | Network-activate after install (multisite) |
| `--insecure` | Retry download without certificate verification |

```bash
# Install from wordpress.org by slug
wp plugin install woocommerce

# Install and activate in one step
wp plugin install contact-form-7 --activate

# Install a specific version
wp plugin install akismet --version=5.3

# Install from a ZIP URL
wp plugin install https://example.com/my-plugin.zip --activate

# Install from a local ZIP file
wp plugin install ./my-plugin.zip --force

# Install multiple plugins at once
wp plugin install woocommerce akismet jetpack --activate

# Force-reinstall an existing plugin
wp plugin install advanced-custom-fields --force --activate
```

### wp plugin activate

Activates one or more installed plugins.

```
wp plugin activate [<plugin>...] [--all] [--network] [--exclude=<name>]
```

| Option | Description |
|--------|-------------|
| `[<plugin>...]` | One or more plugin slugs |
| `--all` | Activate all installed plugins |
| `--network` | Network-activate (multisite) |
| `--exclude=<name>` | Comma-separated list to exclude when using `--all` |

```bash
wp plugin activate woocommerce
wp plugin activate akismet jetpack contact-form-7
wp plugin activate --all
wp plugin activate --all --exclude=debug-bar
wp plugin activate woocommerce --network
```

### wp plugin deactivate

Deactivates one or more plugins.

```
wp plugin deactivate [<plugin>...] [--all] [--network] [--uninstall]
```

| Option | Description |
|--------|-------------|
| `[<plugin>...]` | One or more plugin slugs |
| `--all` | Deactivate all plugins |
| `--network` | Network-deactivate (multisite) |
| `--uninstall` | Uninstall after deactivation |

```bash
wp plugin deactivate jetpack
wp plugin deactivate --all
wp plugin deactivate hello-dolly --uninstall
wp plugin deactivate woocommerce --network
```

### wp plugin delete

Deletes plugin files without running uninstall hooks.

```
wp plugin delete [<plugin>...] [--all]
```

```bash
wp plugin delete hello-dolly
wp plugin delete akismet hello-dolly
wp plugin delete --all
```

### wp plugin uninstall

Uninstalls plugins by running their uninstall hooks, then optionally deleting files.

```
wp plugin uninstall [<plugin>...] [--deactivate] [--skip-delete] [--all]
```

| Option | Description |
|--------|-------------|
| `--deactivate` | Deactivate before uninstalling |
| `--skip-delete` | Run uninstall hooks but keep files |
| `--all` | Uninstall all plugins |

```bash
# Must be deactivated first, or use --deactivate
wp plugin uninstall woocommerce --deactivate

# Run uninstall hooks but keep the files
wp plugin uninstall akismet --deactivate --skip-delete
```

### wp plugin list

Lists installed plugins with status and version information.

```
wp plugin list [--field=<field>] [--fields=<fields>] [--format=<format>]
    [--status=<status>] [--recently-active] [--skip-update-check]
```

| Option | Description |
|--------|-------------|
| `--field=<field>` | Return a single field |
| `--fields=<fields>` | Comma-separated: name, status, update, version, update_version, auto_update |
| `--format=<format>` | table, csv, json, yaml, count, ids |
| `--status=<status>` | Filter: active, inactive, active-network, must-use, dropin |
| `--recently-active` | Show recently deactivated plugins |
| `--skip-update-check` | Skip update check for faster output |

```bash
wp plugin list
wp plugin list --status=active
wp plugin list --status=inactive --format=json
wp plugin list --field=name
wp plugin list --fields=name,status,version,update_version
wp plugin list --skip-update-check
wp plugin list --status=active --format=count
wp plugin list --status=must-use
wp plugin list --recently-active
```

### wp plugin get

Gets detailed information about an installed plugin.

```
wp plugin get <plugin> [--field=<field>] [--fields=<fields>] [--format=<format>]
```

```bash
wp plugin get woocommerce
wp plugin get woocommerce --field=version
wp plugin get akismet --format=json
```

### wp plugin update

Updates one or more plugins.

```
wp plugin update [<plugin>...] [--all] [--exclude=<name>] [--minor] [--patch]
    [--format=<format>] [--version=<version>] [--dry-run] [--insecure]
```

| Option | Description |
|--------|-------------|
| `[<plugin>...]` | One or more plugin slugs |
| `--all` | Update all plugins with available updates |
| `--exclude=<name>` | Comma-separated list to exclude |
| `--minor` | Only update to minor versions |
| `--patch` | Only update to patch versions |
| `--format=<format>` | table, csv, json, summary |
| `--version=<version>` | Update to a specific version |
| `--dry-run` | Preview updates without applying |
| `--insecure` | Retry without certificate verification |

```bash
wp plugin update woocommerce
wp plugin update --all --dry-run
wp plugin update --all
wp plugin update --all --exclude=woocommerce,akismet
wp plugin update akismet --version=5.3
wp plugin update --all --minor
wp plugin update --all --patch
wp plugin update --all --format=json

# Safe update workflow
wp db export pre-update-$(date +%Y%m%d).sql
wp plugin update --all --dry-run
wp plugin update --all
```

### wp plugin search

Searches the wordpress.org plugin directory.

```
wp plugin search <search> [--page=<page>] [--per-page=<per-page>]
    [--field=<field>] [--fields=<fields>] [--format=<format>]
```

| Option | Description |
|--------|-------------|
| `<search>` | Search term |
| `--page=<page>` | Page number (default: 1) |
| `--per-page=<per-page>` | Results per page (default: 10) |
| `--fields=<fields>` | Comma-separated: name, slug, rating |
| `--format=<format>` | table, csv, json, yaml |

```bash
wp plugin search "seo"
wp plugin search "contact form" --per-page=20
wp plugin search "ecommerce" --fields=name,slug,rating
wp plugin search "security" --format=json
wp plugin search "backup" --page=2
```

### wp plugin status

Shows overall plugin status or detailed status for a single plugin.

```
wp plugin status [<plugin>]
```

```bash
wp plugin status
wp plugin status woocommerce
```

### wp plugin is-installed

Checks whether a plugin is installed. Returns exit code 0 if installed, 1 if not.

```
wp plugin is-installed <plugin>
```

```bash
wp plugin is-installed woocommerce && echo "Installed" || echo "Not installed"
wp plugin is-installed woocommerce || wp plugin install woocommerce --activate
```

### wp plugin is-active

Checks whether a plugin is active. Returns exit code 0 if active, 1 if not.

```
wp plugin is-active <plugin> [--network]
```

```bash
wp plugin is-active woocommerce && echo "Active" || echo "Inactive"
wp plugin is-active woocommerce --network
```

### wp plugin toggle

Toggles a plugin between active and inactive states.

```
wp plugin toggle <plugin>... [--network]
```

```bash
wp plugin toggle debug-bar
wp plugin toggle debug-bar query-monitor
```

### wp plugin path

Gets the filesystem path for a plugin or the plugins directory.

```
wp plugin path [<plugin>] [--dir]
```

```bash
wp plugin path
wp plugin path woocommerce
wp plugin path woocommerce --dir
```

### wp plugin verify-checksums

Verifies plugin file integrity against wordpress.org checksums.

```
wp plugin verify-checksums [<plugin>...] [--all] [--strict] [--format=<format>]
    [--insecure] [--exclude=<name>]
```

| Option | Description |
|--------|-------------|
| `--all` | Verify all plugins from wordpress.org |
| `--strict` | Fail if any extra files are found |
| `--format=<format>` | table, csv, json, yaml |
| `--insecure` | Retry without certificate verification |
| `--exclude=<name>` | Comma-separated list to exclude |

```bash
wp plugin verify-checksums akismet
wp plugin verify-checksums --all
wp plugin verify-checksums --all --strict
wp plugin verify-checksums --all --format=json
wp plugin verify-checksums --all --exclude=woocommerce
```

### wp plugin auto-updates

Manages automatic update settings for plugins.

Subcommands: `enable`, `disable`, `status`.

```
wp plugin auto-updates enable [<plugin>...] [--all]
wp plugin auto-updates disable [<plugin>...] [--all]
wp plugin auto-updates status [<plugin>...] [--all] [--enabled-only] [--disabled-only]
```

```bash
wp plugin auto-updates enable woocommerce
wp plugin auto-updates enable --all
wp plugin auto-updates disable woocommerce
wp plugin auto-updates status
wp plugin auto-updates status --enabled-only
wp plugin auto-updates status --disabled-only
```

---

## wp theme

Manages WordPress themes: install, activate, update, delete, search, and customize.

### wp theme install

Installs one or more themes from wordpress.org, a ZIP file, or a URL.

```
wp theme install <theme|zip|url>... [--version=<version>] [--force] [--activate]
    [--insecure]
```

| Option | Description |
|--------|-------------|
| `<theme\|zip\|url>...` | Theme slug, local ZIP path, or remote URL |
| `--version=<version>` | Specific version to install |
| `--force` | Overwrite existing installation |
| `--activate` | Activate after install |
| `--insecure` | Retry download without certificate verification |

```bash
wp theme install flavor
wp theme install flavor --activate
wp theme install flavor --version=1.0.5
wp theme install https://example.com/my-theme.zip --activate
wp theme install ./my-theme.zip --force
```

### wp theme activate

Activates a theme.

```
wp theme activate <theme>
```

```bash
wp theme activate flavor
wp theme activate flavor
```

### wp theme delete

Deletes one or more themes. Cannot delete the active theme.

```
wp theme delete [<theme>...] [--all] [--force]
```

| Option | Description |
|--------|-------------|
| `[<theme>...]` | One or more theme slugs |
| `--all` | Delete all inactive themes |
| `--force` | Delete even if active (will switch to default first) |

```bash
wp theme delete flavor
wp theme delete flavor flavor flavor
wp theme delete --all
```

### wp theme list

Lists installed themes with status, version, and update information.

```
wp theme list [--field=<field>] [--fields=<fields>] [--format=<format>]
    [--status=<status>] [--skip-update-check]
```

| Option | Description |
|--------|-------------|
| `--field=<field>` | Return a single field |
| `--fields=<fields>` | Comma-separated: name, status, update, version, update_version, auto_update |
| `--format=<format>` | table, csv, json, yaml, count, ids |
| `--status=<status>` | Filter: active, inactive, parent |
| `--skip-update-check` | Skip update check for faster output |

```bash
wp theme list
wp theme list --status=inactive
wp theme list --format=json
wp theme list --fields=name,status,version,update_version
wp theme list --status=active --field=name
```

### wp theme get

Gets detailed information about an installed theme.

```
wp theme get <theme> [--field=<field>] [--fields=<fields>] [--format=<format>]
```

```bash
wp theme get flavor
wp theme get flavor --field=version
wp theme get flavor --fields=name,title,version --format=json
```

### wp theme update

Updates one or more themes.

```
wp theme update [<theme>...] [--all] [--exclude=<name>] [--minor] [--patch]
    [--format=<format>] [--version=<version>] [--dry-run] [--insecure]
```

| Option | Description |
|--------|-------------|
| `[<theme>...]` | One or more theme slugs |
| `--all` | Update all themes with available updates |
| `--exclude=<name>` | Comma-separated list to exclude |
| `--minor` | Only update to minor versions |
| `--patch` | Only update to patch versions |
| `--format=<format>` | table, csv, json, summary |
| `--version=<version>` | Update to a specific version |
| `--dry-run` | Preview updates without applying |
| `--insecure` | Retry without certificate verification |

```bash
wp theme update flavor
wp theme update --all --dry-run
wp theme update --all
wp theme update --all --exclude=flavor
```

### wp theme search

Searches the wordpress.org theme directory.

```
wp theme search <search> [--page=<page>] [--per-page=<per-page>]
    [--field=<field>] [--fields=<fields>] [--format=<format>]
```

```bash
wp theme search "developer"
wp theme search "ecommerce" --per-page=20
wp theme search "blog" --fields=name,slug,rating --format=json
```

### wp theme status

Shows overall theme status or detailed status for a single theme.

```
wp theme status [<theme>]
```

```bash
wp theme status
wp theme status flavor
```

### wp theme is-installed

Checks whether a theme is installed. Returns exit code 0 if installed, 1 if not.

```
wp theme is-installed <theme>
```

```bash
wp theme is-installed flavor && echo "Installed" || echo "Not installed"
```

### wp theme is-active

Checks whether a theme is active. Returns exit code 0 if active, 1 if not.

```
wp theme is-active <theme>
```

```bash
wp theme is-active flavor && echo "Active" || echo "Inactive"
```

### wp theme path

Gets the filesystem path for a theme or to the themes directory.

```
wp theme path [<theme>] [--dir]
```

```bash
wp theme path
wp theme path flavor
wp theme path flavor --dir
```

### wp theme enable

Enables a theme on a multisite network (makes it available for sites to activate).

```
wp theme enable <theme> [--network] [--activate]
```

```bash
wp theme enable flavor --network
wp theme enable flavor --activate
```

### wp theme disable

Disables a theme on a multisite network (prevents sites from activating it).

```
wp theme disable <theme> [--network]
```

```bash
wp theme disable flavor --network
```

### wp theme mod

Gets, sets, and removes theme modifications (theme_mod).

Subcommands: `get`, `set`, `list`, `remove`.

```
wp theme mod list [--field=<field>] [--fields=<fields>] [--format=<format>]
wp theme mod get <mod>... [--field=<field>] [--fields=<fields>] [--format=<format>]
wp theme mod set <mod> <value>
wp theme mod remove [<mod>...] [--all]
```

```bash
# List all theme mods
wp theme mod list
wp theme mod list --format=json

# Get a specific mod value
wp theme mod get background_color
wp theme mod get header_image background_color

# Set a theme mod
wp theme mod set background_color ff0000
wp theme mod set header_textcolor 333333

# Remove theme mods
wp theme mod remove background_color
wp theme mod remove --all
```

### wp theme auto-updates

Manages automatic update settings for themes.

Subcommands: `enable`, `disable`, `status`.

```
wp theme auto-updates enable [<theme>...] [--all]
wp theme auto-updates disable [<theme>...] [--all]
wp theme auto-updates status [<theme>...] [--all] [--enabled-only] [--disabled-only]
```

```bash
wp theme auto-updates enable flavor
wp theme auto-updates enable --all
wp theme auto-updates disable flavor
wp theme auto-updates status
wp theme auto-updates status --enabled-only
```

---

## wp scaffold

Generates starter code for plugins, themes, post types, taxonomies, blocks, and test suites.

### wp scaffold plugin

Generates starter code for a WordPress plugin.

```
wp scaffold plugin <slug> [--dir=<dir>] [--plugin_name=<title>]
    [--plugin_description=<description>] [--plugin_author=<author>]
    [--plugin_author_uri=<uri>] [--plugin_uri=<uri>]
    [--skip-tests] [--ci=<provider>] [--activate] [--activate-network]
    [--force]
```

| Option | Description |
|--------|-------------|
| `<slug>` | Plugin slug (directory name) |
| `--dir=<dir>` | Directory to create plugin in (default: wp-content/plugins) |
| `--plugin_name=<title>` | Human-readable plugin name |
| `--plugin_description=<description>` | Plugin description |
| `--plugin_author=<author>` | Plugin author name |
| `--plugin_author_uri=<uri>` | Author URL |
| `--plugin_uri=<uri>` | Plugin URL |
| `--skip-tests` | Skip generating PHPUnit test files |
| `--ci=<provider>` | CI provider config: travis, circle, gitlab, github |
| `--activate` | Activate plugin after creation |
| `--activate-network` | Network-activate after creation (multisite) |
| `--force` | Overwrite existing files |

```bash
wp scaffold plugin my-plugin
wp scaffold plugin my-plugin --plugin_name="My Plugin" --plugin_author="John Doe"
wp scaffold plugin my-plugin --activate
wp scaffold plugin my-plugin --ci=github --skip-tests
```

### wp scaffold plugin-tests

Generates files needed for running PHPUnit tests in a plugin.

```
wp scaffold plugin-tests [<plugin>] [--dir=<dir>] [--ci=<provider>] [--force]
```

```bash
wp scaffold plugin-tests my-plugin
wp scaffold plugin-tests my-plugin --ci=github
wp scaffold plugin-tests my-plugin --force
```

### wp scaffold theme-tests

Generates files needed for running PHPUnit tests in a theme.

```
wp scaffold theme-tests [<theme>] [--dir=<dir>] [--ci=<provider>] [--force]
```

```bash
wp scaffold theme-tests flavor
wp scaffold theme-tests flavor --ci=github
```

### wp scaffold child-theme

Generates a child theme based on an existing parent theme.

```
wp scaffold child-theme <slug> --parent_theme=<slug>
    [--theme_name=<title>] [--author=<author>] [--author_uri=<uri>]
    [--theme_uri=<uri>] [--activate] [--enable-network] [--force]
```

| Option | Description |
|--------|-------------|
| `<slug>` | Child theme slug |
| `--parent_theme=<slug>` | Parent theme slug (required) |
| `--theme_name=<title>` | Child theme name |
| `--author=<author>` | Theme author |
| `--author_uri=<uri>` | Author URL |
| `--theme_uri=<uri>` | Theme URL |
| `--activate` | Activate after creation |
| `--enable-network` | Enable on multisite network |
| `--force` | Overwrite existing files |

```bash
wp scaffold child-theme flavor-child --parent_theme=flavor
wp scaffold child-theme flavor-child --parent_theme=flavor --theme_name="My Child Theme" --activate
```

### wp scaffold post-type

Generates PHP code for registering a custom post type.

```
wp scaffold post-type <slug> [--label=<label>] [--textdomain=<textdomain>]
    [--dashicon=<dashicon>] [--theme] [--plugin=<plugin>] [--raw] [--force]
```

| Option | Description |
|--------|-------------|
| `<slug>` | Post type slug (max 20 chars, no capital letters or spaces) |
| `--label=<label>` | Human-readable label |
| `--textdomain=<textdomain>` | Text domain for translations |
| `--dashicon=<dashicon>` | Dashicon for admin menu |
| `--theme` | Create in active theme's directory |
| `--plugin=<plugin>` | Create in specified plugin's directory |
| `--raw` | Output raw PHP code to stdout |
| `--force` | Overwrite existing files |

```bash
wp scaffold post-type movie --label=Movie --theme
wp scaffold post-type book --label=Book --plugin=my-plugin --dashicon=dashicons-book
wp scaffold post-type product --raw > product-cpt.php
```

### wp scaffold taxonomy

Generates PHP code for registering a custom taxonomy.

```
wp scaffold taxonomy <slug> [--post_types=<post-types>] [--label=<label>]
    [--textdomain=<textdomain>] [--theme] [--plugin=<plugin>] [--raw] [--force]
```

| Option | Description |
|--------|-------------|
| `<slug>` | Taxonomy slug |
| `--post_types=<post-types>` | Comma-separated post types to register for |
| `--label=<label>` | Human-readable label |
| `--textdomain=<textdomain>` | Text domain for translations |
| `--theme` | Create in active theme's directory |
| `--plugin=<plugin>` | Create in specified plugin's directory |
| `--raw` | Output raw PHP code to stdout |
| `--force` | Overwrite existing files |

```bash
wp scaffold taxonomy genre --post_types=movie --label=Genre --theme
wp scaffold taxonomy color --post_types=product,post --plugin=my-plugin
wp scaffold taxonomy region --raw > region-taxonomy.php
```

### wp scaffold block

Generates PHP, JS, and CSS code for registering a Gutenberg block.

```
wp scaffold block <slug> [--title=<title>] [--dashicon=<dashicon>]
    [--category=<category>] [--theme] [--plugin=<plugin>] [--force]
```

| Option | Description |
|--------|-------------|
| `<slug>` | Block slug (block name) |
| `--title=<title>` | Block title |
| `--dashicon=<dashicon>` | Dashicon for block icon |
| `--category=<category>` | Block category: common, formatting, layout, widgets, embed |
| `--theme` | Create in active theme |
| `--plugin=<plugin>` | Create in specified plugin |
| `--force` | Overwrite existing files |

```bash
wp scaffold block hero-section --title="Hero Section" --plugin=my-plugin
wp scaffold block testimonial --title="Testimonial" --category=common --theme
```

### wp scaffold underscores

Generates starter code for a theme based on Underscores (_s).

```
wp scaffold _s <slug> [--activate] [--enable-network] [--theme_name=<title>]
    [--author=<author>] [--author_uri=<uri>] [--sassify] [--woocommerce] [--force]
```

| Option | Description |
|--------|-------------|
| `<slug>` | Theme slug |
| `--activate` | Activate after creation |
| `--enable-network` | Enable on multisite network |
| `--theme_name=<title>` | Theme name |
| `--author=<author>` | Theme author |
| `--author_uri=<uri>` | Author URL |
| `--sassify` | Include Sass boilerplate |
| `--woocommerce` | Include WooCommerce boilerplate |
| `--force` | Overwrite existing files |

```bash
wp scaffold _s my-theme --theme_name="My Theme" --author="John Doe"
wp scaffold _s my-theme --activate --sassify
wp scaffold _s my-theme --woocommerce
```

---

## wp language

Installs, activates, and manages language packs for core, plugins, and themes.

### wp language core

Manages core WordPress language packs.

Subcommands: `install`, `activate`, `is-installed`, `list`, `uninstall`, `update`.

```
wp language core install <language>... [--activate]
wp language core activate <language>
wp language core is-installed <language>
wp language core list [--field=<field>] [--fields=<fields>] [--format=<format>]
wp language core uninstall <language>...
wp language core update [--dry-run]
```

| Option | Description |
|--------|-------------|
| `<language>` | Language code (e.g., nl_NL, fr_FR, de_DE) |
| `--activate` | Activate after installing |
| `--field=<field>` | Return a single field |
| `--fields=<fields>` | Comma-separated: language, english_name, native_name, status, update, updated |
| `--format=<format>` | table, csv, json, yaml |
| `--dry-run` | Preview updates without applying |

```bash
# Install a language pack
wp language core install nl_NL
wp language core install nl_NL --activate

# Activate a language (set site language)
wp language core activate nl_NL

# Check if installed
wp language core is-installed nl_NL && echo "Installed"

# List available languages
wp language core list
wp language core list --format=json
wp language core list --fields=language,english_name,status

# Uninstall a language
wp language core uninstall nl_NL

# Update all core language packs
wp language core update
wp language core update --dry-run
```

### wp language plugin

Manages plugin language packs.

Subcommands: `install`, `is-installed`, `list`, `uninstall`, `update`.

```
wp language plugin install <plugin> <language>...
wp language plugin is-installed <plugin> <language>
wp language plugin list <plugin> [--field=<field>] [--fields=<fields>] [--format=<format>]
    [--all]
wp language plugin uninstall <plugin> <language>...
wp language plugin update [<plugin>...] [--all] [--dry-run]
```

```bash
# Install plugin translations
wp language plugin install woocommerce nl_NL
wp language plugin install hello-dolly fr_FR de_DE

# Check if installed
wp language plugin is-installed woocommerce nl_NL

# List available translations for a plugin
wp language plugin list woocommerce
wp language plugin list --all

# Uninstall plugin translations
wp language plugin uninstall woocommerce nl_NL

# Update all plugin translations
wp language plugin update --all
wp language plugin update woocommerce --dry-run
```

### wp language theme

Manages theme language packs.

Subcommands: `install`, `is-installed`, `list`, `uninstall`, `update`.

```
wp language theme install <theme> <language>...
wp language theme is-installed <theme> <language>
wp language theme list <theme> [--field=<field>] [--fields=<fields>] [--format=<format>]
    [--all]
wp language theme uninstall <theme> <language>...
wp language theme update [<theme>...] [--all] [--dry-run]
```

```bash
# Install theme translations
wp language theme install flavor nl_NL
wp language theme install flavor fr_FR de_DE

# Check if installed
wp language theme is-installed flavor nl_NL

# List available translations for a theme
wp language theme list flavor

# Uninstall theme translations
wp language theme uninstall flavor nl_NL

# Update all theme translations
wp language theme update --all
```

---

## wp i18n

Provides internationalization tools for WordPress projects.

### wp i18n make-pot

Creates a POT (Portable Object Template) file for a WordPress project.

```
wp i18n make-pot <source> [<destination>] [--slug=<slug>]
    [--domain=<domain>] [--ignore-domain] [--merge[=<paths>]]
    [--subtract=<paths>] [--subtract-and-merge[=<paths>]]
    [--include=<paths>] [--exclude=<paths>] [--headers=<headers>]
    [--location] [--skip-js] [--skip-php] [--skip-blade]
    [--skip-block-json] [--skip-theme-json] [--skip-audit]
    [--file-comment=<comment>] [--package-name=<name>]
```

| Option | Description |
|--------|-------------|
| `<source>` | Directory to scan for translatable strings |
| `[<destination>]` | Output POT file path (default: `<source>/<domain>.pot`) |
| `--slug=<slug>` | Plugin or theme slug |
| `--domain=<domain>` | Text domain to extract |
| `--ignore-domain` | Extract all strings regardless of domain |
| `--merge[=<paths>]` | Merge existing POT files |
| `--subtract=<paths>` | Subtract strings from existing POT file |
| `--include=<paths>` | Only include specific files/dirs (comma-separated) |
| `--exclude=<paths>` | Exclude specific files/dirs (comma-separated) |
| `--headers=<headers>` | JSON-encoded headers |
| `--skip-js` | Skip JavaScript files |
| `--skip-php` | Skip PHP files |
| `--skip-blade` | Skip Blade template files |
| `--skip-block-json` | Skip block.json files |
| `--skip-theme-json` | Skip theme.json files |
| `--skip-audit` | Skip string auditing |
| `--file-comment=<comment>` | File comment header |
| `--package-name=<name>` | Package name header |

```bash
# Generate POT for a plugin
wp i18n make-pot wp-content/plugins/my-plugin
wp i18n make-pot wp-content/plugins/my-plugin languages/my-plugin.pot

# Generate POT for a theme
wp i18n make-pot wp-content/themes/my-theme

# Exclude specific directories
wp i18n make-pot . languages/my-plugin.pot --exclude=vendor,node_modules

# Skip JavaScript files
wp i18n make-pot . languages/my-plugin.pot --skip-js

# Merge with existing POT
wp i18n make-pot . languages/my-plugin.pot --merge=languages/my-plugin.pot

# Include specific domain only
wp i18n make-pot . --domain=my-plugin
```

### wp i18n make-mo

Creates MO (Machine Object) files from PO files.

```
wp i18n make-mo <source> [<destination>]
```

| Option | Description |
|--------|-------------|
| `<source>` | PO file or directory containing PO files |
| `[<destination>]` | Output directory (default: same as source) |

```bash
# Compile a single PO file
wp i18n make-mo languages/my-plugin-nl_NL.po

# Compile all PO files in a directory
wp i18n make-mo languages/

# Compile to a different directory
wp i18n make-mo languages/ build/languages/
```

### wp i18n make-php

Creates PHP translation files from PO files (WordPress 6.5+).

```
wp i18n make-php <source> [<destination>]
```

```bash
# Generate PHP translations from PO files
wp i18n make-php languages/
wp i18n make-php languages/my-plugin-nl_NL.po
wp i18n make-php languages/ build/languages/
```

### wp i18n make-json

Creates JSON translation files from a PO file for use with JavaScript.

```
wp i18n make-json <source> [<destination>] [--no-purge]
    [--update-mo-files] [--pretty-print]
```

| Option | Description |
|--------|-------------|
| `<source>` | PO file or directory |
| `[<destination>]` | Output directory |
| `--no-purge` | Keep extracted strings in PO file |
| `--update-mo-files` | Regenerate MO files after extraction |
| `--pretty-print` | Format JSON output for readability |

```bash
# Generate JSON files from PO files
wp i18n make-json languages/
wp i18n make-json languages/my-plugin-nl_NL.po

# Keep strings in PO file
wp i18n make-json languages/ --no-purge

# Pretty-print JSON output
wp i18n make-json languages/ --pretty-print
```

### wp i18n update-po

Updates PO files from a POT file.

```
wp i18n update-po <source> [<destination>...]
```

| Option | Description |
|--------|-------------|
| `<source>` | POT file to use as source |
| `[<destination>...]` | PO files to update (default: all in same directory) |

```bash
# Update all PO files from POT
wp i18n update-po languages/my-plugin.pot

# Update specific PO file
wp i18n update-po languages/my-plugin.pot languages/my-plugin-nl_NL.po
```

---

## wp package

Manages WP-CLI packages (community commands installed via Composer).

### wp package list

Lists installed WP-CLI packages.

```
wp package list [--fields=<fields>] [--format=<format>]
```

| Option | Description |
|--------|-------------|
| `--fields=<fields>` | Comma-separated: name, authors, version, update, update_version, description |
| `--format=<format>` | table, csv, json, yaml |

```bash
wp package list
wp package list --format=json
wp package list --fields=name,version,update
```

### wp package install

Installs a WP-CLI package.

```
wp package install <name|git|path|zip> [--insecure]
```

| Option | Description |
|--------|-------------|
| `<name\|git\|path\|zip>` | Packagist name, Git URL, directory path, or ZIP URL |
| `--insecure` | Retry download without certificate verification |

```bash
# Install from Packagist
wp package install wp-cli/doctor-command

# Install from Git URL
wp package install git@github.com:wp-cli/doctor-command.git

# Install from a local path
wp package install /path/to/my-package

# Install from a ZIP URL
wp package install https://github.com/wp-cli/doctor-command/archive/master.zip
```

### wp package uninstall

Uninstalls a WP-CLI package.

```
wp package uninstall <name>
```

```bash
wp package uninstall wp-cli/doctor-command
```

### wp package update

Updates installed WP-CLI packages to their latest versions.

```
wp package update
```

```bash
wp package update
```

### wp package browse

Browses available WP-CLI packages.

```
wp package browse [--fields=<fields>] [--format=<format>]
```

```bash
wp package browse
wp package browse --format=json
wp package browse --fields=name,description
```

### wp package path

Gets the path to an installed WP-CLI package or the package directory.

```
wp package path [<name>]
```

```bash
wp package path
wp package path wp-cli/doctor-command
```

---

## Common Workflows

### Plugin Development Cycle

```bash
# Scaffold a new plugin with tests
wp scaffold plugin my-plugin --plugin_name="My Plugin" --ci=github --activate

# Generate custom post type and taxonomy
wp scaffold post-type book --label=Book --plugin=my-plugin
wp scaffold taxonomy genre --post_types=book --label=Genre --plugin=my-plugin

# Generate a Gutenberg block
wp scaffold block featured-book --title="Featured Book" --plugin=my-plugin

# Create translation template
wp i18n make-pot wp-content/plugins/my-plugin languages/my-plugin.pot
```

### Theme Development Cycle

```bash
# Create a starter theme
wp scaffold _s my-theme --theme_name="My Theme" --sassify --activate

# Or create a child theme
wp scaffold child-theme my-child --parent_theme=flavor --activate

# Set up test files
wp scaffold theme-tests my-theme --ci=github
```

### Translation Workflow

```bash
# Extract translatable strings
wp i18n make-pot wp-content/plugins/my-plugin languages/my-plugin.pot

# After translators provide PO files, compile them
wp i18n make-mo languages/
wp i18n make-json languages/ --no-purge

# Update PO files after code changes
wp i18n update-po languages/my-plugin.pot
```

### Bulk Update Workflow

```bash
# Backup database first
wp db export pre-update-$(date +%Y%m%d).sql

# Check what will be updated
wp plugin update --all --dry-run
wp theme update --all --dry-run
wp language core update --dry-run

# Execute updates
wp plugin update --all
wp theme update --all
wp language core update
wp language plugin update --all
wp language theme update --all

# Verify plugin integrity after update
wp plugin verify-checksums --all
```

### Security Audit

```bash
# Verify all plugin checksums against wordpress.org
wp plugin verify-checksums --all --strict

# Verify core checksums
wp core verify-checksums

# List all active plugins
wp plugin list --status=active --fields=name,version,update

# Check for available updates
wp plugin update --all --dry-run
wp theme update --all --dry-run
```
