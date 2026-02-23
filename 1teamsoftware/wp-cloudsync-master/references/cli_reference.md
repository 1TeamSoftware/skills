# CloudSync Master CLI Reference

Complete reference for all `wp cloudsync` commands, subcommands, flags, and examples.

**Important:** PRO commands require the CloudSync Master PRO plugin with an activated license key. Without activation, only `status`, `accounts list`, `sync` (report-only), and `license` (activate/deactivate/status) are available.

## Global Output Format

Most commands support `--format=<format>` with these options:
- `table` (default) — human-readable table
- `json` — machine-readable JSON
- `csv` — comma-separated values

---

## `wp cloudsync status`

Show sync status across all configured accounts.

**Version:** Free (basic: Account, Provider, Bucket, Active, Objects) / PRO (adds Queue column)

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--format=<format>` | No | table | Output format (table/json/csv) |

**Output columns:** Account, Provider, Bucket, Active, Objects, Queue (PRO adds Queue column)

```bash
# Show status in table format
wp cloudsync status

# Get status as JSON
wp cloudsync status --format=json
```

---

## `wp cloudsync sync`

Scan media library and queue unsynced files for upload.

**Version:** Free (reports unsynced count only) / PRO (queues files for background upload)

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--account=<id>` | No | all | Account ID to sync (omit for all accounts) |
| `--batch-size=<n>` | No | 50 | Number of files to process per batch |

```bash
# Sync all accounts
wp cloudsync sync

# Sync specific account with large batch
wp cloudsync sync --account=my-s3-bucket --batch-size=100
```

---

## `wp cloudsync queue`

Manage the upload queue for background processing.

**Version:** PRO

### `wp cloudsync queue status`

Show queue sizes for all accounts.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--account=<id>` | No | all | Account ID to check |

```bash
wp cloudsync queue status
wp cloudsync queue status --account=my-account
```

### `wp cloudsync queue list`

List items currently in the upload queue.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--account=<id>` | No | active | Account ID (defaults to active account) |

Shows up to 100 items with file paths.

```bash
wp cloudsync queue list
wp cloudsync queue list --account=my-account
```

### `wp cloudsync queue clear`

Clear all items from the upload queue.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--account=<id>` | No | all | Account ID to clear (omit for all accounts) |

```bash
wp cloudsync queue clear
wp cloudsync queue clear --account=my-account
```

### `wp cloudsync queue process`

Force-process the upload queue immediately (bypasses WP-Cron scheduling).

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--account=<id>` | No | all | Account ID to process |

```bash
wp cloudsync queue process
wp cloudsync queue process --account=my-account
```

---

## `wp cloudsync accounts`

Manage cloud storage accounts.

**Version:** Free (`accounts list` only) / PRO (add, update, delete, activate, test, info)

### `wp cloudsync accounts list`

List all configured accounts.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--format=<format>` | No | table | Output format (table/json/csv) |

**Output columns:** ID, Provider, Bucket, Region, Active

```bash
wp cloudsync accounts list
wp cloudsync accounts list --format=json
```

### `wp cloudsync accounts add`

Create a new cloud storage account.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--provider=<provider>` | **Yes** | — | Provider ID (s3, google, cloudflare_r2, digitalocean, backblaze, wasabi, vultr, linode, minio, s3_compatible) |
| `--bucket=<bucket>` | **Yes** | — | Storage bucket name |
| `--name=<name>` | No | — | Display name for the account |
| `--access-key-id=<key>` | No* | — | Access key ID (required for S3-compatible providers) |
| `--secret-access-key=<secret>` | No* | — | Secret access key (required for S3-compatible providers) |
| `--region=<region>` | No | — | AWS region or 'auto' for R2 |
| `--api-endpoint=<url>` | No | — | Custom API endpoint URL |
| `--custom-domain=<domain>` | No | — | Custom domain for serving files (CDN) |
| `--path-prefix=<prefix>` | No | — | Path prefix for object keys |
| `--private-bucket=<bucket>` | No | — | Private bucket name for signed URL access |
| `--force-path-style` | No | false | Use path-style URLs instead of virtual-hosted style |
| `--include-bucket-in-url` | No | false | Include bucket name in public URL path |
| `--auth-type=<type>` | No | — | Authentication type (service_account, oauth) |
| `--key-file=<path>` | No | — | Path to service account JSON key file |
| `--activate` | No | false | Set this account as the active account |

