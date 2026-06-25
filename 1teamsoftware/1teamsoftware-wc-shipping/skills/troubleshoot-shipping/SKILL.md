---
name: troubleshoot-shipping
description: "Guided diagnostic for missing shipping rates at checkout. Use when: (1) user reports 'rates don't appear', 'no shipping methods available', 'empty rates', 'shipping options not showing', 'checkout says no shipping', (2) rates work for some products but not others, (3) rates work in admin but not at checkout, (4) after plugin update rates stopped working, (5) rates show for some destinations but not others, (6) user says 'shipping is broken', 'can't ship products', 'no delivery options'. Works with all carrier plugins (Shippo, EasyPost, FedEx, UPS, ShipEngine, ShipStation, ShipMondo, StallionExpress, Chitchats)."
---

# Troubleshoot Missing Shipping Rates

## Arguments: $ARGUMENTS

Walk through a 5-phase decision tree to diagnose and fix missing rates. If `$ARGUMENTS` contains a namespace, use it. Otherwise discover it automatically.

## Discover the Plugin

```bash
wp plugin list --status=active --format=csv --fields=name,title 2>&1 | grep shipping
```

Verify the plugin is active. Store the namespace for all commands.

---

## Phase 1: HEALTH CHECK

```bash
wp <NAMESPACE> validate --format=json 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'
```

- **ALL PASS** -> Skip to Phase 3 (rate quote test)
- **ANY FAIL** -> Proceed to Phase 2
- **ANY WARN** -> Note warnings, continue to Phase 2 only for FAILs

Present a quick summary of validation results before proceeding.

---

## Phase 2: FIX FAILURES

Address each FAIL from Phase 1, one at a time. Explain, diagnose, fix, verify.

After each fix, re-run `validate` to confirm. Once all FAILs are resolved, proceed to Phase 3.

### 2a. API Credentials FAIL

Check sandbox mode, then the correct token:
```bash
wp <NAMESPACE> settings get sandbox 2>&1
wp <NAMESPACE> settings get testApiToken --raw 2>&1   # if sandbox on
wp <NAMESPACE> settings get liveApiToken --raw 2>&1    # if sandbox off
```

Ask: "Is your API token set? If sandbox mode is on, you need a test token from the carrier's developer portal."

```bash
# Fix
wp <NAMESPACE> settings set testApiToken "<token>"    # sandbox
wp <NAMESPACE> settings set liveApiToken "<token>"    # live
wp <NAMESPACE> settings set sandbox yes               # toggle mode
```

### 2b. Origin Address FAIL

```bash
wp <NAMESPACE> settings get origin 2>&1
```

Ask: "What is your ship-from address? I need street, city, state, ZIP, and country."

```bash
# Fix
wp <NAMESPACE> settings set origin '{"address":"123 Main St","city":"San Francisco","state":"CA","postcode":"94105","country":"US"}'
```

### 2c. Zones FAIL

Without zone membership, the plugin never appears at checkout regardless of configuration.

```bash
wp <NAMESPACE> zones 2>&1
wp wc shipping_zone list --fields=zone_id,zone_name --format=table --user=1 2>&1
```

If not in any zone:
```bash
# 1. Enable shipping zones
wp <NAMESPACE> settings set shippingZones yes

# 2. Add to Rest of the World (zone_id=0 catches all destinations)
wp wc shipping_zone_method create --zone_id=0 --method_id=<NAMESPACE> --user=1

# Or create a new zone first
wp wc shipping_zone create "US Domestic" --user=1
wp wc shipping_zone_method create --zone_id=ZONE_ID --method_id=<NAMESPACE> --user=1

# 3. Verify
wp <NAMESPACE> zones 2>&1
```

### 2d. Services FAIL

```bash
wp <NAMESPACE> settings get services 2>&1
wp <NAMESPACE> services --format=json 2>&1
```

`services` lists each service as `{service_id, name, enabled}` -- use this to see available service IDs and which are enabled. (`features` returns carrier capability flags `{feature, supported}`, not service IDs, so it is not used here.)

If 0 services enabled, ask: "Which shipping services do you need? Services vary by carrier."

```bash
# Fix (example -- adjust service IDs per carrier)
wp <NAMESPACE> settings set services '{"usps_priority":{"enabled":true,"name":"Priority Mail"}}'
```

### 2e. Products FAIL

Products without weight cannot generate rates.

```bash
wp <NAMESPACE> products audit --detailed --format=json 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'
```

Ask the user for correct weight/dimensions for each product missing data.

```bash
# Fix individual product
wp wc product update <id> --weight='0.5' --dimensions='{"length":"10","width":"8","height":"2"}' --user=1
```

### 2f. Cache FAIL

```bash
wp <NAMESPACE> settings get cache 2>&1
wp <NAMESPACE> settings get cacheExpirationInSecs 2>&1
```

```bash
# Flush stale cache
wp cache flush 2>&1

# Or disable cache for testing
wp <NAMESPACE> settings set cache no
```

---

## Phase 3: RATE QUOTE TEST

### Find a product with weight

```bash
wp wc product list --status=publish --fields=id,name,weight --format=json --user=1 2>&1
```

Filter for weight > 0. Pick the first match. If none have weight, return to Phase 2e.

