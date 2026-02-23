# WordPress WP-CLI: Core, Config & Database Reference

## WordPress Core — `wp core`

### Check for Updates

```bash
wp core check-update
wp core check-update --minor
wp core check-update --major
wp core check-update --field=version
wp core check-update --fields=version,update_type,package_url
wp core check-update --format=json
```

| Option | Description |
|--------|-------------|
| `--minor` | Only show updates within the current major version |
| `--major` | Only show updates for major versions |
| `--field=<field>` | Print a single field value |
| `--fields=<fields>` | Comma-separated fields to display |
| `--format=<format>` | Output format: table, csv, json, count, yaml (default: table) |

### Download Core Files

```bash
wp core download
wp core download --version=6.7
wp core download --locale=de_DE
wp core download --path=/var/www/html/wordpress
wp core download --force
wp core download --skip-content
wp core download --version=nightly --insecure
```

| Option | Description |
|--------|-------------|
| `--path=<path>` | Specify the install directory |
| `--locale=<locale>` | Select language (default: en_US) |
| `--version=<version>` | Select version (default: latest stable) |
| `--force` | Overwrite existing files |
| `--skip-content` | Download without default themes and plugins |
| `--insecure` | Retry without certificate verification on HTTPS failure |

### Install WordPress

```bash
# Standard installation
wp core install \
  --url="https://example.com" \
  --title="My Site" \
  --admin_user="admin" \
  --admin_password="secure_password" \
  --admin_email="admin@example.com"

# Install without sending notification email
wp core install \
  --url="https://example.com" \
  --title="My Site" \
  --admin_user="admin" \
  --admin_password="secure_password" \
  --admin_email="admin@example.com" \
  --skip-email
```

| Option | Required | Description |
|--------|----------|-------------|
| `--url=<url>` | Yes | Site URL |
| `--title=<title>` | Yes | Site title |
| `--admin_user=<username>` | Yes | Admin username |
| `--admin_password=<password>` | Yes | Admin password |
| `--admin_email=<email>` | Yes | Admin email |
| `--skip-email` | No | Skip sending the new admin email notification |

### Check if Installed

```bash
wp core is-installed
wp core is-installed --network
```

Returns exit code 0 if installed, 1 if not. Use `--network` to check multisite.

### Update WordPress

```bash
# Update to latest version
wp core update

# Update to latest minor version only (security patches)
wp core update --minor

# Update to a specific version
wp core update --version=6.7.1

# Force reinstall current version
wp core update --version=6.7.1 --force

# Update with specific locale
wp core update --locale=de_DE

# Skip certificate verification
wp core update --insecure
```

| Option | Description |
|--------|-------------|
| `--minor` | Only update to latest minor version within current major |
| `--version=<version>` | Update to a specific version |
| `--force` | Update even if installed version is greater than target |
| `--locale=<locale>` | Select language |
| `--insecure` | Retry without certificate verification on HTTPS failure |

### Update Database

```bash
wp core update-db
wp core update-db --network
wp core update-db --dry-run
```

| Option | Description |
|--------|-------------|
| `--network` | Update databases for all sites in a multisite network |
| `--dry-run` | Show changes without executing |

### Verify Checksums

```bash
wp core verify-checksums
wp core verify-checksums --version=6.7 --locale=en_US
wp core verify-checksums --insecure
```

| Option | Description |
|--------|-------------|
| `--version=<version>` | Verify against a specific WordPress version |
| `--locale=<locale>` | Verify against a specific locale |
| `--insecure` | Retry without certificate verification on HTTPS failure |

### Get Version

```bash
wp core version
wp core version --extra
```

Use `--extra` to display extended version information including database revision and TinyMCE version.

### Convert to Multisite

```bash
wp core multisite-convert
wp core multisite-convert --title="My Network"
wp core multisite-convert --base="/"
wp core multisite-convert --subdomains
```

| Option | Description |
|--------|-------------|
| `--title=<title>` | Title of the new network |
| `--base=<url-path>` | Base URL path for the network (default: /) |
| `--subdomains` | Use subdomains instead of subdirectories for sites |

### Multisite Install

```bash
wp core multisite-install \
  --url="https://example.com" \
  --title="My Network" \
  --admin_user="admin" \
  --admin_password="secure_password" \
  --admin_email="admin@example.com"

wp core multisite-install \
  --url="https://example.com" \
  --base="/" \
  --subdomains \
  --title="My Network" \
  --admin_user="admin" \
  --admin_password="secure_password" \
  --admin_email="admin@example.com" \
  --skip-email \
  --skip-config
```