```bash
# Add an S3 account
wp cloudsync accounts add \
  --provider=s3 --bucket=my-bucket \
  --access-key-id=AKIAIOSFODNN7EXAMPLE \
  --secret-access-key=wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY \
  --region=us-east-1 --activate

# Add a Cloudflare R2 account with CDN
wp cloudsync accounts add \
  --provider=cloudflare_r2 --bucket=my-media \
  --access-key-id=KEY --secret-access-key=SECRET \
  --region=auto \
  --api-endpoint=https://ACCOUNT_ID.r2.cloudflarestorage.com \
  --custom-domain=cdn.example.com --activate

# Add a Google Cloud Storage account
wp cloudsync accounts add \
  --provider=google --bucket=my-gcs-bucket \
  --auth-type=service_account \
  --key-file=/path/to/service-account.json --activate

# Add a DigitalOcean Spaces account
wp cloudsync accounts add \
  --provider=digitalocean --bucket=my-space \
  --access-key-id=KEY --secret-access-key=SECRET \
  --region=nyc3 \
  --api-endpoint=https://nyc3.digitaloceanspaces.com --activate
```

### `wp cloudsync accounts update`

Update an existing account's configuration.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--account=<id>` | **Yes** | — | Account ID to update |
| All other flags from `add` | No | — | Only specified flags are updated |

```bash
# Update custom domain
wp cloudsync accounts update --account=my-account --custom-domain=new-cdn.example.com

# Update credentials
wp cloudsync accounts update --account=my-account \
  --access-key-id=NEW_KEY --secret-access-key=NEW_SECRET
```

### `wp cloudsync accounts delete`

Delete a cloud storage account.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--account=<id>` | **Yes** | — | Account ID to delete |
| `--delete-objects` | No | false | Also delete all tracked object link records |

```bash
# Delete account
wp cloudsync accounts delete --account=my-account

# Delete account and all object records
wp cloudsync accounts delete --account=my-account --delete-objects
```

### `wp cloudsync accounts activate`

Set an account as the active (primary) account.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--account=<id>` | **Yes** | — | Account ID to activate |

```bash
wp cloudsync accounts activate --account=my-account
```

### `wp cloudsync accounts test`

Test connectivity to a cloud storage account.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--account=<id>` | No | — | Account ID to test |
| `--provider=<provider>` | No | — | Provider (for inline credential testing) |
| `--bucket=<bucket>` | No | — | Bucket (for inline credential testing) |
| `--access-key-id=<key>` | No | — | Access key (for inline credential testing) |
| `--secret-access-key=<secret>` | No | — | Secret key (for inline credential testing) |
| `--region=<region>` | No | — | Region (for inline credential testing) |
| `--api-endpoint=<url>` | No | — | Endpoint (for inline credential testing) |
| `--auth-type=<type>` | No | — | Auth type (for inline credential testing) |
| `--key-file=<path>` | No | — | Key file path (for inline credential testing) |

Either `--account` or inline credentials (`--provider`, `--bucket`, etc.) must be provided.

```bash
# Test a saved account
wp cloudsync accounts test --account=my-account

# Test with inline credentials (before saving)
wp cloudsync accounts test \
  --provider=s3 --bucket=my-bucket \
  --access-key-id=KEY --secret-access-key=SECRET \
  --region=us-east-1
```

### `wp cloudsync accounts info`

Show detailed information about a specific account (sensitive fields are redacted).

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--account=<id>` | **Yes** | — | Account ID to display |
| `--format=<format>` | No | table | Output format (table/json/csv) |

```bash
wp cloudsync accounts info --account=my-account
wp cloudsync accounts info --account=my-account --format=json
```

---

## `wp cloudsync settings`

Manage plugin settings.

**Version:** PRO

### `wp cloudsync settings list`

List all settings with current values, defaults, types, and descriptions.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--format=<format>` | No | table | Output format (table/json/csv) |

**Output columns:** Setting, Value, Default, Type, Description

```bash
wp cloudsync settings list
wp cloudsync settings list --format=json
```

### `wp cloudsync settings get <name>`

Get the current value of a specific setting.

| Argument | Required | Description |
|----------|----------|-------------|
| `<name>` | **Yes** | Setting name (e.g., uploadBatchSize) |

```bash
wp cloudsync settings get uploadBatchSize
wp cloudsync settings get enableSignedDownloads
```

### `wp cloudsync settings set <name> <value>`

Set a specific setting to a new value.

| Argument | Required | Description |
|----------|----------|-------------|
| `<name>` | **Yes** | Setting name |
| `<value>` | **Yes** | New value. Booleans: yes/no/true/false/1/0. Integers: numeric value. |

Validates against min/max constraints for integer settings.

```bash
# Boolean settings
wp cloudsync settings set createObjectOnFileUpload yes
wp cloudsync settings set rewriteFileUrlWithObjectUrl yes
wp cloudsync settings set deleteObjectOnFileDelete no

