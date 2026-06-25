---
name: configure-shipping
description: "Configure WooCommerce shipping plugin settings including origin address, carrier services, shipping zones, and carrier-specific options. Use when: (1) setting up a new shipping plugin, (2) configuring origin address, (3) enabling carrier services, (4) setting up shipping zones, (5) changing shipping settings. Works with all carrier plugins (Shippo, EasyPost, FedEx, UPS, ShipEngine, ShipStation, ShipMondo, StallionExpress, Chitchats)."
---

# Shipping Plugin Configuration

## Arguments: $ARGUMENTS

Configure a WooCommerce shipping plugin: origin address, API credentials, boxes, services, and shipping zones. If `$ARGUMENTS` contains a namespace, use it.

## Discover the Plugin

```bash
wp plugin list --status=active --format=csv --fields=name,title 2>&1 | grep shipping
```

The CLI namespace matches the plugin slug. Store it for all subsequent commands.

## Check Current State

```bash
wp <NAMESPACE> settings list 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'
wp <NAMESPACE> validate 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'
```

Review what's already configured and what needs attention.

---

## Step 1: ORIGIN ADDRESS

Set the ship-from address:

```bash
wp <NAMESPACE> settings set origin '{"name":"Company Name","address":"123 Main St","city":"San Francisco","state":"CA","postcode":"94105","country":"US","phone":"+1 555 123 4567","email":"ship@example.com"}'
```

Required fields: `address`, `city`, `country`, `postcode`. Optional: `state`, `name`, `phone`, `email`. (`state` is recommended for US/CA destinations but is not enforced by validation.)

Verify:
```bash
wp <NAMESPACE> settings get origin 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'
```

---

## Step 2: API CREDENTIALS

Set the appropriate API token:

```bash
# For sandbox/test mode
wp <NAMESPACE> settings set testApiToken "<your_test_token>"

# For production/live mode
wp <NAMESPACE> settings set liveApiToken "<your_live_token>"
```

Control which token is active:
```bash
wp <NAMESPACE> settings set sandbox yes   # Uses testApiToken
wp <NAMESPACE> settings set sandbox no    # Uses liveApiToken
```

**Always set liveApiToken BEFORE switching sandbox=no.** Switching without a live key means no API token is active and rates will fail.

Verify API connectivity. There is NO dedicated API-connectivity field in `status` — confirm reachability by running an actual API call and treating success as "connected":
```bash
# A successful rate quote proves the API token works.
wp <NAMESPACE> rates quote --products=<id> --destination="123 Main St, New York, NY 10005, US" --format=json 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'
```

If rates come back, the API is connected. `wp <NAMESPACE> status` shows version, carrier, sandbox/debug, origin, and instance count — but not connectivity.

---

## Step 3: BOXES

Configure box sizes for rate calculation.

### Quick setup with custom parcels

```bash
wp <NAMESPACE> settings set boxes '[
  {"enabled":"yes","boxName":"Small Box","type":"parcel","length":"8","width":"6","height":"4","weight":"0.5","maxweight":"20"},
  {"enabled":"yes","boxName":"Medium Box","type":"parcel","length":"14","width":"10","height":"8","weight":"1","maxweight":"40"},
  {"enabled":"yes","boxName":"Large Box","type":"parcel","length":"24","width":"18","height":"12","weight":"2","maxweight":"70"}
]'
```

### Using carrier-standard boxes

Query available presets first:
```bash
wp <NAMESPACE> boxes presets --format=json 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'
```

Then use preset data. Map `name` -> `boxName`, add `enabled: "yes"`:
```bash
wp <NAMESPACE> settings set boxes '[
  {"enabled":"yes","boxName":"USPS Small Flat Rate Box","type":"USPS_SmallFlatRateBox","length":"8.69","width":"5.44","height":"1.75","weight":"0.2","maxweight":"70"},
  {"enabled":"yes","boxName":"Custom Medium","type":"parcel","length":"14","width":"10","height":"8","weight":"1","maxweight":"40"}
]'
```

**Box type strategy:**
- `type: "parcel"` -- ALL carriers quote. Standard dimensional weight pricing.
- `type: "<carrier-specific ID>"` -- Only that carrier quotes. Unlocks special rates.

For detailed box selection, use the `select-boxes` skill.

---

## Step 4: SERVICES

Enable carrier services for rate calculation.

### Discover available services

Use the `services` command — it returns the carrier's service IDs with their enabled status. (`features` returns capability flags, NOT service IDs.)

