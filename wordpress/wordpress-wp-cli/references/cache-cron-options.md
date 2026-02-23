# WordPress WP-CLI: Cache, Transients, Cron, Rewrite, Options & CLI Reference

## Object Cache -- `wp cache`

Manages the WordPress Object Cache. By default the Object Cache exists only in PHP memory for the duration of a single request. Install a persistent cache drop-in (Redis, Memcached) for cross-request persistence.

### Add a Cache Value

```bash
wp cache add my_key "my_value"
wp cache add my_key "my_value" my_group
wp cache add my_key "my_value" my_group 3600
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Cache key (required) |
| `<value>` | Value to store (required) |
| `[<group>]` | Cache group (default: default) |
| `[<expiration>]` | Expiration time in seconds (default: 0, no expiry) |

Fails if the key already exists. Use `wp cache set` to overwrite regardless.

### Set a Cache Value

```bash
wp cache set my_key "my_value"
wp cache set my_key "my_value" my_group
wp cache set my_key "my_value" my_group 3600
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Cache key (required) |
| `<value>` | Value to store (required) |
| `[<group>]` | Cache group (default: default) |
| `[<expiration>]` | Expiration time in seconds (default: 0, no expiry) |

Sets the value regardless of whether the key already exists.

### Get a Cache Value

```bash
wp cache get my_key
wp cache get my_key my_group
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Cache key (required) |
| `[<group>]` | Cache group (default: default) |

### Delete a Cache Value

```bash
wp cache delete my_key
wp cache delete my_key my_group
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Cache key (required) |
| `[<group>]` | Cache group (default: default) |

### Replace a Cache Value

```bash
wp cache replace my_key "new_value"
wp cache replace my_key "new_value" my_group
wp cache replace my_key "new_value" my_group 3600
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Cache key (required) |
| `<value>` | New value to store (required) |
| `[<group>]` | Cache group (default: default) |
| `[<expiration>]` | Expiration time in seconds (default: 0, no expiry) |

Fails if the key does not already exist. Use `wp cache set` to create or overwrite.

### Increment a Cache Value

```bash
wp cache incr my_counter
wp cache incr my_counter 5
wp cache incr my_counter 1 my_group
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Cache key (required) |
| `[<offset>]` | Amount to increment by (default: 1) |
| `[<group>]` | Cache group (default: default) |

### Decrement a Cache Value

```bash
wp cache decr my_counter
wp cache decr my_counter 5
wp cache decr my_counter 1 my_group
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Cache key (required) |
| `[<offset>]` | Amount to decrement by (default: 1) |
| `[<group>]` | Cache group (default: default) |

### Flush the Entire Object Cache

```bash
wp cache flush
```

Removes all items from the object cache. On sites using a persistent cache drop-in this clears the external store (Redis, Memcached).

### Flush a Cache Group

```bash
wp cache flush-group my_group
```

| Argument / Option | Description |
|-------------------|-------------|
| `<group>` | Cache group to flush (required) |

Requires the cache back-end to support group flushing. Use `wp cache supports flush-group` to check.

### Check Cache Feature Support

```bash
wp cache supports flush-group
wp cache supports add_multiple
wp cache supports get_multiple
wp cache supports delete_multiple
wp cache supports set_multiple
```

| Argument / Option | Description |
|-------------------|-------------|
| `<feature>` | Feature name to check (required) |

Returns exit code 0 if supported, 1 if not.

### Determine Cache Type

```bash
wp cache type
```

Outputs the type of object cache in use (e.g., "Default" for the built-in PHP memory cache, or the name of a persistent drop-in like "Redis" or "Memcached").

---

## Transients -- `wp transient`

Manages WordPress transients. On a single site without a persistent object cache, transients are stored in the `wp_options` table. On multisite, site transients go to `wp_options` and network transients to `wp_sitemeta`. With a persistent object cache enabled, transients wrap the Object Cache API directly.

### Set a Transient

```bash
wp transient set my_transient "my_value"
wp transient set my_transient "my_value" 3600
wp transient set my_transient "my_value" 86400 --network
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Transient key (required) |
| `<value>` | Transient value (required) |
| `[<expiration>]` | Expiration time in seconds (default: 0, no expiry) |
| `--network` | Set a network-wide transient (multisite only) |

### Get a Transient

```bash
wp transient get my_transient
wp transient get my_transient --format=json
wp transient get my_transient --network
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Transient key (required) |
| `--format=<format>` | Output format: table, csv, json, yaml (default: table) |
| `--network` | Get a network-wide transient (multisite only) |

### Delete Transients

```bash
# Delete a specific transient
wp transient delete my_transient

