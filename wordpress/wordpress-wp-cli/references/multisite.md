# WordPress WP-CLI: Multisite Reference

## Multisite Setup Prerequisites

### Converting Single Site to Multisite

```bash
wp core multisite-convert
wp core multisite-convert --title="My Network"
wp core multisite-convert --base="/"
wp core multisite-convert --subdomains
```

### Fresh Multisite Install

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

### Required wp-config.php Constants

After converting or installing multisite, the following constants must be defined in `wp-config.php`:

```php
define( 'WP_ALLOW_MULTISITE', true );
define( 'MULTISITE', true );
define( 'SUBDOMAIN_INSTALL', false ); // true for subdomain-based, false for subdirectory-based
define( 'DOMAIN_CURRENT_SITE', 'example.com' );
define( 'PATH_CURRENT_SITE', '/' );
define( 'SITE_ID_CURRENT_SITE', 1 );
define( 'BLOG_ID_CURRENT_SITE', 1 );
```

You can set these with WP-CLI:

```bash
wp config set WP_ALLOW_MULTISITE true --raw
wp config set MULTISITE true --raw
wp config set SUBDOMAIN_INSTALL false --raw
wp config set DOMAIN_CURRENT_SITE 'example.com'
wp config set PATH_CURRENT_SITE '/'
wp config set SITE_ID_CURRENT_SITE 1 --raw
wp config set BLOG_ID_CURRENT_SITE 1 --raw
```

### The --url Flag

The `--url` flag is essential for targeting a specific site in the network. Most multisite commands require it to operate on the correct site context.

```bash
# Run a command against a specific site in the network
wp option get siteurl --url=https://subsite.example.com

# Without --url, commands operate against the main/primary site
wp plugin list --url=https://blog.example.com
```

---

## Site Management -- `wp site`

### Create a Site

```bash
wp site create --slug=newsite
wp site create --slug=newsite --title="New Site"
wp site create --slug=newsite --title="New Site" --email=admin@example.com
wp site create --slug=newsite --title="New Site" --email=admin@example.com --network_id=1
wp site create --slug=newsite --private
wp site create --slug=newsite --porcelain
```

| Option | Required | Description |
|--------|----------|-------------|
| `--slug=<slug>` | Yes | Path for the new site (subdirectory) or subdomain prefix |
| `--title=<title>` | No | Title of the new site |
| `--email=<email>` | No | Email for the site admin. User will be created if none exists for this email |
| `--network_id=<network-id>` | No | Network to associate the new site with |
| `--private` | No | Mark the new site as private |
| `--porcelain` | No | Output only the new site ID |

### Delete a Site

```bash
wp site delete 4
wp site delete --slug=oldsite
wp site delete 4 --yes
wp site delete 4 --keep-tables
```

| Option | Description |
|--------|-------------|
| `[<site-id>]` | ID of the site to delete |
| `--slug=<slug>` | Path of the site to delete |
| `--yes` | Skip confirmation prompt |
| `--keep-tables` | Delete the site but keep its database tables |

### List Sites

```bash
wp site list
wp site list --fields=blog_id,url,last_updated,registered
wp site list --format=json
wp site list --format=csv
wp site list --format=count
wp site list --field=url
wp site list --network=1
wp site list --site__in=1,2,3
wp site list --site__not_in=4,5
wp site list --archived=0
wp site list --deleted=0
wp site list --mature=0
wp site list --public=1
wp site list --spam=0
```

| Option | Description |
|--------|-------------|
| `--network=<id>` | Filter by network ID |
| `--field=<field>` | Print a single field value |
| `--fields=<fields>` | Comma-separated list of fields: blog_id, url, last_updated, registered |
| `--format=<format>` | Output format: table, csv, json, count, yaml, ids (default: table) |
| `--site__in=<ids>` | Comma-separated list of site IDs to include |
| `--site__not_in=<ids>` | Comma-separated list of site IDs to exclude |
| `--archived=<value>` | Filter by archived status (1 or 0) |
| `--deleted=<value>` | Filter by deleted status (1 or 0) |
| `--mature=<value>` | Filter by mature status (1 or 0) |
| `--public=<value>` | Filter by public status (1 or 0) |
| `--spam=<value>` | Filter by spam status (1 or 0) |

