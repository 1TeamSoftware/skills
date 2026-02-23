# WooCommerce WP-CLI: System Operations Reference

## Database Update — `wp wc update`

Run all pending WooCommerce database migrations.

```bash
wp wc update
```

No parameters. Outputs progress and final database version.

---

## HPOS (High-Performance Order Storage) — `wp wc hpos`

HPOS moves orders from WordPress `wp_posts` to dedicated custom tables for performance.

### Status

```bash
wp wc hpos status
```

Shows: HPOS enabled/disabled, compatibility mode, unsynced orders, cleanup-eligible orders.

### Enable HPOS

```bash
wp wc hpos enable
wp wc hpos enable --for-new-shop
wp wc hpos enable --with-sync
wp wc hpos enable --ignore-plugin-compatibility
```

| Option | Description |
|--------|-------------|
| `--for-new-shop` | Enable only on new installations |
| `--with-sync` | Also enable sync between datastores |
| `--ignore-plugin-compatibility` | Enable even if plugins are incompatible |

### Disable HPOS

```bash
wp wc hpos disable
wp wc hpos disable --with-sync
```

### Sync Orders Between Datastores

```bash
wp wc hpos sync
wp wc hpos sync --batch-size=200
```

| Option | Default | Description |
|--------|---------|-------------|
| `--batch-size` | 500 | Orders per batch |

### Count Unmigrated Orders

```bash
wp wc hpos count_unmigrated
```

Returns integer count.

### Verify Migrated Data

```bash
wp wc hpos verify_data
wp wc hpos verify_data --batch-size=100 --verbose
wp wc hpos verify_data --start-from=1000 --end-at=2000
wp wc hpos verify_data --re-migrate
wp wc hpos verify_data --order-types="shop_order,shop_order_refund"
```

| Option | Default | Description |
|--------|---------|-------------|
| `--batch-size` | 500 | Orders per batch |
| `--start-from` | 0 | Starting order ID |
| `--end-at` | -1 | Ending order ID (-1 = all) |
| `--verbose` | false | Show errors as they occur |
| `--order-types` | all types | Comma-separated order types |
| `--re-migrate` | false | Attempt re-migration of failed orders |

### Cleanup Post Data

Remove redundant post data for orders already migrated to HPOS.

```bash
wp wc hpos cleanup all
wp wc hpos cleanup all --batch-size=200
wp wc hpos cleanup 314
wp wc hpos cleanup 10-100 314
wp wc hpos cleanup all --force
```

| Option | Default | Description |
|--------|---------|-------------|
| `--batch-size` | 500 | Orders per batch (for `all`) |
| `--force` | false | Clean even if post appears recently updated |

### Diff (Compare Datastores)

```bash
wp wc hpos diff 42
wp wc hpos diff 42 --format=json
```

Shows differences for an order between HPOS tables and posts.

### Backfill (Copy Data Between Datastores)

```bash
wp wc hpos backfill 42 --from=hpos --to=posts
wp wc hpos backfill 42 --from=posts --to=hpos
wp wc hpos backfill 42 --from=hpos --to=posts --meta_keys="key1,key2"
wp wc hpos backfill 42 --from=hpos --to=posts --props="status,total"
```

| Option | Description |
|--------|-------------|
| `--from` | Source: `hpos` or `posts` (required) |
| `--to` | Destination: `hpos` or `posts` (required) |
| `--meta_keys` | Comma-separated meta keys to backfill |
| `--props` | Comma-separated order properties to backfill |

### Compatibility Mode

```bash
wp wc hpos compatibility-mode enable
wp wc hpos compatibility-mode disable
```

Compatibility mode keeps both datastores in sync.

### Compatibility Info

```bash
wp wc hpos compatibility-info
wp wc hpos compatibility-info --include-inactive
wp wc hpos compatibility-info --display-filenames
```

Shows plugin HPOS compatibility status.

### Deprecated COT Commands (Aliases)

```bash
wp wc cot count_unmigrated  → wp wc hpos count_unmigrated
wp wc cot sync              → wp wc hpos sync
wp wc cot verify_cot_data   → wp wc hpos verify_data
wp wc cot enable            → wp wc hpos enable
wp wc cot disable           → wp wc hpos disable
```

---

## Product Attributes Lookup Table (PALT) — `wp wc palt`

Manages the lookup table used for faster product attribute filtering.

### Info

```bash
wp wc palt info
```

Shows: table name, usage status, row count, product count, regeneration status.

### Enable / Disable

```bash
wp wc palt enable
wp wc palt enable --force
wp wc palt disable
```

### Regenerate All

```bash
wp wc palt regenerate
wp wc palt regenerate --force
wp wc palt regenerate --from-scratch
wp wc palt regenerate --batch-size=20
wp wc palt regenerate --disable-db-optimization
```