# Delete a specific network transient
wp transient delete my_transient --network

# Delete all transients
wp transient delete --all

# Delete only expired transients
wp transient delete --expired

# Delete all network transients
wp transient delete --network --all
```

| Argument / Option | Description |
|-------------------|-------------|
| `[<key>]` | Transient key to delete |
| `--network` | Target network-wide transients (multisite only) |
| `--all` | Delete all transients |
| `--expired` | Delete only expired transients |

### List Transients

```bash
wp transient list
wp transient list --search="my_*"
wp transient list --exclude="cache_*"
wp transient list --network
wp transient list --format=json
wp transient list --fields=name,value,expiration
wp transient list --unmatched
```

| Option | Description |
|--------|-------------|
| `--search=<pattern>` | Search pattern using SQL LIKE syntax |
| `--exclude=<pattern>` | Exclude pattern using SQL LIKE syntax |
| `--network` | List network-wide transients (multisite only) |
| `--unmatched` | List transients that are not matched by `--search` |
| `--format=<format>` | Output format: table, csv, json, count, yaml (default: table) |
| `--fields=<fields>` | Comma-separated fields to display |

### Determine Transient Type

```bash
wp transient type
```

Outputs whether transients are stored using Options (database) or the Object Cache (persistent cache drop-in).

---

## WP-Cron -- `wp cron`

Manages WordPress scheduled events and the WP-Cron system.

### Test WP-Cron System

```bash
wp cron test
```

Tests whether the WP-Cron spawning system is working correctly. Returns success if WP-Cron can spawn, or an error message describing the problem.

### List Scheduled Cron Events

```bash
wp cron event list
wp cron event list --fields=hook,next_run_gmt,next_run_relative,recurrence
wp cron event list --field=hook
wp cron event list --format=json
wp cron event list --format=csv
```

| Option | Description |
|--------|-------------|
| `--fields=<fields>` | Comma-separated fields: hook, next_run_gmt, next_run_relative, recurrence |
| `--field=<field>` | Print a single field value |
| `--format=<format>` | Output format: table, csv, json, count, yaml (default: table) |

### Run Cron Events

```bash
# Run a specific event by hook name
wp cron event run my_custom_hook

# Run multiple events
wp cron event run my_hook_one my_hook_two

# Run all events that are due now
wp cron event run --due-now

# Run all scheduled events regardless of schedule
wp cron event run --all
```

| Argument / Option | Description |
|-------------------|-------------|
| `[<hook>...]` | One or more event hooks to run |
| `--due-now` | Run all events due at or before the current time |
| `--all` | Run all events regardless of their schedule |

### Schedule a Cron Event

```bash
# Schedule a one-time event to run now
wp cron event schedule my_hook

# Schedule a one-time event at a specific time
wp cron event schedule my_hook "2025-01-15 10:00:00"

# Schedule a recurring event
wp cron event schedule my_hook now hourly
wp cron event schedule my_hook "+1 hour" daily
wp cron event schedule my_hook "2025-01-15 00:00:00" twicedaily
```

| Argument / Option | Description |
|-------------------|-------------|
| `<hook>` | Event hook name (required) |
| `[<next-run>]` | Next run time (Unix timestamp, date string, or relative like "+1 hour"; default: now) |
| `[<recurrence>]` | Recurrence schedule name (e.g., hourly, twicedaily, daily, weekly). Omit for one-time events |
| `--<field>=<value>` | Arguments to pass to the hook callback |

### Delete Cron Events

```bash
# Delete all events for a specific hook
wp cron event delete my_hook

# Delete events for multiple hooks
wp cron event delete my_hook_one my_hook_two

# Delete all cron events
wp cron event delete --all
```

| Argument / Option | Description |
|-------------------|-------------|
| `<hook>...` | One or more event hooks to delete |
| `--all` | Delete all cron events |

### Unschedule a Specific Cron Event

```bash
# Unschedule a specific instance of an event
wp cron event unschedule my_hook

# Unschedule all instances of an event
wp cron event unschedule my_hook --all
```

| Argument / Option | Description |
|-------------------|-------------|
| `<hook>` | Event hook name (required) |
| `--all` | Unschedule all instances of this hook |

### List Registered Cron Schedules

```bash
wp cron schedule list
wp cron schedule list --fields=name,display,interval
wp cron schedule list --field=name
wp cron schedule list --format=json
```

| Option | Description |
|--------|-------------|
| `--fields=<fields>` | Comma-separated fields: name, display, interval |
| `--field=<field>` | Print a single field value |
| `--format=<format>` | Output format: table, csv, json, count, yaml (default: table) |

Default WordPress schedules: hourly (3600s), twicedaily (43200s), daily (86400s), weekly (604800s).

---

## Rewrite Rules -- `wp rewrite`

Manages WordPress rewrite rules and permalink structures.

### Flush Rewrite Rules

```bash
# Soft flush (regenerates rules in the database)
wp rewrite flush

