---
name: setup-shipping
description: "Complete shipping plugin setup: scan products and orders, ask targeted questions, configure carrier settings and boxes, verify end-to-end. Use when: (1) user wants to configure shipping from scratch, (2) setting up a new WooCommerce store for shipping, (3) user says 'configure my shipping', 'set up shipping', 'help me with shipping', (4) initial plugin setup. Works with all carrier plugins (Shippo, EasyPost, FedEx, UPS, ShipEngine, ShipStation, ShipMondo, StallionExpress, Chitchats)."
---

# Shipping Setup: SCAN, ASK, CONFIGURE, VERIFY

## Arguments: $ARGUMENTS

End-to-end shipping configuration. This skill runs a full scan of the store, asks targeted questions, configures carrier settings and boxes, and verifies everything works.

---

## Discover the Plugin

```bash
wp plugin list --status=active --format=csv --fields=name,title 2>&1 | grep shipping
```

Store the namespace for all subsequent `<NAMESPACE>` references. If no shipping plugin is active, ask the user which one to activate.

---

## Step 1: SCAN

Gather the full picture before asking any questions. Run all data collection commands first, then present a consolidated summary.

### Step 1a: Product Analysis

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

### Step 1b: Order Analysis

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

If `order_count` is 0, skip order-dependent recommendations.

### Step 1c: Current Plugin State

```bash
wp <NAMESPACE> settings list
wp <NAMESPACE> validate
wp <NAMESPACE> zones
```

Review what is already configured: API token, origin address, boxes, services, zone coverage.

### Step 1d: Present Scan Summary

```
STORE SCAN
----------
Products: X physical, Y with complete data (Z%)
  Missing weight: N | Missing dimensions: M
  Weight range: A to B <unit> | Dimension range: C x D to E x F <unit>
  Size clusters: tiny X%, small Y%, medium Z%, large W%, oversized V%

Orders: N total (from DATE to DATE)
  Top destinations: <state list with percentages>
  Domestic: D | International: I

Current config: API [set/missing], Origin [set/missing], Boxes [N/none], Services [N/none]
Zones: Plugin in N zones / not in any zone
```

---

## Step 2: FIX PRODUCT DATA (if needed)

If the scan shows products with missing weight or dimensions:

"Incomplete products: N missing weight, M missing dimensions. Products without data cannot get accurate rates."

1. Run `wp <NAMESPACE> products audit --detailed --format=json` for product-level lists
2. Research specs, present findings, apply user-approved fixes
3. Ask: "Should I fix the missing product data first, or skip and configure shipping with what we have?"

Products without weight/dimensions will not get accurate rates. Recommend fixing before proceeding.

For detailed product fix instructions, use the `audit-products` skill approach:
- Update simple products: `wp wc product update <id> --weight='<value>' --dimensions='{...}' --user=1`
- Update variable products: fix parent AND all variations

---

## Step 3: CONFIGURE BOXES

Analyze the catalog and recommend boxes using data from Step 1a.

1. **Size distribution** from `products stats` -- identify dominant size clusters
2. **Order patterns** from `products orders` -- multi-item order volumes (if orders exist)
3. **Carrier presets**:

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

---

## Step 4: CONFIGURE CARRIER

Ask the user for required information ONE QUESTION AT A TIME.

### 4a. Origin address

"Where do you ship from? I need street, city, state, ZIP, and country."

If already set: "Your origin is currently: X. Is this correct?"

```bash
wp <NAMESPACE> settings set origin '{"name":"Company","address":"123 Main St","city":"City","state":"ST","postcode":"00000","country":"US","phone":"+1 555 123 4567","email":"ship@example.com"}'
```

Required fields: `address`, `city`, `state`, `postcode`, `country`. Optional: `name`, `phone`, `email`.

### 4b. API credentials

"What is your API key?"

```bash
wp <NAMESPACE> settings set testApiToken "<token>"
```

Verify connectivity. `status` returns a list of `{field, value}` records (version, carrier, sandbox/debug, origin, instance count) — there is NO API-connectivity field. Confirm credentials work by running a live rate quote and treating a successful result as "connected":
```bash
wp <NAMESPACE> status --format=json
wp <NAMESPACE> rates quote --products=<id> --destination="123 Main St, New York, NY 10005, US" --format=json
```