| Option | Default | Description |
|--------|---------|-------------|
| `--force` | false | Skip confirmation |
| `--from-scratch` | false | Start fresh |
| `--batch-size` | 10 | Products per batch |
| `--disable-db-optimization` | false | Skip DB optimization |

### Regenerate for Single Product

```bash
wp wc palt regenerate_for_product 123
wp wc palt regenerate_for_product 123 --disable-db-optimization
```

### Background Regeneration

```bash
wp wc palt initiate_regeneration
wp wc palt initiate_regeneration --force
wp wc palt resume_regeneration
wp wc palt abort_regeneration
wp wc palt abort_regeneration --cleanup
wp wc palt cleanup_regeneration_progress
```

| Command | Description |
|---------|-------------|
| `initiate_regeneration` | Start background regeneration |
| `resume_regeneration` | Resume aborted regeneration |
| `abort_regeneration` | Stop in-progress regeneration |
| `cleanup_regeneration_progress` | Remove temporary tracking data |

---

## Blueprint Import/Export — `wp wc blueprint`

Requires WooCommerce 9.9+. Enable via WooCommerce > Settings > Advanced > Features.

### Export Store Configuration

```bash
wp wc blueprint export ./store-config.json --user=1
wp wc blueprint export ./store-config.json --steps="settings,plugins,theme" --user=1
```

| Option | Description |
|--------|-------------|
| `--steps` | Comma-separated steps to include in export |

**Exported data:** General settings, product settings, tax settings/rates, shipping zones/methods,
payment gateway settings (excluding credentials), account/privacy settings, advanced settings,
active WordPress.org plugins and themes.

**Not exported:** Products, orders, customers, payment credentials, premium plugins, custom DB tables.

### Import Store Configuration

```bash
wp wc blueprint import ./store-config.json --user=1
wp wc blueprint import ./store-config.json --show-messages=all --user=1
wp wc blueprint import ./store-config.json --show-messages=error --user=1
```

| Option | Description |
|--------|-------------|
| `--show-messages` | Verbosity: `all`, `error`, `info`, `debug` |

**Security:** Import restricted to Coming Soon mode by default.
Override with `ALLOW_BLUEPRINT_IMPORT_IN_LIVE_MODE` constant in `wp-config.php`.

**Logging:** Import operations logged to WooCommerce > Status > Logs with source `wc-blueprint`.

---

## System Tools — `wp wc tool`

### List Available Tools

```bash
wp wc tool list --user=1
wp wc tool list --user=1 --format=json
```

### Run a Tool

```bash
wp wc tool run <tool_id> --user=1
```

**Available Tools:**

| Tool ID | Description |
|---------|-------------|
| `clear_transients` | Clear product/shop transients cache |
| `clear_expired_transients` | Clear ALL expired transients |
| `delete_orphaned_variations` | Delete variations with no parent product |
| `recount_terms` | Recount product category/tag terms |
| `install_pages` | Install missing WooCommerce pages (cart, checkout, my account) |
| `delete_taxes` | Delete ALL tax rates (use with caution!) |
| `reset_tracking` | Reset usage tracking opt-in |
| `regenerate_thumbnails` | Regenerate product image thumbnails |
| `db_update_routine` | Run database update routines |

**Examples:**

```bash
# Clear all caches
wp wc tool run clear_transients --user=1
wp wc tool run clear_expired_transients --user=1

# Fix product counts
wp wc tool run recount_terms --user=1

# Install default pages
wp wc tool run install_pages --user=1

# Clean up orphaned data
wp wc tool run delete_orphaned_variations --user=1

# Nuclear: delete all tax rates
wp wc tool run delete_taxes --user=1
```

---

## WooCommerce.com Connection — `wp wc com`

### Connect

```bash
wp wc com connect
wp wc com connect --password=APPLICATION_PASSWORD
wp wc com connect --force
```

| Option | Description |
|--------|-------------|
| `--password` | Application password (prompted if not provided) |
| `--force` | Force reconnection |

### Disconnect

```bash
wp wc com disconnect
wp wc com disconnect --yes
```

### List Extensions

```bash
wp wc com extension list
wp wc com extension list --format=json
wp wc com extension list --fields=product_slug,product_name,expired
```

**Fields:** product_slug, product_name, auto_renew, expires_on, expired, sites_max, sites_active, maxed

### Install Extension

```bash
wp wc com extension install automatewoo
wp wc com extension install automatewoo --activate
wp wc com extension install automatewoo --force
wp wc com extension install automatewoo --activate-network
```

| Option | Description |
|--------|-------------|
| `--force` | Overwrite existing installation |
| `--activate` | Activate after install |
| `--activate-network` | Network activate (multisite) |
| `--insecure` | Skip SSL verification |