### Empty a Site

Removes all posts, comments, terms, and meta from a site.

```bash
wp site empty --url=https://subsite.example.com
wp site empty --url=https://subsite.example.com --yes
wp site empty --url=https://subsite.example.com --uploads --yes
```

| Option | Description |
|--------|-------------|
| `--uploads` | Also delete all files in the uploads directory |
| `--yes` | Skip confirmation prompt |

### Generate Sites

Creates a specified number of new sites in the network for testing purposes.

```bash
wp site generate --count=10
wp site generate --count=5 --slug=test-
wp site generate --count=3 --email=admin@example.com
wp site generate --count=10 --network_id=1
wp site generate --count=5 --format=progress
```

| Option | Description |
|--------|-------------|
| `--count=<number>` | Number of sites to generate (default: 100) |
| `--slug=<slug>` | Base slug for generated sites. Sites are numbered sequentially |
| `--email=<email>` | Email for the site admin |
| `--network_id=<network-id>` | Network ID for the generated sites |
| `--format=<format>` | Output format: progress, ids (default: progress) |

### Activate Sites

Activates one or more deactivated sites.

```bash
wp site activate 3
wp site activate 3 4 5
```

| Option | Description |
|--------|-------------|
| `[<id>...]` | One or more site IDs to activate |

### Deactivate Sites

Deactivates one or more sites. Deactivated sites are not deleted but are inaccessible to visitors.

```bash
wp site deactivate 3
wp site deactivate 3 4 5
```

| Option | Description |
|--------|-------------|
| `[<id>...]` | One or more site IDs to deactivate |

### Archive Sites

Archives one or more sites. Archived sites are preserved but inaccessible.

```bash
wp site archive 3
wp site archive 3 4 5
```

| Option | Description |
|--------|-------------|
| `[<id>...]` | One or more site IDs to archive |

### Unarchive Sites

Restores one or more archived sites.

```bash
wp site unarchive 3
wp site unarchive 3 4 5
```

| Option | Description |
|--------|-------------|
| `[<id>...]` | One or more site IDs to unarchive |

### Mark Sites as Spam

Marks one or more sites as spam. Spam sites are inaccessible and flagged.

```bash
wp site spam 3
wp site spam 3 4 5
```

| Option | Description |
|--------|-------------|
| `[<id>...]` | One or more site IDs to mark as spam |

### Remove Spam Designation

Removes the spam flag from one or more sites.

```bash
wp site unspam 3
wp site unspam 3 4 5
```

| Option | Description |
|--------|-------------|
| `[<id>...]` | One or more site IDs to remove spam flag from |

### Set Sites as Mature

Marks one or more sites as containing mature content.

```bash
wp site mature 3
wp site mature 3 4 5
```

| Option | Description |
|--------|-------------|
| `[<id>...]` | One or more site IDs to set as mature |

### Set Sites as Immature

Removes the mature designation from one or more sites.

```bash
wp site unmature 3
wp site unmature 3 4 5
```

| Option | Description |
|--------|-------------|
| `[<id>...]` | One or more site IDs to set as not mature |

### Set Sites as Private

Marks one or more sites as private. Private sites are not visible to non-logged-in users.

```bash
wp site private 3
wp site private 3 4 5
```

| Option | Description |
|--------|-------------|
| `[<id>...]` | One or more site IDs to set as private |

### Set Sites as Public

Marks one or more sites as public.

```bash
wp site public 3
wp site public 3 4 5
```

| Option | Description |
|--------|-------------|
| `[<id>...]` | One or more site IDs to set as public |

### Switch Language

Activates a given language for a specific site.

```bash
wp site switch-language fr_FR --url=https://subsite.example.com
wp site switch-language de_DE --url=https://blog.example.com
wp site switch-language en_US --url=https://subsite.example.com
```

| Option | Description |
|--------|-------------|
| `<language>` | Language code to activate (e.g., fr_FR, de_DE, en_US) |

---

## Site Meta -- `wp site meta`

Manages metadata for sites in a multisite network. Site meta is stored in the `wp_blogmeta` table.