| Option | Required | Description |
|--------|----------|-------------|
| `--url=<url>` | Yes | Site URL |
| `--title=<title>` | Yes | Network title |
| `--admin_user=<username>` | Yes | Admin username |
| `--admin_password=<password>` | Yes | Admin password |
| `--admin_email=<email>` | Yes | Admin email |
| `--base=<url-path>` | No | Base URL path (default: /) |
| `--subdomains` | No | Use subdomains instead of subdirectories |
| `--skip-email` | No | Skip sending the admin notification email |
| `--skip-config` | No | Skip adding multisite constants to wp-config.php |

---

## Configuration — `wp config`

### Create wp-config.php

```bash
# Basic creation
wp config create --dbname=wordpress --dbuser=root

# Full options
wp config create \
  --dbname=wordpress \
  --dbuser=root \
  --dbpass="db_password" \
  --dbhost=localhost \
  --dbprefix=wp_ \
  --dbcharset=utf8mb4 \
  --dbcollate=utf8mb4_unicode_ci \
  --locale=en_US

# Create without salt generation (offline use)
wp config create --dbname=wordpress --dbuser=root --skip-salts

# Skip database connection check
wp config create --dbname=wordpress --dbuser=root --skip-check

# Overwrite existing wp-config.php
wp config create --dbname=wordpress --dbuser=root --force

# Add extra PHP code
wp config create --dbname=wordpress --dbuser=root \
  --extra-php <<PHP
define( 'WP_DEBUG', true );
define( 'WP_DEBUG_LOG', true );
PHP

# Custom config file path
wp config create --dbname=wordpress --dbuser=root --config-file=/path/to/wp-config.php
```

| Option | Required | Description |
|--------|----------|-------------|
| `--dbname=<dbname>` | Yes | Database name |
| `--dbuser=<dbuser>` | Yes | Database user |
| `--dbpass=<dbpass>` | No | Database password |
| `--dbhost=<dbhost>` | No | Database host (default: localhost) |
| `--dbprefix=<dbprefix>` | No | Table prefix (default: wp_) |
| `--dbcharset=<dbcharset>` | No | Database character set (default: utf8) |
| `--dbcollate=<dbcollate>` | No | Database collation |
| `--locale=<locale>` | No | WordPress locale (default: en_US) |
| `--extra-php` | No | Extra PHP code to add (read from STDIN) |
| `--skip-salts` | No | Skip generating authentication keys and salts |
| `--skip-check` | No | Skip database connection check |
| `--force` | No | Overwrite existing wp-config.php |
| `--config-file=<path>` | No | Path to wp-config.php file |
| `--insecure` | No | Retry salt API without certificate verification |

### Set a Constant or Variable

```bash
# Set a constant (default type)
wp config set WP_DEBUG true --raw
wp config set WP_DEBUG_LOG true --raw
wp config set WP_MEMORY_LIMIT '256M'
wp config set DISALLOW_FILE_EDIT true --raw

# Set a variable
wp config set table_prefix 'mysite_' --type=variable

# Add new constant (error if exists unless --add is used)
wp config set CUSTOM_CONST 'value' --add

# Control placement relative to anchor
wp config set MY_CONST 'value' --anchor="DB_NAME" --placement=after
wp config set MY_CONST 'value' --anchor="DB_NAME" --placement=before

# Use custom separator
wp config set MY_CONST 'value' --separator=""

# Target custom config file
wp config set WP_DEBUG true --raw --config-file=/path/to/wp-config.php
```

| Option | Description |
|--------|-------------|
| `--add` | Add the constant/variable if it does not exist (no error) |
| `--raw` | Place the value as-is (without wrapping in quotes). Use for booleans and integers |
| `--anchor=<anchor>` | String to anchor the new value near in wp-config.php |
| `--placement=<placement>` | Where to place relative to anchor: before, after (default: before) |
| `--separator=<separator>` | Separator string between anchor and new value (default: single blank line) |
| `--type=<type>` | Type of config value: constant (default), variable |
| `--config-file=<path>` | Path to wp-config.php file |

### Get a Value

```bash
wp config get DB_NAME
wp config get table_prefix --type=variable
wp config get WP_DEBUG --format=json
wp config get DB_HOST --config-file=/path/to/wp-config.php
```