If rates come back, the API is connected.

### 4c. Services

Show available services and ask which to enable. `services` returns a list of `{service_id, name, enabled}` records — read `service_id` from each record.

```bash
wp <NAMESPACE> services --format=json
```

Apply approved services:
```bash
wp <NAMESPACE> settings set services '{...}'
```

Services use a keyed JSON object: `{"service_id": {"enabled": true, "name": "Display Name"}}`

### 4d. Shipping zones

```bash
wp <NAMESPACE> settings set shippingZones yes
wp wc shipping_zone list --fields=id,name --format=table --user=1
```

Add to zones:
```bash
wp wc shipping_zone_method create --zone_id=ZONE_ID --method_id=<NAMESPACE> --user=1
```

Verify zone coverage:
```bash
wp <NAMESPACE> zones
```

---

## Step 5: VERIFY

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

If testing international:
```bash
wp <NAMESPACE> rates quote --products=<id> --destination="123 Test St, Toronto, ON M5H 2X1, CA" --format=json
```

### Present final results

```
SETUP COMPLETE
--------------
API: Connected (sandbox/test mode)
Origin: 123 Main St, San Francisco, CA 94105
Boxes: N configured
Services: N enabled
Zones: Plugin active in N zones

Rate Test:
  Domestic: Service Name $X.XX
  International: Service Name $Y.YY (if tested)

Action Items:
  - N products still missing dimensions
  - Switch to live mode when ready: set liveApiToken, then set sandbox no
  - Disable debug in production: set debug no
```

---

## Flow Summary

```
Step 1: SCAN
  -> products audit + products stats + products orders
  -> Current settings and zone state
  -> Present store summary

Step 2: FIX DATA (if needed)
  -> Detailed product audit
  -> Fix missing weight/dimensions

Step 3: CONFIGURE BOXES
  -> Analyze catalog size distribution
  -> Test fit with carrier presets and custom sizes
  -> Present and apply recommendations

Step 4: CONFIGURE CARRIER
  -> Origin address (one question)
  -> API credentials (one question)
  -> Services (one question)
  -> Shipping zones

Step 5: VERIFY
  -> Validate settings
  -> Test rates (domestic + international)
  -> Present final results
```

Ask questions ONE AT A TIME. Present clear progress at each step transition. Do not proceed to the next step until the current one is complete.

---

## Error Recovery

- **"Setting is locked by static configuration (wp-config.php)"** -- Site admin has locked critical settings. Update wp-config.php directly.
- **"No rates returned"** -- Check API token, origin address, product weight/dimensions, zone coverage.
- **"No rates at checkout but CLI rates work"** -- Plugin not in the shipping zone matching the customer address. Run `wp <NAMESPACE> zones` to inspect coverage; it prints a ready-to-run fix command only in the no-zone / Rest-of-World case, not when the plugin is simply missing from one specific zone. To add the plugin to a specific zone, use `wp wc shipping_zone_method create --zone_id=<id> --method_id=<NAMESPACE> --user=1`.
- **"Invalid boxes format"** -- Each box requires `boxName`, `type`, `length`, `width`, `height`. `enabled` and `weight` are optional.
- **ProductsCommand not found** -- The `products audit/stats/orders` commands require an up-to-date version of the shipping plugin. Update the plugin first.

---

## Technical Notes

1. **Structured JSON from CLI** -- The `products audit`, `products stats`, and `products orders` commands return structured JSON. All product and order analysis uses these commands. No raw SQL or `wp db query` is needed.
2. **Managed host compatibility** -- Because all data collection uses WP-CLI commands rather than direct database queries, this skill works on managed hosts where `wp db query` is restricted.
3. **Caching** -- ProductsCommand caches results for 1 hour. Product edits invalidate the cache automatically.
4. **HPOS compatibility** -- The `products orders` command uses `wc_get_orders()` internally, which works with both traditional wp_posts storage and custom order tables.
5. **Units** -- The `products audit` and `products stats` output includes `units.weight` and `units.dimension`. Use these for all display and conversion rather than separate `wp option get` calls.
6. **Variable products** -- Audit counts automatically handle parent fallback for variations. When fixing product data, always update both parent AND all variations.
7. **Virtual/downloadable exclusion** -- All ProductsCommand subcommands automatically exclude virtual and downloadable products.