### List Site Meta

```bash
wp site meta list 2
wp site meta list 2 --keys=custom_key_1,custom_key_2
wp site meta list 2 --fields=meta_key,meta_value
wp site meta list 2 --format=json
wp site meta list 2 --orderby=meta_key --order=asc
wp site meta list 2 --unserialize
```

| Option | Description |
|--------|-------------|
| `<id>` | Site ID (required) |
| `--keys=<keys>` | Comma-separated list of meta keys to filter by |
| `--fields=<fields>` | Comma-separated list of fields to display |
| `--format=<format>` | Output format: table, csv, json, count, yaml (default: table) |
| `--orderby=<field>` | Field to order by: id, meta_key, meta_value |
| `--order=<order>` | Sort direction: asc, desc (default: asc) |
| `--unserialize` | Unserialize meta values in output |

### Get Site Meta

```bash
wp site meta get 2 custom_key
wp site meta get 2 custom_key --format=json
wp site meta get 2 custom_key --format=var_export
```

| Option | Description |
|--------|-------------|
| `<id>` | Site ID (required) |
| `<key>` | Meta key (required) |
| `--format=<format>` | Output format: table, csv, json, yaml, var_export (default: table) |

### Add Site Meta

```bash
wp site meta add 2 custom_key "custom_value"
wp site meta add 2 custom_key '{"nested":"data"}' --format=json
```

| Option | Description |
|--------|-------------|
| `<id>` | Site ID (required) |
| `<key>` | Meta key (required) |
| `[<value>]` | Meta value |
| `--format=<format>` | Serialization format for the value: plaintext, json (default: plaintext) |

### Update Site Meta

```bash
wp site meta update 2 custom_key "new_value"
wp site meta update 2 custom_key '{"nested":"data"}' --format=json
```

| Option | Description |
|--------|-------------|
| `<id>` | Site ID (required) |
| `<key>` | Meta key (required) |
| `[<value>]` | New meta value |
| `--format=<format>` | Serialization format for the value: plaintext, json (default: plaintext) |

### Delete Site Meta

```bash
wp site meta delete 2 custom_key
wp site meta delete 2 custom_key "specific_value"
```

| Option | Description |
|--------|-------------|
| `<id>` | Site ID (required) |
| `<key>` | Meta key (required) |
| `[<value>]` | Meta value. If specified, only rows with this value are deleted |

### Patch Nested Site Meta Value

Updates a nested value within a serialized or JSON site meta value.

```bash
wp site meta patch insert 2 custom_key key_path "new_value"
wp site meta patch update 2 custom_key key_path "updated_value"
wp site meta patch delete 2 custom_key key_path
wp site meta patch update 2 settings theme "flavor" --format=json
```

| Option | Description |
|--------|-------------|
| `<action>` | Patch action: insert, update, delete (required) |
| `<id>` | Site ID (required) |
| `<key>` | Meta key (required) |
| `<key-path>...` | Path to the nested value |
| `[<value>]` | New value for insert/update actions |
| `--format=<format>` | Serialization format for the value: plaintext, json (default: plaintext) |

### Pluck Nested Site Meta Value

Gets a nested value from a serialized or JSON site meta value.

```bash
wp site meta pluck 2 custom_key key_path
wp site meta pluck 2 settings theme --format=json
```

| Option | Description |
|--------|-------------|
| `<id>` | Site ID (required) |
| `<key>` | Meta key (required) |
| `<key-path>...` | Path to the nested value |
| `--format=<format>` | Output format: table, csv, json, yaml, var_export (default: table) |

---

## Site Options -- `wp site option`

Manages options for a specific site in a multisite network. Works like `wp option` but scoped to the site specified by `--url`.

### List Site Options

```bash
wp site option list --url=https://subsite.example.com
wp site option list --url=https://subsite.example.com --search="*theme*"
wp site option list --url=https://subsite.example.com --exclude="_transient*"
wp site option list --url=https://subsite.example.com --fields=option_name,option_value
wp site option list --url=https://subsite.example.com --format=json
wp site option list --url=https://subsite.example.com --orderby=option_name --order=asc
```