# Integer settings (validated against min/max)
wp cloudsync settings set uploadBatchSize 25
wp cloudsync settings set uploadConcurrency 5
wp cloudsync settings set signedUrlExpirySeconds 7200
```

### `wp cloudsync settings reset <name>`

Reset a setting back to its default value.

| Argument | Required | Description |
|----------|----------|-------------|
| `<name>` | **Yes** | Setting name to reset |

```bash
wp cloudsync settings reset uploadBatchSize
wp cloudsync settings reset enableSignedDownloads
```

### Available Settings

| Setting | Type | Default | Min | Max | Description |
|---------|------|---------|-----|-----|-------------|
| `createObjectOnFileUpload` | bool | no | — | — | Upload to cloud on media upload |
| `rewriteFileUrlWithObjectUrl` | bool | no | — | — | Replace local URLs with cloud URLs |
| `useObjectUrlInAttachmentDialog` | bool | no | — | — | Use cloud URL in attachment dialog |
| `deleteObjectOnFileDelete` | bool | no | — | — | Delete cloud object when file is deleted |
| `deleteFileAfterObjectCreated` | bool | no | — | — | Delete local file after cloud upload |
| `createObjectsForExistingFiles` | bool | no | — | — | Upload existing files to cloud |
| `enableSignedDownloads` | bool | no | — | — | Enable signed download URLs |
| `fallbackToLocalOnMissingRemote` | bool | yes | — | — | Fallback to local URL when remote is missing |
| `fillUploadQueueInterval` | int | 60 | 30 | — | Interval in seconds to fill upload queue |
| `handleUploadQueueInterval` | int | 60 | 30 | — | Interval in seconds to handle upload queue |
| `uploadBatchSize` | int | 10 | 1 | 100 | Number of files per upload batch |
| `uploadConcurrency` | int | 1 | 1 | 10 | Number of concurrent uploads (CLI max 10, admin UI max 20) |
| `maxUploadRetryAttempts` | int | 3 | 1 | 10 | Maximum upload retry attempts |
| `signedUrlExpirySeconds` | int | 3600 | 120 | 604800 | Signed URL expiry time in seconds |

---

## `wp cloudsync integrations`

Manage plugin integrations (WooCommerce, EDD, image optimizers, etc.).

**Version:** PRO

### `wp cloudsync integrations list`

List all configured integrations and their enabled/disabled status.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--format=<format>` | No | table | Output format (table/json/csv) |

**Output columns:** Type, Integration, Enabled

```bash
wp cloudsync integrations list
wp cloudsync integrations list --format=json
```

### `wp cloudsync integrations enable <name>`

Enable a specific integration.

| Argument | Required | Description |
|----------|----------|-------------|
| `<name>` | **Yes** | Integration name (e.g., woocommerce, edd) |

```bash
wp cloudsync integrations enable woocommerce
wp cloudsync integrations enable edd
```

### `wp cloudsync integrations disable <name>`

Disable a specific integration.

| Argument | Required | Description |
|----------|----------|-------------|
| `<name>` | **Yes** | Integration name |

```bash
wp cloudsync integrations disable woocommerce
```

### `wp cloudsync integrations set <name> <key> <value>`

Set a specific setting for an integration.

| Argument | Required | Description |
|----------|----------|-------------|
| `<name>` | **Yes** | Integration name |
| `<key>` | **Yes** | Setting key within the integration |
| `<value>` | **Yes** | Value (yes/no/true/false or string/int) |

Only existing setting keys are accepted (validates against known keys for the integration).

```bash
# Enable signed URLs for WooCommerce downloads
wp cloudsync integrations set woocommerce enable_signed_urls yes
```

---

## `wp cloudsync objects`

Manage synced object link records (tracked files in cloud storage).

**Version:** PRO

### `wp cloudsync objects list`

List synced object link records with pagination and search.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--account=<id>` | No | active | Account ID (defaults to active account) |
| `--search=<term>` | No | — | Search term to filter objects |
| `--per-page=<n>` | No | 20 | Number of items per page |
| `--page=<n>` | No | 1 | Page number |
| `--format=<format>` | No | table | Output format (table/json/csv) |

**Output columns:** File Path, Object Name, Bucket, Public URL, Updated

```bash
# List objects for active account
wp cloudsync objects list

# Search for specific files
wp cloudsync objects list --search=image.jpg

# Paginate through results
wp cloudsync objects list --page=2 --per-page=10

# List objects for specific account as JSON
wp cloudsync objects list --account=my-account --format=json
```

### `wp cloudsync objects reupload`

Re-upload objects to cloud storage by enqueuing them.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--account=<id>` | No | active | Account ID |
| `--file-path=<path>` | No* | — | File path of a single object to re-upload |
| `--all` | No* | false | Re-upload all objects for the account |