| Option | Description |
|--------|-------------|
| `--type=<type>` | Type: constant, variable |
| `--format=<format>` | Output format (default: var_export) |
| `--config-file=<path>` | Path to wp-config.php file |

### List All Constants and Variables

```bash
wp config list
wp config list --fields=name,value,type
wp config list --format=json
wp config list --strict
wp config list --config-file=/path/to/wp-config.php
```

| Option | Description |
|--------|-------------|
| `--fields=<fields>` | Comma-separated fields to display |
| `--format=<format>` | Output format: table, csv, json, yaml (default: table) |
| `--strict` | Only output values set in wp-config.php (not computed) |
| `--config-file=<path>` | Path to wp-config.php file |

### Delete a Constant or Variable

```bash
wp config delete WP_DEBUG
wp config delete table_prefix --type=variable
wp config delete MY_CONST --config-file=/path/to/wp-config.php
```

| Option | Description |
|--------|-------------|
| `--type=<type>` | Type: constant, variable |
| `--config-file=<path>` | Path to wp-config.php file |

### Check if Exists

```bash
wp config has WP_DEBUG
wp config has table_prefix --type=variable
wp config has MY_CONST --config-file=/path/to/wp-config.php
```

Returns exit code 0 if the constant/variable exists, 1 if not.

| Option | Description |
|--------|-------------|
| `--type=<type>` | Type: constant, variable |
| `--config-file=<path>` | Path to wp-config.php file |

### Check if Truthy

```bash
wp config is-true WP_DEBUG
wp config is-true MY_VAR --type=variable
```

Returns exit code 0 if the value is truthy, 1 if not.

| Option | Description |
|--------|-------------|
| `--type=<type>` | Type: constant, variable |
| `--config-file=<path>` | Path to wp-config.php file |

### Shuffle Authentication Salts

```bash
wp config shuffle-salts
wp config shuffle-salts --force
wp config shuffle-salts --insecure
wp config shuffle-salts --config-file=/path/to/wp-config.php
```

| Option | Description |
|--------|-------------|
| `--force` | Regenerate even if salts already exist |
| `--insecure` | Retry salt API without certificate verification |
| `--config-file=<path>` | Path to wp-config.php file |

### Get Config File Path

```bash
wp config path
```

Outputs the absolute path to the wp-config.php file.

### Edit Config File

```bash
wp config edit
```

Opens wp-config.php in the system editor (uses `$EDITOR` environment variable).

---

## Database — `wp db`

### Create Database

```bash
wp db create
```

Creates the database defined in wp-config.php. Errors if it already exists.

### Drop Database

```bash
wp db drop
wp db drop --yes
```

Deletes the entire database. Use `--yes` to skip the confirmation prompt.

### Reset Database

```bash
wp db reset
wp db reset --yes
```

Removes all tables from the database. Use `--yes` to skip the confirmation prompt.

### Clean Database

```bash
wp db clean
wp db clean --yes
```

Removes all tables matching the configured `$table_prefix`. Use `--yes` to skip confirmation.

### Check Database

```bash
wp db check
wp db check --dbuser=root --dbpass=secret
wp db check --defaults
```

| Option | Description |
|--------|-------------|
| `--dbuser=<user>` | Username to pass to mysqlcheck |
| `--dbpass=<password>` | Password to pass to mysqlcheck |
| `--defaults` | Load default options from my.cnf |

### Optimize Database

```bash
wp db optimize
wp db optimize --dbuser=root --dbpass=secret
```

| Option | Description |
|--------|-------------|
| `--dbuser=<user>` | Username to pass to mysqlcheck |
| `--dbpass=<password>` | Password to pass to mysqlcheck |
| `--defaults` | Load default options from my.cnf |

### Repair Database

```bash
wp db repair
wp db repair --dbuser=root --dbpass=secret
```

| Option | Description |
|--------|-------------|
| `--dbuser=<user>` | Username to pass to mysqlcheck |
| `--dbpass=<password>` | Password to pass to mysqlcheck |
| `--defaults` | Load default options from my.cnf |

### Export Database

```bash
# Export to auto-named file
wp db export

# Export to specific file
wp db export backup.sql

# Export to STDOUT
wp db export -

# Export with drop table statements
wp db export --add-drop-table

# Export specific tables only
wp db export --tables=wp_posts,wp_postmeta

# Export excluding specific tables
wp db export --exclude_tables=wp_comments,wp_commentmeta

# Include tablespaces
wp db export --include-tablespaces

# Porcelain output (only filename)
wp db export --porcelain

# Pass extra arguments to mysqldump
wp db export --extra="--single-transaction --quick"
```