| Option | Description |
|--------|-------------|
| `--search=<pattern>` | Filter options by name using a wildcard pattern |
| `--exclude=<pattern>` | Exclude options matching a wildcard pattern |
| `--field=<field>` | Print a single field value |
| `--fields=<fields>` | Comma-separated list of fields to display |
| `--format=<format>` | Output format: table, csv, json, count, yaml (default: table) |
| `--orderby=<field>` | Field to order by |
| `--order=<order>` | Sort direction: asc, desc |
| `--url=<url>` | Target site URL (required for multisite) |

### Get a Site Option

```bash
wp site option get blogname --url=https://subsite.example.com
wp site option get active_plugins --url=https://subsite.example.com --format=json
wp site option get template --url=https://blog.example.com
```

| Option | Description |
|--------|-------------|
| `<key>` | Option name (required) |
| `--format=<format>` | Output format: var_export, json, yaml (default: var_export) |
| `--url=<url>` | Target site URL (required for multisite) |

### Add a Site Option

```bash
wp site option add custom_option "value" --url=https://subsite.example.com
wp site option add complex_option '{"key":"value"}' --format=json --url=https://subsite.example.com
```

| Option | Description |
|--------|-------------|
| `<key>` | Option name (required) |
| `[<value>]` | Option value |
| `--format=<format>` | Serialization format for the value: plaintext, json (default: plaintext) |

### Update a Site Option

```bash
wp site option update blogname "Updated Site Name" --url=https://subsite.example.com
wp site option update blogdescription "New tagline" --url=https://subsite.example.com
wp site option update active_plugins '[]' --format=json --url=https://subsite.example.com
```

| Option | Description |
|--------|-------------|
| `<key>` | Option name (required) |
| `[<value>]` | New option value |
| `--format=<format>` | Serialization format for the value: plaintext, json (default: plaintext) |

### Delete a Site Option

```bash
wp site option delete custom_option --url=https://subsite.example.com
```

| Option | Description |
|--------|-------------|
| `<key>` | Option name (required) |

### Patch Nested Site Option Value

```bash
wp site option patch insert complex_option new_key "value" --url=https://subsite.example.com
wp site option patch update complex_option existing_key "new_value" --url=https://subsite.example.com
wp site option patch delete complex_option old_key --url=https://subsite.example.com
```

| Option | Description |
|--------|-------------|
| `<action>` | Patch action: insert, update, delete (required) |
| `<key>` | Option name (required) |
| `<key-path>...` | Path to the nested value |
| `[<value>]` | New value for insert/update actions |
| `--format=<format>` | Serialization format for the value: plaintext, json (default: plaintext) |

### Pluck Nested Site Option Value

```bash
wp site option pluck complex_option nested_key --url=https://subsite.example.com
wp site option pluck theme_mods sidebar_widgets --format=json --url=https://subsite.example.com
```

| Option | Description |
|--------|-------------|
| `<key>` | Option name (required) |
| `<key-path>...` | Path to the nested value |
| `--format=<format>` | Output format: table, csv, json, yaml, var_export (default: table) |

---

## Network Meta -- `wp network meta`

Manages network-level metadata stored in the `wp_sitemeta` table. Network meta is shared across all sites in a network.

### List Network Meta

```bash
wp network meta list 1
wp network meta list 1 --keys=site_name,admin_email
wp network meta list 1 --fields=meta_key,meta_value
wp network meta list 1 --format=json
wp network meta list 1 --orderby=meta_key --order=asc
wp network meta list 1 --unserialize
```

| Option | Description |
|--------|-------------|
| `<id>` | Network ID (required) |
| `--keys=<keys>` | Comma-separated list of meta keys to filter by |
| `--fields=<fields>` | Comma-separated list of fields to display |
| `--format=<format>` | Output format: table, csv, json, count, yaml (default: table) |
| `--orderby=<field>` | Field to order by: id, meta_key, meta_value |
| `--order=<order>` | Sort direction: asc, desc (default: asc) |
| `--unserialize` | Unserialize meta values in output |

### Get Network Meta