```bash
wp <NAMESPACE> services --format=json 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'
```

Output is a list of `{service_id, name, enabled}` records (`enabled` is the string `"yes"`/`"no"`), e.g. `[{"service_id": "usps_ground_advantage", "name": "USPS Ground Advantage", "enabled": "no"}]`. Iterate the records and read `service_id` to get the valid IDs (e.g. `jq -r '.[].service_id'`).

### Set services

Services use a keyed JSON object (NOT an array):

```bash
wp <NAMESPACE> settings set services '{
  "usps_ground_advantage": {"enabled": true, "name": "USPS Ground Advantage"},
  "usps_priority": {"enabled": true, "name": "USPS Priority"},
  "usps_priority_express": {"enabled": true, "name": "USPS Priority Express"}
}'
```

**Important:** Service IDs are carrier-specific. Use `wp <NAMESPACE> services` to discover valid IDs (not `features`, which only reports capability booleans).

**International services** have different IDs from domestic (e.g., `usps_priority_international` vs `usps_priority`). Enable both if shipping internationally.

---

## Step 5: SHIPPING ZONES

### Enable per-zone configuration

```bash
wp <NAMESPACE> settings set shippingZones yes
```

### List existing zones

```bash
wp wc shipping_zone list --fields=id,name --format=table --user=1
```

### Add plugin to a zone

```bash
wp wc shipping_zone_method create --zone_id=ZONE_ID --method_id=<NAMESPACE> --user=1
```

### Verify zone coverage

```bash
wp <NAMESPACE> zones 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'
```

If the plugin is NOT in any zone, no rates will appear at checkout. The `zones` command output reliably shows `plugin_active`, `instance_id`, and `method_id` for each zone so you can see where the method is (or isn't) installed; it may also surface a warning, but do not rely on it printing an exact fix command.

### Per-zone instance configuration

Each zone method instance can have different boxes and services:

```bash
# Global (fallback for instances without overrides)
wp <NAMESPACE> settings set boxes '[...]'

# Per-instance
wp <NAMESPACE> settings set boxes '[...]' --instance=3
wp <NAMESPACE> settings set services '{...}' --instance=4
```

### Common zone configurations

- **Single zone**: One method in Zone 0 (Rest of World) -> all destinations same rates
- **Domestic + International**: Method in Zone 1 (US) + Zone 0 (Rest of World)
- **Regional**: Multiple zones for optimized per-region pricing

---

## Step 6: VERIFY

Run all checks after configuration:

```bash
# Validate all settings
wp <NAMESPACE> validate 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'

# Check status
wp <NAMESPACE> status 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'

# Test rates with a real product
wp <NAMESPACE> rates quote --products=<id> --destination="<origin address>" 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'
```

All validators should show PASS. If not, address each FAIL/WARN item.

---

## Common Settings Reference

| Key | Values | Description |
|---|---|---|
| `enableLiveShippingRates` | `yes`\|`no` | Enable live rate calculation |
| `sandbox` | `yes`\|`no` | Test mode (testApiToken) vs live mode (liveApiToken) |
| `debug` | `yes`\|`no` | Log rate requests/responses. Disable in production. |
| `priceAdjustment` | number | Fixed amount added to every quoted rate (negative to discount) |
| `priceAdjustmentPercent` | number | Multiplier applied to every quoted rate (e.g., `1.10` = +10%) |
| `shippingZones` | `yes`\|`no` | Enable per-zone configuration |

## Sandbox to Live Transition Checklist

1. Verify everything works in sandbox (rates, boxes, services)
2. Set the live API key: `settings set liveApiToken "key"`
3. Verify the live key: `settings get liveApiToken --raw`
4. Switch to live: `settings set sandbox no`
5. Test rates immediately: `rates quote --products=<id> --destination="..."`
6. Disable debug: `settings set debug no`

## Error Recovery

- **"Setting is locked by static configuration (wp-config.php)"** -- Site admin has locked critical settings. Update wp-config.php directly.
- **"No rates returned"** -- Check API token, origin address, product weight/dimensions, zone coverage.
- **"No rates at checkout but CLI rates work"** -- Plugin not in the shipping zone matching the customer's address. Run `wp <NAMESPACE> zones` for the fix command.
- **"Invalid boxes format"** -- Each box needs `boxName`, `type`, `length`, `width`, `height` fields (`enabled` and `weight` are optional).