# Hard flush (also regenerates .htaccess or web.config)
wp rewrite flush --hard
```

| Option | Description |
|--------|-------------|
| `--hard` | Also update .htaccess (Apache) or web.config (IIS) with rewrite rules |

Use `--hard` after changing permalink structure or when server-level rules need updating.

### List Rewrite Rules

```bash
# List all rewrite rules
wp rewrite list

# List rules matching a URL
wp rewrite list --match="/2025/01/my-post/"

# Filter by source (plugin, theme, etc.)
wp rewrite list --source=post

# Custom fields and format
wp rewrite list --fields=match,query,source
wp rewrite list --format=json
wp rewrite list --format=csv
```

| Option | Description |
|--------|-------------|
| `--match=<url>` | Show rules matching a specific URL path |
| `--source=<source>` | Filter by rule source |
| `--fields=<fields>` | Comma-separated fields: match, query, source |
| `--field=<field>` | Print a single field value |
| `--format=<format>` | Output format: table, csv, json, count, yaml (default: table) |

### Update Permalink Structure

```bash
# Set to post name (most common)
wp rewrite structure '/%postname%/'

# Set to date and name
wp rewrite structure '/%year%/%monthnum%/%postname%/'

# Set to category and name
wp rewrite structure '/%category%/%postname%/'

# Set custom category and tag bases
wp rewrite structure '/%postname%/' --category-base=topics --tag-base=labels

# Hard flush after updating
wp rewrite structure '/%postname%/' --hard
```

| Argument / Option | Description |
|-------------------|-------------|
| `<permastruct>` | New permalink structure (required) |
| `--category-base=<base>` | Set the category base URL segment |
| `--tag-base=<base>` | Set the tag base URL segment |
| `--hard` | Also update .htaccess or web.config |

Common permalink structures:

| Structure | Example URL |
|-----------|-------------|
| `/%postname%/` | `/my-sample-post/` |
| `/%year%/%monthnum%/%postname%/` | `/2025/01/my-sample-post/` |
| `/%category%/%postname%/` | `/tutorials/my-sample-post/` |
| `/%year%/%monthnum%/%day%/%postname%/` | `/2025/01/15/my-sample-post/` |
| `/%post_id%/%postname%/` | `/123/my-sample-post/` |

---

## Options -- `wp option`

Manages WordPress options (settings stored in the `wp_options` table).

### Get an Option

```bash
wp option get siteurl
wp option get home
wp option get blogname
wp option get active_plugins --format=json
wp option get permalink_structure
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Option name (required) |
| `--format=<format>` | Output format: var_export, json, yaml (default: var_export for complex values) |

### Update an Option

```bash
# Update simple string values
wp option update blogname "My New Site Name"
wp option update blogdescription "Just another WordPress site"
wp option update admin_email "new-admin@example.com"
wp option update timezone_string "America/New_York"

# Update with autoload control
wp option update my_option "value" --autoload=no

# Update with JSON input for complex values
wp option update my_complex_option '{"key":"value","nested":{"a":1}}' --format=json

# Update permalink structure
wp option update permalink_structure '/%postname%/'
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Option name (required) |
| `[<value>]` | New option value. If omitted, reads from STDIN |
| `--format=<format>` | Input format: plaintext, json (default: plaintext) |
| `--autoload=<autoload>` | Set autoload: yes, no |

### Add an Option

```bash
wp option add my_option "my_value"
wp option add my_option "my_value" --autoload=no
wp option add my_complex_option '{"setting":true}' --format=json
wp option add my_option "value" --autoload=yes
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Option name (required) |
| `[<value>]` | Option value. If omitted, reads from STDIN |
| `--format=<format>` | Input format: plaintext, json (default: plaintext) |
| `--autoload=<autoload>` | Set autoload: yes, no |

### Delete Options

```bash
wp option delete my_option
wp option delete my_option_1 my_option_2 my_option_3
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>...` | One or more option names to delete (required) |

### List Options