### Test domestic rate

Use the origin address as destination (domestic test). Fallback: `"123 Main St, New York, NY 10005, US"`.

```bash
wp <NAMESPACE> settings get origin 2>&1
wp <NAMESPACE> rates quote --products=<id> --destination="<street>, <city>, <state> <zip>, <country>" --format=json 2>&1
```

- **Rates returned** -> SUCCESS. Present rates. If still failing at checkout, check:
  - Specific product missing data (`products audit --detailed`)
  - Customer address not in a zone (`zones`)
  - Theme/plugin conflict
- **No rates returned** -> Phase 4

---

## Phase 4: DEEP DIAGNOSIS

Validation passes but rate quote returns nothing. Check in order:

### 4.1 Debug Mode

```bash
wp <NAMESPACE> settings get debug 2>&1
# If off:
wp <NAMESPACE> settings set debug yes
```

Re-run rate quote, then check `wp-content/uploads/wc-logs/` for carrier API errors.

### 4.2 Boxes

```bash
wp <NAMESPACE> settings get boxes 2>&1
# If no boxes, list presets:
wp <NAMESPACE> boxes presets --format=json 2>&1
# Apply a box:
wp <NAMESPACE> settings set boxes '[{"enabled":"yes","boxName":"Small Box","type":"parcel","length":"12","width":"10","height":"6"}]'
```

Check whether a product's dimensions fit your boxes. `fit-box` takes box dimensions (`--length/--width/--height`), not a product ID, so look up the product's dimensions and compare them to your configured boxes:
```bash
# Read the product's dimensions
wp wc product list --include=<id> --fields=id,name,length,width,height,weight --format=table 2>&1

# Audit which boxes the catalog fits into (box dims, not product ID)
wp <NAMESPACE> products fit-box --length=12 --width=10 --height=6 --format=json 2>&1
```

If the product fits no box, add a larger box or fix the product's dimensions.

### 4.3 Services (recheck)

```bash
wp <NAMESPACE> settings get services 2>&1
```

Confirm at least one service has `enabled: true`.

### 4.4 Product Data (detailed)

The product needs BOTH weight AND dimensions.

```bash
wp wc product list --include=<id> --fields=id,name,weight,length,width,height --format=json --user=1 2>&1
```

```bash
# Fix missing dimensions
wp wc product update <id> --dimensions='{"length":"10","width":"8","height":"2"}' --user=1
```

### 4.5 Destination Zone Coverage

```bash
wp <NAMESPACE> zones 2>&1
wp wc shipping_zone list --fields=zone_id,zone_name --format=table --user=1 2>&1
# Per zone:
wp wc shipping_zone_method list --zone_id=<zone_id> --fields=instance_id,method_id --format=table --user=1 2>&1
```

The test destination must fall within a zone that has the plugin. If not, add to zone_id=0.

### 4.6 Carrier Match

Carrier-specific box presets (e.g., USPS SmallFlatRateBox) only work with that carrier.

```bash
wp <NAMESPACE> boxes presets --carrier=<name> --format=json 2>&1
wp <NAMESPACE> settings get boxes 2>&1
```

Mismatched carrier + box type causes silent rate failures.

### 4.7 Re-test After Each Fix

```bash
wp <NAMESPACE> rates quote --products=<id> --destination="<street>, <city>, <state> <zip>, <country>" --format=json 2>&1
```

---

## Phase 5: RESOLUTION

### Rates Working

```
TROUBLESHOOTING COMPLETE -- RATES WORKING
------------------------------------------
Root cause: <what was wrong>
Fix applied: <what was changed>

Rate test: Product <name> (ID <id>) -> <destination>
  - Service: $X.XX
  - Service: $Y.YY

Cleanup:
  - wp <NAMESPACE> settings set debug no
  - wp <NAMESPACE> settings set cache yes
  - wp <NAMESPACE> products audit   (fix remaining products)
```

### Rates Still Not Working

```
TROUBLESHOOTING INCOMPLETE
--------------------------
All checks passed but no rates returned.

Next steps:
  1. WooCommerce > Status > Logs -- look for carrier API errors
  2. Verify API token permissions/scopes at carrier dashboard
  3. Test with a different destination address
  4. Disable other plugins temporarily (conflict check)
  5. Confirm carrier account is active (not suspended)
  6. Contact carrier support for API-level errors

Log: wp-content/uploads/wc-logs/<plugin-name>-*.log
```

---

## Quick Reference

| Phase | When | Action |
|-------|------|--------|
| 1 | Always | `validate` -- check all validators |
| 2 | Any FAIL | Fix each failure with guided commands |
| 3 | All pass | Test rate quote with a real product |
| 4 | No rates from Phase 3 | Debug, boxes, services, product data, zones, carrier match |
| 5 | Always | Present findings and action items |

## Technical Notes

- All `wp wc` commands require `--user=1` (or a valid admin user ID).
- Filter JSON output client-side when selecting products or parsing results.
- `<NAMESPACE>` works across all 9 carrier plugins. Discover via `wp plugin list`.
- `rates quote` only requires ZIP/postcode + country in `--destination`; street, city, and state are optional (some carriers return more accurate rates with a full address). Format: `"Street, City, State ZIP, Country"`.