```bash
wp network meta get 1 site_name
wp network meta get 1 admin_email
wp network meta get 1 active_sitewide_plugins --format=json
```

| Option | Description |
|--------|-------------|
| `<id>` | Network ID (required) |
| `<key>` | Meta key (required) |
| `--format=<format>` | Output format: table, csv, json, yaml, var_export (default: table) |

### Add Network Meta

```bash
wp network meta add 1 custom_network_key "network_value"
wp network meta add 1 network_settings '{"feature":"enabled"}' --format=json
```

| Option | Description |
|--------|-------------|
| `<id>` | Network ID (required) |
| `<key>` | Meta key (required) |
| `[<value>]` | Meta value |
| `--format=<format>` | Serialization format for the value: plaintext, json (default: plaintext) |

### Update Network Meta

```bash
wp network meta update 1 site_name "My Updated Network"
wp network meta update 1 admin_email "newadmin@example.com"
wp network meta update 1 network_settings '{"feature":"disabled"}' --format=json
```

| Option | Description |
|--------|-------------|
| `<id>` | Network ID (required) |
| `<key>` | Meta key (required) |
| `[<value>]` | New meta value |
| `--format=<format>` | Serialization format for the value: plaintext, json (default: plaintext) |

### Delete Network Meta

```bash
wp network meta delete 1 custom_network_key
wp network meta delete 1 custom_network_key "specific_value"
```

| Option | Description |
|--------|-------------|
| `<id>` | Network ID (required) |
| `<key>` | Meta key (required) |
| `[<value>]` | Meta value. If specified, only rows with this value are deleted |

### Patch Nested Network Meta Value

```bash
wp network meta patch insert 1 network_settings new_key "value"
wp network meta patch update 1 network_settings existing_key "new_value"
wp network meta patch delete 1 network_settings old_key
wp network meta patch update 1 active_sitewide_plugins plugin-folder/plugin.php true --format=json
```

| Option | Description |
|--------|-------------|
| `<action>` | Patch action: insert, update, delete (required) |
| `<id>` | Network ID (required) |
| `<key>` | Meta key (required) |
| `<key-path>...` | Path to the nested value |
| `[<value>]` | New value for insert/update actions |
| `--format=<format>` | Serialization format for the value: plaintext, json (default: plaintext) |

### Pluck Nested Network Meta Value

```bash
wp network meta pluck 1 network_settings feature_flag
wp network meta pluck 1 active_sitewide_plugins plugin-folder/plugin.php
wp network meta pluck 1 network_settings deeply nested key --format=json
```

| Option | Description |
|--------|-------------|
| `<id>` | Network ID (required) |
| `<key>` | Meta key (required) |
| `<key-path>...` | Path to the nested value |
| `--format=<format>` | Output format: table, csv, json, yaml, var_export (default: table) |

---

## Super Admin Management -- `wp super-admin`

Manages super admin privileges in a multisite network. Super admins have unrestricted access to all sites and network administration.

### List Super Admins

```bash
wp super-admin list
```

Displays a list of all users with super admin privileges.

### Grant Super Admin Privileges

```bash
wp super-admin add admin
wp super-admin add admin editor_user
wp super-admin add user1 user2 user3
```

| Option | Description |
|--------|-------------|
| `<user>...` | One or more usernames to grant super admin privileges |

### Revoke Super Admin Privileges

```bash
wp super-admin remove editor_user
wp super-admin remove user1 user2
```

| Option | Description |
|--------|-------------|
| `<user>...` | One or more usernames to revoke super admin privileges from |

---

## Common Multisite Workflows

### 1. Creating a New Site in the Network

```bash
# Create a new site
wp site create --slug=marketing --title="Marketing Blog" --email=marketing@example.com

# Capture the new site ID using porcelain output
SITE_ID=$(wp site create --slug=marketing --title="Marketing Blog" --email=marketing@example.com --porcelain)
echo "Created site ID: $SITE_ID"

# Activate a theme for the new site
wp theme activate flavor --url=https://example.com/marketing

# Install and activate plugins on the new site
wp plugin activate contact-form-7 --url=https://example.com/marketing
wp plugin activate yoast-seo --url=https://example.com/marketing

# Set site options
wp site option update blogdescription "Official Marketing Blog" --url=https://example.com/marketing
wp site option update timezone_string "America/New_York" --url=https://example.com/marketing

# Switch site language
wp site switch-language de_DE --url=https://example.com/marketing
```