```bash
# List all options
wp option list

# Search for options by name pattern
wp option list --search="siteurl"
wp option list --search="woocommerce_*"
wp option list --search="active_*"

# Exclude options matching a pattern
wp option list --exclude="_transient_*"

# Filter by autoload status
wp option list --autoload=on
wp option list --autoload=off

# Include or exclude transients
wp option list --transients
wp option list --no-transients

# List unregistered options
wp option list --unregistered

# Control output fields and format
wp option list --fields=option_name,option_value,autoload
wp option list --format=json
wp option list --format=csv

# Sort results
wp option list --orderby=option_name --order=ASC
wp option list --orderby=option_id --order=DESC
```

| Option | Description |
|--------|-------------|
| `--search=<pattern>` | Search pattern using SQL LIKE syntax |
| `--exclude=<pattern>` | Exclude pattern using SQL LIKE syntax |
| `--autoload=<value>` | Filter by autoload value: on, off |
| `--transients` | List only transient options |
| `--no-transients` | Exclude transient options |
| `--unregistered` | List options not registered with `register_setting()` |
| `--field=<field>` | Print a single field value |
| `--fields=<fields>` | Comma-separated fields: option_name, option_value, autoload |
| `--format=<format>` | Output format: table, csv, json, count, yaml (default: table) |
| `--orderby=<field>` | Sort by field: option_id, option_name, option_value |
| `--order=<order>` | Sort direction: ASC, DESC |

### Patch a Nested Option Value

```bash
# Update a nested value in a serialized option
wp option patch update my_option key1 "new_value"
wp option patch update my_option key1 key2 "deep_value"

# Insert a new nested key
wp option patch insert my_option new_key "new_value"

# Delete a nested key
wp option patch delete my_option key_to_remove

# Patch with JSON format
wp option patch update my_option settings '{"enabled":true}' --format=json
```

| Argument / Option | Description |
|-------------------|-------------|
| `<action>` | Patch action: update, insert, delete (required) |
| `<key>` | Option name (required) |
| `<key-path>...` | Path to the nested value (required, one or more keys) |
| `[<value>]` | New value for update/insert actions |
| `--format=<format>` | Input format: plaintext, json (default: plaintext) |

### Pluck a Nested Option Value

```bash
# Get a nested value from a serialized option
wp option pluck active_plugins 0
wp option pluck my_option settings enabled
wp option pluck my_option key1 key2 --format=json
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Option name (required) |
| `<key-path>...` | Path to the nested value (required, one or more keys) |
| `--format=<format>` | Output format: var_export, json, yaml |

### Get Autoload Value

```bash
wp option get-autoload my_option
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Option name (required) |

Outputs the autoload value for the specified option.

### Set Autoload Value

```bash
wp option set-autoload my_option on
wp option set-autoload my_heavy_option off
wp option set-autoload my_option yes
wp option set-autoload my_option no
```

| Argument / Option | Description |
|-------------------|-------------|
| `<key>` | Option name (required) |
| `<autoload>` | Autoload value: on, off, yes, no (required) |

Setting autoload to `off` / `no` prevents the option from being loaded on every page request, which can improve performance for large or rarely-used options.

### Common WordPress Options

| Option Name | Description |
|-------------|-------------|
| `siteurl` | WordPress address (URL where core files reside) |
| `home` | Site address (URL visitors use) |
| `blogname` | Site title |
| `blogdescription` | Site tagline |
| `admin_email` | Administrator email address |
| `date_format` | Date format string |
| `time_format` | Time format string |
| `timezone_string` | Timezone (e.g., America/New_York) |
| `permalink_structure` | Permalink format (e.g., /%postname%/) |
| `posts_per_page` | Number of posts per page |
| `default_role` | Default role for new users |
| `active_plugins` | Array of active plugin paths |
| `template` | Active parent theme directory name |
| `stylesheet` | Active child theme directory name |

---

## WP-CLI Itself -- `wp cli`

Commands for managing WP-CLI configuration, updates, and environment.

### Show WP-CLI Version

```bash
wp cli version
```

Displays the installed WP-CLI version string (e.g., `WP-CLI 2.11.0`).

### Show WP-CLI Environment Info

```bash
wp cli info
wp cli info --format=json
```

| Option | Description |
|--------|-------------|
| `--format=<format>` | Output format: list, json (default: list) |

Displays OS, shell, PHP binary, PHP version, php.ini path, MySQL details, WP-CLI root directory, WP-CLI packages directory, WP-CLI configuration, and more.

### Check for WP-CLI Updates

```bash
wp cli check-update
wp cli check-update --patch
wp cli check-update --minor
wp cli check-update --major
wp cli check-update --field=version
wp cli check-update --fields=version,update_type,package_url
wp cli check-update --format=json
```