| Option | Description |
|--------|-------------|
| `[<file>]` | Output file path (default: auto-generated name) |
| `--dbuser=<user>` | Username to pass to mysqldump |
| `--dbpass=<password>` | Password to pass to mysqldump |
| `--add-drop-table` | Include DROP TABLE statements |
| `--tables=<tables>` | Comma-separated list of tables to export |
| `--exclude_tables=<tables>` | Comma-separated list of tables to exclude |
| `--include-tablespaces` | Include tablespace information |
| `--porcelain` | Output only the filename |
| `--extra=<extra>` | Extra arguments to pass to mysqldump |
| `--defaults` | Load default options from my.cnf |

### Import Database

```bash
# Import from file
wp db import backup.sql

# Import from STDIN
wp db import -

# Import with custom credentials
wp db import backup.sql --dbuser=root --dbpass=secret

# Skip optimization after import
wp db import backup.sql --skip-optimization
```

| Option | Description |
|--------|-------------|
| `[<file>]` | Import file path (default: STDIN) |
| `--dbuser=<user>` | Username to pass to mysql |
| `--dbpass=<password>` | Password to pass to mysql |
| `--skip-optimization` | Skip running OPTIMIZE TABLE after import |
| `--defaults` | Load default options from my.cnf |

### Execute SQL Query

```bash
# Run inline query
wp db query "SELECT * FROM wp_options WHERE option_name = 'siteurl';"

# Run query from file
wp db query < query.sql

# Count posts
wp db query "SELECT post_type, COUNT(*) FROM wp_posts GROUP BY post_type;"

# Update option directly
wp db query "UPDATE wp_options SET option_value = 'https://newdomain.com' WHERE option_name = 'siteurl';"
```

| Option | Description |
|--------|-------------|
| `[<sql>]` | SQL query to execute (reads STDIN if omitted) |
| `--dbuser=<user>` | Username to pass to mysql |
| `--dbpass=<password>` | Password to pass to mysql |
| `--defaults` | Load default options from my.cnf |

### Search Database

```bash
# Search for a string
wp db search "example.com"

# Search with regex
wp db search "https?://example\.(com|org)" --regex

# Show only one match per table/column
wp db search "old-domain.com" --table_column_once

# Show matches only (no surrounding text)
wp db search "old-domain.com" --matches_only

# Show one result per line
wp db search "old-domain.com" --one_line

# Show stats
wp db search "old-domain.com" --stats

# Context around matches
wp db search "old-domain.com" --before_context=2 --after_context=2

# Search all tables (not just those with WordPress prefix)
wp db search "old-domain.com" --all-tables
wp db search "old-domain.com" --all-tables-with-prefix

# Output to file
wp db search "old-domain.com" --output=results.txt
```

| Option | Description |
|--------|-------------|
| `<search>` | String to search for (required) |
| `--regex` | Interpret search string as a regular expression |
| `--table_column_once` | Output one result per table/column combination |
| `--one_line` | Place each match on a single line |
| `--matches_only` | Show only matching values |
| `--stats` | Display match statistics |
| `--table_column_color=<color>` | Color for table/column header |
| `--output_table_column_color=<color>` | Color for output table/column header |
| `--before_context=<num>` | Lines of context before each match |
| `--after_context=<num>` | Lines of context after each match |
| `--all-tables-with-prefix` | Search all tables with the configured table prefix |
| `--all-tables` | Search all tables in the database |
| `--output=<file>` | Save results to file |

### Database Size

```bash
wp db size
wp db size --human-readable
wp db size --tables
wp db size --format=json
wp db size --size_format=mb
wp db size --scope=all
wp db size --all-tables-with-prefix
wp db size --all-tables
wp db size --decimals=4
wp db size --network
```

| Option | Description |
|--------|-------------|
| `--size_format=<format>` | Size units: b, kb, mb, gb, tb (default: mb) |
| `--tables` | Show size for each table |
| `--human-readable` | Display sizes in human-readable format |
| `--format=<format>` | Output format: table, csv, json, yaml |
| `--scope=<scope>` | Table scope: all, global, ms_global, blog, old |
| `--network` | Include tables for all sites in multisite |
| `--decimals=<num>` | Number of decimal places for size |
| `--all-tables-with-prefix` | Include all tables with the configured prefix |
| `--all-tables` | Include all tables in the database |