---

## Webhooks — `wp wc webhook`

### List Webhooks

```bash
wp wc webhook list --user=1
wp wc webhook list --user=1 --status=active
wp wc webhook list --user=1 --format=json
```

### Create Webhook

```bash
wp wc webhook create \
  --name="Order Created" \
  --topic="order.created" \
  --delivery_url="https://example.com/webhook/orders" \
  --secret="my-webhook-secret" \
  --user=1

wp wc webhook create \
  --name="Product Updated" \
  --topic="product.updated" \
  --delivery_url="https://example.com/webhook/products" \
  --status="active" \
  --user=1
```

**Webhook Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--name` | string | Webhook name |
| `--status` | string | active, paused, disabled |
| `--topic` | string | Event topic (see below) |
| `--delivery_url` | string | Payload destination URL (HTTPS) |
| `--secret` | string | HMAC-SHA256 signing secret |

**Available Topics:**

| Topic | Trigger |
|-------|---------|
| `order.created` | New order |
| `order.updated` | Order updated |
| `order.deleted` | Order deleted |
| `order.restored` | Order restored from trash |
| `product.created` | New product |
| `product.updated` | Product updated |
| `product.deleted` | Product deleted |
| `product.restored` | Product restored |
| `customer.created` | New customer |
| `customer.updated` | Customer updated |
| `customer.deleted` | Customer deleted |
| `coupon.created` | New coupon |
| `coupon.updated` | Coupon updated |
| `coupon.deleted` | Coupon deleted |
| `coupon.restored` | Coupon restored |
| `action.woocommerce_*` | Custom action hook |

### Get, Update, Delete Webhook

```bash
wp wc webhook get 1 --user=1
wp wc webhook update 1 --status=paused --user=1
wp wc webhook update 1 --delivery_url="https://new-endpoint.com/hook" --user=1
wp wc webhook delete 1 --force=true --user=1
```

### Webhook Deliveries

```bash
wp wc webhook_delivery list 1 --user=1
wp wc webhook_delivery get 1 5 --user=1
```

---

## Tracker — `wp wc tracker`

### View Tracker Snapshot

```bash
wp wc tracker snapshot
wp wc tracker snapshot --format=json
wp wc tracker snapshot --format=yaml
```

Shows WooCommerce usage tracking data for debugging and transparency.

---

## Action Scheduler — `wp action-scheduler`

WooCommerce uses Action Scheduler for background task processing.

### List Scheduled Actions

```bash
wp action-scheduler action list
wp action-scheduler action list --status=pending
wp action-scheduler action list --group=woocommerce
wp action-scheduler action list --per_page=50
wp action-scheduler action list --format=json
wp action-scheduler action list --hook=woocommerce_deliver_webhook_async
```

### Create Scheduled Action

```bash
wp action-scheduler action create <hook> [--args=<args>] [--group=<group>] [--cron=<cron>] [--start=<start>]
```

### Get Action Details

```bash
wp action-scheduler action get <id>
wp action-scheduler action get <id> --format=json
```

### Run Specific Actions

```bash
wp action-scheduler action run <id>...
```

### Cancel Actions

```bash
wp action-scheduler action cancel <hook>
wp action-scheduler action cancel <hook> --group=<group>
```

### Generate Actions

```bash
wp action-scheduler action generate <hook> [--count=<count>] [--group=<group>] [--args=<args>]
```

### Delete Actions

```bash
wp action-scheduler action delete <id>...
```

### View Action Logs

```bash
wp action-scheduler action logs <id>
```

### Get Next Scheduled Action

```bash
wp action-scheduler action next <hook>
```

### Run Pending Queue

```bash
wp action-scheduler run
wp action-scheduler run --batch-size=100
wp action-scheduler run --hooks=woocommerce_deliver_webhook_async
wp action-scheduler run --group=woocommerce
wp action-scheduler run --force
```

### Clean Up Old Actions

```bash
wp action-scheduler clean
wp action-scheduler clean --batch-size=100
wp action-scheduler clean --status=complete,failed,canceled
```

### System Information

```bash
wp action-scheduler status
wp action-scheduler version
wp action-scheduler data-store
wp action-scheduler runner
wp action-scheduler source
```

### Fix Schema

```bash
wp action-scheduler fix-schema
```

---

## WP-CLI Plugin Management (WordPress Core)

Standard WordPress CLI commands for WooCommerce plugin management:

```bash
# Install WooCommerce
wp plugin install woocommerce --activate

# Update WooCommerce
wp plugin update woocommerce

# Check version
wp plugin get woocommerce --field=version

# Deactivate
wp plugin deactivate woocommerce

# List all active plugins
wp plugin list --status=active
```