| Option | Description |
|--------|-------------|
| `--patch` | Only check for patch updates |
| `--minor` | Only check for minor updates |
| `--major` | Only check for major updates |
| `--field=<field>` | Print a single field value |
| `--fields=<fields>` | Comma-separated fields to display |
| `--format=<format>` | Output format: table, csv, json, count, yaml (default: table) |

### Update WP-CLI

```bash
# Update to latest stable
wp cli update

# Update to latest patch version
wp cli update --patch

# Update to latest minor version
wp cli update --minor

# Update to nightly build
wp cli update --nightly

# Update to latest stable (explicit)
wp cli update --stable

# Skip confirmation
wp cli update --yes

# Skip certificate verification
wp cli update --insecure
```

| Option | Description |
|--------|-------------|
| `--patch` | Update to the latest patch version |
| `--minor` | Update to the latest minor version |
| `--nightly` | Update to the nightly build |
| `--stable` | Update to the latest stable release |
| `--insecure` | Retry without certificate verification on HTTPS failure |
| `--yes` | Skip the confirmation prompt |

### Check if a Command Exists

```bash
wp cli has-command "post list"
wp cli has-command "wc product list"
wp cli has-command "cache flush-group"
```

| Argument / Option | Description |
|-------------------|-------------|
| `<command-name>` | Command name to check, in quotes (required) |

Returns exit code 0 if the command exists, 1 if not. Useful in scripts to check for optional packages.

### Manage CLI Aliases

Aliases allow running WP-CLI commands against remote sites or predefined configurations.

```bash
# List all aliases
wp cli alias list
wp cli alias list --format=json

# Add an alias
wp cli alias add @prod --set-ssh=user@prod.example.com --set-path=/var/www/html
wp cli alias add @staging --set-ssh=user@staging.example.com --set-path=/var/www/staging
wp cli alias add @local --set-path=/var/www/local-site
wp cli alias add @dev --set-url=http://dev.local --set-path=/home/user/sites/dev

# Add alias to global config
wp cli alias add @prod --set-ssh=user@prod.example.com --config=global

# Add alias to project config
wp cli alias add @prod --set-ssh=user@prod.example.com --config=project

# Add a group alias (references other aliases)
wp cli alias add @all --grouping=@prod,@staging

# Get a specific alias
wp cli alias get @prod
wp cli alias get @prod --format=json

# Update an alias
wp cli alias update @prod --set-ssh=newuser@prod.example.com
wp cli alias update @prod --set-path=/new/path

# Delete an alias
wp cli alias delete @prod
wp cli alias delete @staging --config=global

# Check if an alias is a group alias
wp cli alias is-group @all && echo "Group alias" || echo "Single alias"
```

| Subcommand | Description |
|------------|-------------|
| `list` | List all configured aliases |
| `add <key>` | Add a new alias |
| `get <key>` | Display a specific alias |
| `update <key>` | Update an existing alias |
| `delete <key>` | Delete an alias |
| `is-group <key>` | Check if an alias is a group alias (exit code 0 if group) |

Alias options for `add` and `update`:

| Option | Description |
|--------|-------------|
| `--set-user=<user>` | WordPress user to run commands as |
| `--set-url=<url>` | WordPress site URL |
| `--set-path=<path>` | Path to WordPress installation |
| `--set-ssh=<ssh>` | SSH connection string (user@host or user@host:port) |
| `--set-http=<http>` | HTTP connection string |
| `--grouping=<aliases>` | Comma-separated list of alias references for group alias |
| `--config=<scope>` | Config file scope: global, project (default: project) |

Once defined, use aliases by prefixing commands:

```bash
wp @prod core version
wp @staging plugin list
wp @all option get siteurl
```

### Clear WP-CLI Internal Cache

```bash
wp cli cache clear
```

Removes all cached data used by WP-CLI internally (checksums, update check results, etc.).

### Prune WP-CLI Internal Cache

```bash
wp cli cache prune
```

Removes expired entries from the WP-CLI internal cache while keeping valid cached data.

### Dump Command Tree

```bash
wp cli cmd-dump
wp cli cmd-dump > commands.json
```

Outputs the full WP-CLI command tree as JSON. Useful for introspection, building documentation, or verifying installed commands.

### Dump Parameter Configuration

```bash
wp cli param-dump
wp cli param-dump > params.json
```

Outputs global parameter configuration as JSON (all `--*` flags that WP-CLI accepts).

### Generate Shell Completions

```bash
wp cli completions --line="wp plugin " --point=10
wp cli completions --line="wp core " --point=8
```

| Option | Description |
|--------|-------------|
| `--line=<line>` | The current command line input |
| `--point=<point>` | The cursor position within the command line (character index) |

Used internally by shell completion scripts. Typically not called directly by users.