*Either `--file-path` or `--all` must be provided.

```bash
# Re-upload a single file
wp cloudsync objects reupload --file-path=wp-content/uploads/2024/01/image.jpg

# Re-upload all objects for an account
wp cloudsync objects reupload --account=my-account --all
```

### `wp cloudsync objects delete`

Delete object link records (tracking records, not the cloud files themselves).

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--account=<id>` | No | active | Account ID |
| `--file-path=<path>` | No* | — | File path of a single record to delete |
| `--all` | No* | false | Delete all records for the account |
| `--yes` | No | false | Confirm bulk deletion (required with --all) |

*Either `--file-path` or `--all --yes` must be provided.

```bash
# Delete a single object record
wp cloudsync objects delete --file-path=wp-content/uploads/image.jpg

# Delete all object records for an account
wp cloudsync objects delete --account=my-account --all --yes
```

---

## `wp cloudsync license`

Manage PRO license key.

**Version:** PRO (always available, even before first activation)

The license command is always registered in the PRO plugin, allowing first-time activation via CLI. Alternative activation methods are also supported:
- **Environment variable:** `ONETEAMSOFTWARE_CLOUDSYNC_MASTER_LICENSE_KEY=your-key`
- **wp-config.php:** `define('ONETEAMSOFTWARE_CLOUDSYNC_MASTER_LICENSE_KEY', 'your-key');`
- **Admin UI:** Settings > CloudSync Master > License tab

### `wp cloudsync license status`

Show the current license key status (key is masked for security).

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--format=<format>` | No | table | Output format (table/json/csv) |

**Output columns:** Key (masked), Source (database/env/wp-config.php)

```bash
wp cloudsync license status
wp cloudsync license status --format=json
```

### `wp cloudsync license activate <key>`

Activate a license key.

| Argument | Required | Description |
|----------|----------|-------------|
| `<key>` | **Yes** | License key (format: XXXX-XXXX-XXXX-XXXX) |

Blocked if the license key is managed externally (via environment variable or wp-config.php constant).

```bash
wp cloudsync license activate ABCD-EFGH-IJKL-MNOP
```

### `wp cloudsync license deactivate`

Remove the license key.

Blocked if the license key is managed externally.

```bash
wp cloudsync license deactivate
```

---

## `wp cloudsync config`

Show configuration sources and generate wp-config.php snippets.

**Version:** PRO

### `wp cloudsync config show`

Display all configuration items with their sources (database, env, wp-config.php).

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--format=<format>` | No | table | Output format (table/json/csv) |

**Output columns:** Setting, Value, Source

Shows: license key (masked), accounts with provider/bucket, and any external settings.

```bash
wp cloudsync config show
wp cloudsync config show --format=json
```

### `wp cloudsync config generate`

Generate a `define()` PHP snippet for wp-config.php to hardcode an account configuration.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--account=<id>` | No | active | Account ID to generate config for |

Outputs a PHP `define('ONETEAMSOFTWARE_CLOUDSYNC_MASTER_ACCOUNTS', '...')` line ready to paste into wp-config.php. Internal fields (id, _source, last_tested_*, active, enabled) are stripped.

```bash
# Generate for active account
wp cloudsync config generate

# Generate for specific account
wp cloudsync config generate --account=my-r2-account
```

---

## `wp cloudsync migrate`

Detect and import settings from competitor cloud storage plugins.

**Version:** PRO

### Supported Competitors

| Plugin | Migration ID |
|--------|-------------|
| WP Offload Media | `wp-offload-media` |
| Media Cloud | `media-cloud` |
| Media Cloud Sync | `media-cloud-sync` |
| WP Stateless | `wp-stateless` |

### `wp cloudsync migrate detect`

Detect installed competitor plugins and show their configuration status.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--format=<format>` | No | table | Output format (table/json/csv) |

**Output columns:** Plugin, ID, Configured, Has Credentials

```bash
wp cloudsync migrate detect
wp cloudsync migrate detect --format=json
```

### `wp cloudsync migrate import`

Import settings and credentials from a competitor plugin. Creates a new account and sets it as active.

| Flag | Required | Default | Description |
|------|----------|---------|-------------|
| `--from=<competitor-id>` | **Yes** | — | Competitor plugin ID to import from |

Automatically deactivates existing accounts and creates a new account from the imported settings.

```bash
# Import from WP Offload Media
wp cloudsync migrate import --from=wp-offload-media

# Import from Media Cloud
wp cloudsync migrate import --from=media-cloud

# Verify the imported account works
wp cloudsync accounts test --account=<imported-id>
```
