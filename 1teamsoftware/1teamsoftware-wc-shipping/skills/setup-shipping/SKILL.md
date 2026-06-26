---
name: setup-shipping
description: "Complete shipping plugin setup for Free and PRO: version-check the install, scan products and orders, interview the merchant about their needs, configure origin/boxes/services/zones (and labels + tracking when PRO), and verify end-to-end. Use when: (1) user wants to configure shipping from scratch, (2) setting up a new WooCommerce store for shipping, (3) user says 'configure my shipping', 'set up shipping', 'help me with shipping', (4) initial plugin setup. Works with all carrier plugins (Shippo, EasyPost, FedEx, UPS, ShipEngine, ShipStation, ShipMondo, StallionExpress, Chitchats)."
---

# Shipping Setup: SCAN, ASK, CONFIGURE, VERIFY

## Arguments: $ARGUMENTS

End-to-end, needs-first shipping configuration. This skill version-checks the install, scans the store, interviews the merchant ONE question at a time about what they actually need, then configures only what the answers justify — origin, boxes, services, zones (and labels/shipments/tracking when PRO is active and wanted). Every shortcut (skipping boxes, filtering out international services, leaving zones global) is confirmed with the merchant, never applied silently.

The skill serves both Free and PRO. Edition is detected via `wp <NAMESPACE> license status` (and command availability). The labels/shipments/tracking phases run only when PRO is active AND the merchant's goals include them.

---

## Step 0: Discover the Plugin

```bash
wp plugin list --status=active --format=csv --fields=name,title 2>&1 | grep shipping
```

Store the namespace for all subsequent `<NAMESPACE>` references. If no shipping plugin is active, ask the user which one to activate.

---

## Step 1: VERSION GATE