### List Tables

```bash
wp db tables
wp db tables --scope=blog
wp db tables --scope=global
wp db tables --all-tables-with-prefix
wp db tables --all-tables
wp db tables --format=csv
wp db tables --network
```

| Option | Description |
|--------|-------------|
| `--scope=<scope>` | Table scope: all, global, ms_global, blog, old |
| `--network` | Include tables for all sites in multisite |
| `--all-tables-with-prefix` | Include all tables with the configured prefix |
| `--all-tables` | Include all tables in the database |
| `--format=<format>` | Output format: list, csv (default: list) |

### Show Table Columns

```bash
wp db columns wp_posts
wp db columns wp_options
```

Displays column names, types, and attributes for the specified table.

### Show Table Prefix

```bash
wp db prefix
```

Outputs the configured `$table_prefix` value.

### Open MySQL Console

```bash
wp db cli
```

Opens an interactive MySQL/MariaDB console connected to the WordPress database.

---

## Search and Replace — `wp search-replace`

Searches through all rows in a selection of tables and replaces appearances of the first string with the second string. Handles PHP serialized data correctly.

```bash
wp search-replace <old> <new> [<table>...] [--dry-run] [--network]
  [--all-tables-with-prefix] [--all-tables] [--export[=<file>]]
  [--export_insert_size=<rows>] [--skip-tables=<tables>]
  [--skip-columns=<columns>] [--include-columns=<columns>]
  [--precise] [--recurse-objects] [--verbose] [--regex]
  [--regex-flags=<regex-flags>] [--regex-delimiter=<regex-delimiter>]
  [--regex-limit=<regex-limit>] [--format=<format>]
  [--report] [--report-changed-only] [--log[=<file>]]
  [--before_context=<num>] [--after_context=<num>]
```

### Common Examples

```bash
# Domain migration (dry run first)
wp search-replace 'http://old-domain.com' 'https://new-domain.com' --dry-run
wp search-replace 'http://old-domain.com' 'https://new-domain.com'

# Domain migration with GUID preservation
wp search-replace 'http://old-domain.com' 'https://new-domain.com' --skip-columns=guid

# Specific tables only
wp search-replace 'old-value' 'new-value' wp_posts wp_postmeta

# Export modified SQL instead of modifying database
wp search-replace 'http://old-domain.com' 'https://new-domain.com' --export=migrated.sql

# All tables including non-WordPress tables
wp search-replace 'old-value' 'new-value' --all-tables

# All tables sharing the configured prefix
wp search-replace 'old-value' 'new-value' --all-tables-with-prefix

# Multisite network-wide
wp search-replace 'old-value' 'new-value' --network

# Regex replacement
wp search-replace 'https?://old-domain\.(com|org)' 'https://new-domain.com' --regex

# Regex with flags
wp search-replace 'OLD_VALUE' 'new_value' --regex --regex-flags=i

# Verbose output with report
wp search-replace 'old' 'new' --verbose --report

# Report changed tables only
wp search-replace 'old' 'new' --report-changed-only

# Log changes to file
wp search-replace 'old' 'new' --log=changes.log

# Skip specific tables
wp search-replace 'old' 'new' --skip-tables=wp_users,wp_usermeta

# Only specific columns
wp search-replace 'old' 'new' --include-columns=post_content,post_title

# Precise mode (handles edge cases better, slower)
wp search-replace 'old' 'new' --precise --recurse-objects
```

### Options Reference

| Option | Description |
|--------|-------------|
| `<old>` | String to search for (required) |
| `<new>` | Replacement string (required) |
| `[<table>...]` | Specific tables to search (default: all WordPress tables) |
| `--dry-run` | Show report of changes without modifying data |
| `--network` | Search-replace across all tables registered to multisite |
| `--all-tables-with-prefix` | Include all tables matching the table prefix |
| `--all-tables` | Include all tables in the database |
| `--export[=<file>]` | Output SQL file instead of modifying database |
| `--export_insert_size=<rows>` | Number of rows per INSERT statement in export (default: 50) |
| `--skip-tables=<tables>` | Comma-separated list of tables to skip |
| `--skip-columns=<columns>` | Comma-separated list of columns to skip (e.g., guid) |
| `--include-columns=<columns>` | Comma-separated list of columns to process exclusively |
| `--precise` | Force regex-based replacements (more accurate, slower) |
| `--recurse-objects` | Recurse into nested objects in serialized data |
| `--verbose` | Show detailed output for each replacement |
| `--regex` | Interpret `<old>` as a regular expression |
| `--regex-flags=<flags>` | Regex modifier flags (e.g., i for case-insensitive) |
| `--regex-delimiter=<delim>` | Regex delimiter (default: /) |
| `--regex-limit=<limit>` | Maximum replacements per serialized value (default: -1 unlimited) |
| `--format=<format>` | Output format for report: table, count (default: table) |
| `--report` | Show a table report of changes |
| `--report-changed-only` | Only report tables with changes |
| `--log[=<file>]` | Log each replacement to a file |
| `--before_context=<num>` | Lines of context before each logged match |
| `--after_context=<num>` | Lines of context after each logged match |