### 2. Managing Network-Wide Plugins and Themes

```bash
# Network-activate a plugin (available on all sites)
wp plugin activate akismet --network

# Deactivate network-wide plugin
wp plugin deactivate akismet --network

# Check network-activated plugins via network meta
wp network meta get 1 active_sitewide_plugins --format=json

# Install and network-activate a theme
wp theme install flavor --activate --network

# List plugins across specific sites
wp plugin list --url=https://site1.example.com
wp plugin list --url=https://site2.example.com

# Update plugins network-wide
wp plugin update --all --network

# Update database across the entire network after core update
wp core update-db --network
```

### 3. User Management Across Sites

```bash
# Create a user and add to a specific site
wp user create jdoe jdoe@example.com --role=editor --url=https://subsite.example.com

# Add an existing user to another site with a specific role
wp user set-role jdoe author --url=https://blog.example.com

# Remove a user from a specific site
wp user remove-role jdoe --url=https://subsite.example.com

# Grant super admin privileges
wp super-admin add jdoe

# List super admins
wp super-admin list

# Revoke super admin privileges
wp super-admin remove jdoe

# List users on a specific site
wp user list --url=https://subsite.example.com

# Check a user's role on a specific site
wp user get jdoe --url=https://subsite.example.com --field=roles
```

### 4. Site Migration Within Network

```bash
# Export content from one site
wp export --url=https://old-subsite.example.com --dir=/tmp/migration/

# Create the destination site
wp site create --slug=new-subsite --title="Migrated Site"

# Import content to the new site
wp import /tmp/migration/old-subsite.wordpress.xml \
  --url=https://example.com/new-subsite \
  --authors=mapping.csv

# Copy site options from old to new
OLD_OPTS=$(wp site option list --url=https://old-subsite.example.com --format=json)

# Search and replace old URLs in the new site's tables
wp search-replace 'old-subsite.example.com' 'example.com/new-subsite' \
  --url=https://example.com/new-subsite \
  --all-tables-with-prefix \
  --dry-run

wp search-replace 'old-subsite.example.com' 'example.com/new-subsite' \
  --url=https://example.com/new-subsite \
  --all-tables-with-prefix \
  --skip-columns=guid

# Verify the migration
wp post list --url=https://example.com/new-subsite --format=count
wp option get siteurl --url=https://example.com/new-subsite

# Archive the old site
wp site archive 3

# Or delete the old site
wp site delete 3 --yes
```

### 5. Bulk Site Administration

```bash
# List all non-public sites
wp site list --public=0

# List all spam-flagged sites
wp site list --spam=1

# List all archived sites
wp site list --archived=1

# Deactivate multiple sites
wp site deactivate 4 5 6

# Mark multiple sites as spam
wp site spam 7 8

# Unarchive multiple sites
wp site unarchive 9 10 11

# Get site count
wp site list --format=count

# Get all site URLs
wp site list --field=url

# Run a command across all sites in the network
for URL in $(wp site list --field=url); do
  echo "Processing: $URL"
  wp cache flush --url="$URL"
done

# Generate test sites for development
wp site generate --count=20 --slug=test-site-

# Empty all content from a site without deleting it
wp site empty --url=https://staging.example.com --uploads --yes
```

### 6. Network Meta and Configuration

```bash
# View network-wide settings
wp network meta list 1 --format=table

# Update network name
wp network meta update 1 site_name "My Company Network"

# Update network admin email
wp network meta update 1 admin_email "network-admin@example.com"

# Check registration settings
wp network meta get 1 registration

# Allow user registration network-wide
wp network meta update 1 registration "user"

# Allow both user and site registration
wp network meta update 1 registration "all"

# Disable registration entirely
wp network meta update 1 registration "none"

# View network-activated plugins
wp network meta get 1 active_sitewide_plugins --format=json

# Manage allowed themes across the network
wp network meta get 1 allowedthemes --format=json
```