Before configuring anything, confirm the installed plugin is current. A per-carrier current-known-version table ships with this skill — see [Version Table](#version-table) at the end of this file.

1. Read the installed version:

```bash
wp <NAMESPACE> status --format=json
```

`status` returns a list of `{field, value}` records (version, carrier, sandbox/debug, origin, instance count). Find the record whose `field` is `version` and read its `value`.

2. Map the namespace to its row in the [Version Table](#version-table) and read `KNOWN_LATEST_VERSION`.

3. Semver-compare installed vs. known. If the installed version is older, present a non-blocking notice:

> "Installed Shippo plugin is **2.4.8**; the current release is **2.4.10**. Updating is recommended before configuring. Download the latest from https://1teamsoftware.com/my-account/downloads/ — want to proceed anyway?"

4. On "no," stop and let the user update. On "yes," continue. The gate never hard-blocks.

### Caveat — bundled-skill staleness

The version table ships bundled inside the plugin, so a customer running an old plugin also runs an old skill with an old table. The gate therefore only fires when **the skill is newer than the installed plugin** — the realistic support scenario (a fresh skill / support agent pointed at a customer's older site). It will always match inside a self-contained install, which is harmless.

---

## Step 2: AUTO-SCAN

Gather the full picture before asking any questions. Run all data collection commands first, then present a consolidated summary. No user interaction is required to gather this.

### Step 2a: Product Analysis

```bash
wp <NAMESPACE> products audit --format=json
```

Returns structured JSON with:
- `total_products`, `products_with_weight`, `products_with_dimensions`
- `products_missing_weight`, `products_missing_dimensions`
- `products_complete`, `completeness_pct`
- `units` (weight, dimension)
- `weight_range` (min, max) and `dimension_range` (min/max for length, width, height)

```bash
wp <NAMESPACE> products stats --format=json
```

Returns structured JSON with:
- `summary` -- total_physical, with_complete_data, weight stats (min/max/avg), dimension stats
- `size_distribution` -- array of {category, threshold, count, pct} for tiny/small/medium/large/oversized
- `top_products_by_volume` -- top 20 products sorted by volume with id, name, dimensions, weight

Extract from the combined output:
- Total products by type from `stats.summary.total_physical` and `stats.summary.with_complete_data`
- Weight/dimension ranges from `stats.summary.weight` and `stats.summary.dimensions`
- Products missing weight from `audit.products_missing_weight`
- Products missing dimensions from `audit.products_missing_dimensions`
- Sample products with dimensions from `stats.top_products_by_volume` (largest products)

Also note `audit.total_products` vs `stats.summary.total_physical`: ProductsCommand automatically excludes virtual and downloadable products, so a catalog that is mostly virtual will show a small `total_physical`. That ratio is what drives the virtual-catalog confirmation in Step 3.

### Step 2b: Order Analysis

```bash
wp <NAMESPACE> products orders --format=json
```

Returns structured JSON with:
- `order_count` -- total completed/processing orders
- `date_range` -- {from, to} dates
- `item_count_distribution` -- array of {items, count, pct}
- `top_destinations` -- array of {state, count, pct}
- `domestic_vs_international` -- {domestic, international}
- `largest_multi_item_orders` -- array of {order_id, items, total_volume, total_weight}

Extract:
- Order count and date range from `order_count` and `date_range`
- Top shipping destinations from `top_destinations`
- International vs domestic split from `domestic_vs_international`

If `order_count` is 0, the order-driven box and zone suggestions in later steps are based on the catalog alone (see Step 3 confirmation).

### Step 2c: Current Plugin State

```bash
wp <NAMESPACE> settings list
wp <NAMESPACE> validate
wp <NAMESPACE> zones
```

Review what is already configured: API token, origin address, boxes, services, zone coverage. `validate` returns a list of `{validator, status, message}` records. `zones` returns zone records with a `plugin_active` flag.

### Step 2d: Edition Detection (Free vs PRO)

```bash
wp <NAMESPACE> license status 2>&1
```

If `license status` is recognized, the install is PRO and labels/shipments/tracking are available (subject to the merchant's goals). If WP-CLI returns "Unknown command" / similar, the install is Free; skip the PRO-only phases later. Command availability can be used as a fallback: `wp <NAMESPACE> boxes presets --format=json` is also PRO-only and will report the same way.

### Step 2e: Present Consolidated Store Scan

```
STORE SCAN
----------
Products: X physical, Y with complete data (Z%)
  Missing weight: N | Missing dimensions: M
  Weight range: A to B <unit> | Dimension range: C x D to E x F <unit>
  Size clusters: tiny X%, small Y%, medium Z%, large W%, oversized V%

Orders: N total (from DATE to DATE)   [or: "No completed orders yet"]
  Top destinations: <state list with percentages>
  Domestic: D | International: I

Edition: Free | PRO (license <active/inactive>)
Current config: API [set/missing], Origin [set/missing], Boxes [N/none], Services [N/none]
Zones: Plugin in N zones / not in any zone
```

---

## Step 3: NEEDS INTERVIEW (one question at a time)

Ask the merchant their goals, seeded by what the scan detected. **Every detected condition is surfaced as a confirmation, never a silent skip.** Ask ONE question at a time and record the answers.

- **Virtual / dominantly virtual catalog** (audit + stats show few physical products):
  > "Most of your products are virtual. Do you still need live shipping rates?"
  - Record `catalog_is_virtual` and, if they confirm they don't ship physical goods, end the flow after recording goals (no boxes/zones needed).

- **No international orders / domestic-only signals** (from `domestic_vs_international`):
  > "I see no international orders. Domestic only, or also international?"
  - Record `ships_international`.

- **No completed orders** (`order_count` is 0):
  > "No orders yet, so I'll base box and zone suggestions on the catalog. Sound good?"
  - Record `has_orders = false`. (On "no," offer to wait or proceed purely on catalog stats.)

- **Goals capture** (always ask):
  > "What are you trying to do — just live rates, or also labels and tracking? Per-region pricing?"
  - Record `wants_rates`, `wants_labels_tracking` (only meaningful when PRO is active), and `wants_per_region_customization`.

Record at minimum: `wants_rates`, `wants_labels_tracking` (PRO), `ships_international`, `wants_per_region_customization`, `has_orders`, `catalog_is_virtual`.

---

## Step 4: ZONE DECISION (suggest on divergence, confirm before enabling per-zone)

Compute **divergence**. Divergence is true when EITHER:

- `ships_international` is true, OR
- `wants_per_region_customization` is true (different markup / services / boxes per region).

### If divergent

Present the suggestion, explain why, and ask:

> "You ship internationally [or: want per-region pricing]. International services differ from domestic and you may want a different markup overseas. I can enable per-zone configuration so each zone gets its own boxes/services. Want me to?"

- On **yes**: enable per-zone configuration, add the method to the needed zones, and apply per-instance overrides where divergence is wanted.
  ```bash
  wp <NAMESPACE> settings set shippingZones yes
  wp wc shipping_zone list --fields=id,name --format=table --user=1
  wp wc shipping_zone_method create --zone_id=ZONE_ID --method_id=<NAMESPACE> --user=1
  # Per-instance overrides (customizes one zone without touching global defaults):
  wp <NAMESPACE> settings set boxes '[...]' --instance=N
  wp <NAMESPACE> settings set services '{...}' --instance=N
  ```
- On **no**: proceed global-only (below).

### If not divergent (global-only path)

Do **not** flip `shippingZones yes`. One set of global boxes/services applies everywhere. WooCommerce still requires the method in at least one zone for rates to appear at checkout, so add the method to the minimal set of zones required for checkout coverage:

- Always: the domestic zone.
- Only if `ships_international`: Rest of World (or the relevant international zone).

```bash
wp wc shipping_zone list --fields=id,name --format=table --user=1
wp wc shipping_zone_method create --zone_id=<domestic_zone_id> --method_id=<NAMESPACE> --user=1
# Only if ships_international:
wp wc shipping_zone_method create --zone_id=<rest_of_world_id> --method_id=<NAMESPACE> --user=1
```

Note: "global-only" means "one method instance, global settings, no per-zone overrides" — not "zero zones." The method must be present in at least one zone for rates to render at checkout.

Verify coverage either way:
```bash
wp <NAMESPACE> zones
```

---

## Step 5: CONFIGURE (each phase conditional on confirmed goals)

Work through the phases that apply. Skip a phase only when a Step 3 answer justifies it, and say so out loud ("Skipping boxes — you confirmed the catalog is virtual.").

### 5a. Fix Product Data (only if the scan found missing weight/dimensions)

If the scan shows products with missing weight or dimensions:

> "Incomplete products: N missing weight, M missing dimensions. Products without data cannot get accurate rates."

1. Run `wp <NAMESPACE> products audit --detailed --format=json` for product-level lists
2. Research specs, present findings, apply user-approved fixes
3. Ask: "Should I fix the missing product data first, or skip and configure shipping with what we have?"

For detailed product fix instructions, use the `audit-products` skill approach:
- Update simple products: `wp wc product update <id> --weight='<value>' --dimensions='{...}' --user=1`
- Update variable products: fix parent AND all variations

### 5b. Boxes (skipped if `catalog_is_virtual` was confirmed)

Analyze the catalog and recommend boxes using data from Step 2a. Skip this phase entirely if the merchant confirmed a virtual-only catalog.

1. **Size distribution** from `products stats` -- identify dominant size clusters
2. **Order patterns** from `products orders` -- multi-item order volumes (only if `has_orders`)
3. **Carrier presets** (PRO):

```bash
wp <NAMESPACE> boxes presets --format=json
```

4. **Test fit** for each candidate box:

```bash
wp <NAMESPACE> products fit-box --length=L --width=W --height=H --format=json
```

Returns: `products_fit`, `coverage_pct`, `unfit_products_sample`.

5. Present recommendations with coverage analysis
6. Apply approved boxes:

```bash
wp <NAMESPACE> settings set boxes '[...]'
```

Ask the user to approve before applying.

**Box type strategy:**
- `type: "parcel"` -- ALL carriers quote. Standard dimensional weight pricing.
- `type: "<carrier-specific ID>"` -- Only that carrier quotes. Unlocks special rates.

### 5c. Origin, API Credentials, Services

Ask the user for required information ONE QUESTION AT A TIME.

**Origin address:**
> "Where do you ship from? I need street, city, state, ZIP, and country."

If already set: "Your origin is currently: X. Is this correct?"

```bash
wp <NAMESPACE> settings set origin '{"name":"Company","address":"123 Main St","city":"City","state":"ST","postcode":"00000","country":"US","phone":"+1 555 123 4567","email":"ship@example.com"}'
```

Required fields: `address`, `city`, `state`, `postcode`, `country`. Optional: `name`, `phone`, `email`.

**API credentials:**
> "What is your API key?"

```bash
wp <NAMESPACE> settings set testApiToken "<token>"
```

Verify connectivity. `status` returns a list of `{field, value}` records (version, carrier, sandbox/debug, origin, instance count) — there is NO API-connectivity field. Confirm credentials work by running a live rate quote and treating a successful result as "connected":
```bash
wp <NAMESPACE> status --format=json
wp <NAMESPACE> rates quote --products=<id> --destination="123 Main St, New York, NY 10005, US" --format=json
```

If rates come back, the API is connected.

**Services:**
Show available services and ask which to enable. `services` returns a list of `{service_id, name, enabled}` records — read `service_id` from each record.

```bash
wp <NAMESPACE> services --format=json
```

Apply approved services:
```bash
wp <NAMESPACE> settings set services '{...}'
```

Services use a keyed JSON object: `{"service_id": {"enabled": true, "name": "Display Name"}}`

**Filter out international service IDs when `ships_international` is false.** International services have different IDs from domestic (e.g., `usps_priority_international` vs `usps_priority`). Only include international service IDs when the merchant confirmed international shipping in Step 3.

### 5d. Zones

Apply the zone decision from Step 4 (either per-zone with overrides, or global-only with minimal zone coverage).

### 5e. Labels / Shipments / Tracking (PRO only, only when `wants_labels_tracking`)

This phase runs only when (a) Step 2d detected PRO and (b) Step 3 recorded `wants_labels_tracking = true`. Otherwise the skill stops after rates configuration.

When it runs, cover:
- Label purchase defaults (printer format, default service, etc.)
- Shipment creation workflow (single vs batch via `--orders=<ids>`)
- Tracking notifications (customer emails on status change)

Commands are PRO-only (`labels`, `shipments`, `track`, `manifest`). Defer to the [`cli-reference`](../cli-reference/SKILL.md) subskill for arguments and JSON shapes, and confirm each default with the merchant before applying.

---

## Step 6: VERIFY

Run end-to-end verification after configuration.

```bash
# Validate all settings
wp <NAMESPACE> validate --format=json

# Check status
wp <NAMESPACE> status --format=json

# Test domestic rate
wp <NAMESPACE> rates quote --products=<id> --destination="<origin address>" --format=json

# Check zone coverage
wp <NAMESPACE> zones
```

Find a test product with weight > 0:
```bash
wp wc product list --status=publish --fields=id,name,weight --format=json --user=1
```

Only if `ships_international`:
```bash
wp <NAMESPACE> rates quote --products=<id> --destination="123 Test St, Toronto, ON M5H 2X1, CA" --format=json
```

### Present Final Results

```
SETUP COMPLETE
--------------
API: Connected (sandbox/test mode)
Origin: 123 Main St, San Francisco, CA 94105
Boxes: N configured   [or: "skipped — virtual catalog"]
Services: N enabled   (domestic only | domestic + international)
Zones: Plugin active in N zones (per-zone overrides | global-only)

Rate Test:
  Domestic: Service Name $X.XX
  International: Service Name $Y.YY (only if ships_international)

Action Items:
  - N products still missing dimensions
  - Switch to live mode when ready: set liveApiToken, then set sandbox no
  - Disable debug in production: set debug no
```

---

## Flow Summary

```
Step 0: DISCOVER PLUGIN
  -> active shipping plugin + namespace

Step 1: VERSION GATE
  -> status version vs. KNOWN_LATEST_VERSION
  -> non-blocking update notice + downloads link

Step 2: AUTO-SCAN
  -> products audit + products stats + products orders
  -> settings list + validate + zones
  -> license status -> edition (Free/PRO)
  -> Present consolidated STORE SCAN

Step 3: NEEDS INTERVIEW (one question at a time)
  -> virtual catalog? international? orders? goals?
  -> every condition surfaced as a CONFIRMATION
  -> record wants_rates, wants_labels_tracking, ships_international,
     wants_per_region_customization, has_orders, catalog_is_virtual

Step 4: ZONE DECISION
  -> divergent (international OR per-region)? -> suggest per-zone, confirm
  -> otherwise global-only with minimal zone coverage

Step 5: CONFIGURE (conditional on confirmed goals)
  -> fix product data (only if missing)
  -> boxes (skip if virtual)
  -> origin, API, services (filter international services if domestic-only)
  -> zones (per Step 4)
  -> labels/shipments/tracking (PRO + wants_labels_tracking only)

Step 6: VERIFY
  -> validate, status, domestic rate
  -> international rate ONLY if ships_international
  -> Present SETUP COMPLETE + action items
```

Ask questions ONE AT A TIME. Present clear progress at each step transition. Do not proceed to the next step until the current one is complete.

---

## Error Recovery

- **"Setting is locked by static configuration (wp-config.php)"** -- Site admin has locked critical settings. Update wp-config.php directly.
- **"No rates returned"** -- Check API token, origin address, product weight/dimensions, zone coverage.
- **"No rates at checkout but CLI rates work"** -- Plugin not in the shipping zone matching the customer address. Run `wp <NAMESPACE> zones` to inspect coverage; it prints a ready-to-run fix command only in the no-zone / Rest-of-World case, not when the plugin is simply missing from one specific zone. To add the plugin to a specific zone (which the skill does intentionally in Step 4/5 as part of zone-coverage setup), use `wp wc shipping_zone_method create --zone_id=<id> --method_id=<NAMESPACE> --user=1`.
- **"Invalid boxes format"** -- Each box requires `boxName`, `type`, `length`, `width`, `height`. `enabled` and `weight` are optional.
- **ProductsCommand not found** -- The `products audit/stats/orders` commands require an up-to-date version of the shipping plugin. This is exactly the case the Step 1 version gate catches; update the plugin first.
- **"Unknown command" for `license` / `boxes`** -- The install is Free, not PRO. Skip the labels/shipments/tracking phase and the `boxes presets` step; configure Free-rated settings only.

---

## Technical Notes

1. **Structured JSON from CLI** -- The `products audit`, `products stats`, and `products orders` commands return structured JSON. All product and order analysis uses these commands. No raw SQL or `wp db query` is needed.
2. **Managed host compatibility** -- Because all data collection uses WP-CLI commands rather than direct database queries, this skill works on managed hosts where `wp db query` is restricted.
3. **Caching** -- ProductsCommand caches results for 1 hour. Product edits invalidate the cache automatically.
4. **HPOS compatibility** -- The `products orders` command uses `wc_get_orders()` internally, which works with both traditional wp_posts storage and custom order tables.
5. **Units** -- The `products audit` and `products stats` output includes `units.weight` and `units.dimension`. Use these for all display and conversion rather than separate `wp option get` calls.
6. **Variable products** -- Audit counts automatically handle parent fallback for variations. When fixing product data, always update both parent AND all variations.
7. **Virtual/downloadable exclusion** -- All ProductsCommand subcommands automatically exclude virtual and downloadable products, so a dominantly-virtual catalog shows a small `total_physical`. That ratio is what drives the virtual-catalog confirmation in Step 3.
8. **Edition detection** -- PRO is detected via `wp <NAMESPACE> license status` (and the availability of PRO-only commands like `boxes presets`). Free installs report "Unknown command" for these; the skill treats that as Free and skips PRO-only phases.
9. **Zone coverage is required** -- WooCommerce requires the method in at least one zone for rates to appear at checkout. The "global-only" path in Step 4 still adds the method to the domestic zone (and Rest of World only if international); it just does not enable per-zone overrides.

---

## Version Table

Per-carrier current-known-version, keyed by CLI namespace. Bump at each release, in lockstep with the plugin version sync across the family. When the installed version (read from `wp <NAMESPACE> status`) is older than the value listed here, Step 1 surfaces a non-blocking update notice.

```yaml
# Bump at release, in lockstep with the plugin version sync.
wc-shippo-shipping:           2.4.10
wc-easypost-shipping:         2.4.9
wc-fedex-shipping:            1.5.0
wc-ups-shipping:              TBD-at-release   # TODO: fill at release; no local source available
wc-shipstation-shipping-v2:   3.2.11
wc-shipengine-shipping:       1.6.10
wc-shipmondo-shipping:        1.4.0
wc-chitchats-shipping:        2.1.9
wc-stallionexpress-shipping:  1.5.9
```

The legacy ShipStation API v1 plugin uses namespace `wc-shipstation-shipping`; the current plugin is API v2 (`wc-shipstation-shipping-v2`). Confirm which one is active via `wp help | grep shipping`.