**Important notes:**
- Handles PHP serialized data (updates serialized string lengths automatically).
- Does not replace primary key values.
- Use `--skip-columns=guid` to preserve WordPress GUIDs during domain migrations.

---

## Development Server — `wp server`

Launches the PHP built-in web server for local development.

```bash
wp server
wp server --host=0.0.0.0 --port=9000
wp server --docroot=/var/www/html
wp server --config=router.php
```

| Option | Default | Description |
|--------|---------|-------------|
| `--host=<host>` | localhost | Server hostname or IP address |
| `--port=<port>` | 8080 | Server port number |
| `--docroot=<path>` | WordPress root | Document root path |
| `--config=<file>` | Built-in router | Custom PHP router script |

**Note:** Does not support `.htaccess` rewrite rules. Uses PHP's built-in routing.

---

## PHP Evaluation — `wp eval`

Executes arbitrary PHP code in the WordPress environment.

```bash
wp eval 'echo get_bloginfo("name");'
wp eval 'echo home_url();'
wp eval 'echo wp_count_posts()->publish;'
wp eval 'var_dump(get_option("active_plugins"));'
wp eval '$user = get_user_by("login", "admin"); echo $user->ID;'

# Run without loading WordPress
wp eval 'echo phpversion();' --skip-wordpress
```

| Option | Description |
|--------|-------------|
| `<php-code>` | PHP code to execute (required) |
| `--skip-wordpress` | Execute PHP without loading WordPress |

---

## PHP File Evaluation — `wp eval-file`

Loads and executes a PHP file in the WordPress environment.

```bash
wp eval-file script.php
wp eval-file script.php arg1 arg2
wp eval-file script.php --skip-wordpress
wp eval-file script.php --use-include
```

| Option | Description |
|--------|-------------|
| `<file>` | Path to PHP file to execute (required) |
| `[<arg>...]` | Arguments passed to the script via `$args` array |
| `--skip-wordpress` | Execute without loading WordPress |
| `--use-include` | Use `include` instead of `require` (no error on failure) |

**Examples:**

```bash
# Run a migration script with arguments
wp eval-file migrate-data.php --source=legacy --batch=100

# Run a one-off cleanup script
wp eval-file cleanup-orphans.php
```

---

## Interactive Shell — `wp shell`

Opens an interactive PHP console (REPL) with WordPress loaded.

```bash
wp shell
wp shell --basic
```

| Option | Description |
|--------|-------------|
| `--basic` | Use basic readline instead of PsySH (if available) |

Inside the shell, you can execute WordPress functions interactively:

```php
wp> echo get_bloginfo('name');
wp> $posts = get_posts(['numberposts' => 5]);
wp> foreach ($posts as $p) echo $p->post_title . "\n";
wp> echo wp_count_posts()->publish;
```

---

## Maintenance Mode — `wp maintenance-mode`

### Activate Maintenance Mode

```bash
wp maintenance-mode activate
```

Creates the `.maintenance` file, causing WordPress to display "Briefly unavailable for scheduled maintenance."

### Deactivate Maintenance Mode

```bash
wp maintenance-mode deactivate
```

Removes the `.maintenance` file.

### Check Status

```bash
wp maintenance-mode status
wp maintenance-mode is-active
```

`status` displays human-readable status. `is-active` returns exit code 0 if active, 1 if not.

---

## Help — `wp help`

Gets help on any WP-CLI command.

```bash
wp help
wp help core
wp help core install
wp help config create
wp help db export
wp help search-replace
```

Displays the synopsis, description, options, and examples for the specified command. Without arguments, shows the list of all available commands.
