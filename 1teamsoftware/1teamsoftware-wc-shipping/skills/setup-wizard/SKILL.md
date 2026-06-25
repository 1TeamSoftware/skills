---
name: setup-wizard
description: "Complete shipping plugin setup wizard that orchestrates product audit, box selection, carrier configuration, and verification. Use when: (1) user wants to configure shipping from scratch, (2) setting up a new WooCommerce store for shipping, (3) user says 'configure my shipping', 'set up shipping', 'help me with shipping', (4) initial plugin setup. Works with all carrier plugins (Shippo, EasyPost, FedEx, UPS, ShipEngine, ShipStation, ShipMondo, StallionExpress, Chitchats)."
---

# Shipping Setup Wizard

## Arguments: $ARGUMENTS

This is the orchestrator skill. It chains together product audit, box selection, carrier configuration, and verification into a complete setup flow. Detailed instructions live in the individual skills -- this skill defines the flow and transitions.

## Discover the Plugin

```bash
wp plugin list --status=active --format=csv --fields=name,title 2>&1 | grep shipping
```

Store the namespace. If no shipping plugin is active, ask the user which one to activate.

---

## Phase 1: SCAN

Gather the full picture before asking any questions.

```bash
# Product audit (counts, completeness, missing data)
wp <NAMESPACE> products audit --format=json 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'

# Product stats (size distribution, top products by volume)
wp <NAMESPACE> products stats --format=json 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'

# Order analysis (item counts, destinations, multi-item patterns)
wp <NAMESPACE> products orders --format=json 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'

# Current plugin state
wp <NAMESPACE> settings list 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'
wp <NAMESPACE> validate 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'
wp <NAMESPACE> zones 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'
```

Present a summary:
```
STORE SCAN
----------
Products: X physical, Y with complete data (Z%)
Orders: N total
Current config: API [set/missing], Origin [set/missing], Boxes [N/none], Services [N/none]
Zones: Plugin in N zones / not in any zone
```

---

## Phase 2: FIX PRODUCT DATA

If the scan shows products with missing weight or dimensions:

"Incomplete products: N missing weight, M missing dimensions. Products without data cannot get accurate rates."

Use the `audit-products` skill approach:
1. Run `wp <NAMESPACE> products audit --detailed --format=json` for product lists
2. Research specs, present findings, apply user-approved fixes
3. Ask: "Should I fix the missing product data first, or skip and configure shipping with what we have?"

Products without weight/dimensions will not get accurate rates. Recommend fixing before proceeding.

---

## Phase 3: CONFIGURE BOXES

Analyze the catalog and recommend boxes.

Use the `select-boxes` skill approach:
1. `wp <NAMESPACE> products stats --format=json` -- size distribution
2. `wp <NAMESPACE> products orders --format=json` -- multi-item patterns (if orders exist)
3. `wp <NAMESPACE> boxes presets --format=json` -- available carrier boxes
4. Test fit: `wp <NAMESPACE> products fit-box --length=L --width=W --height=H --format=json`
5. Present recommendations with coverage analysis
6. Apply approved boxes: `wp <NAMESPACE> settings set boxes '[...]'`

Ask the user to approve before applying.

---

## Phase 4: CONFIGURE CARRIER

Ask the user for required information ONE QUESTION AT A TIME:

1. **Origin address**: "Where do you ship from? I need street, city, state, ZIP, and country."
   - If already set: "Your origin is currently: X. Is this correct?"

2. **API credentials**: "What is your API key? You can get one from [carrier's developer portal]."
   - If already set: "API token is configured. Should I test it?"

3. **Services**: After confirming the API works, list available service IDs and ask which to enable.
   - Discover service IDs: `wp <NAMESPACE> services --format=json` (returns a list of `{service_id, name, enabled}` records; read `service_id` from each; do NOT use `features`, which only reports capability flags)
   - Confirm connectivity with a live quote (there is no `api_connected` status field): `wp <NAMESPACE> rates quote --products=<id> --destination="<origin address>"`

Use the `configure-shipping` skill approach:
- Set origin: `wp <NAMESPACE> settings set origin '{...}'`
- Set API token: `wp <NAMESPACE> settings set testApiToken "<token>"`
- Set services: `wp <NAMESPACE> settings set services '{...}'`
- Enable shipping zones: `wp <NAMESPACE> settings set shippingZones yes`
- Add to zones: `wp wc shipping_zone_method create --zone_id=ZONE_ID --method_id=<NAMESPACE> --user=1`

---

## Phase 5: VERIFY

Run the full verification using the `verify-shipping` skill approach:

```bash
# Validate all settings
wp <NAMESPACE> validate --format=json 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'

# Check status
wp <NAMESPACE> status --format=json 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'

# Test domestic rate
wp <NAMESPACE> rates quote --products=<id> --destination="<origin address>" --format=json 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'

# Check zone coverage
wp <NAMESPACE> zones 2>&1 | grep -vE 'Deprecated|null as|Undefined|^$|textdomain'
```

`validate` returns a list of `{validator, status, message}` records, `status` returns a list of `{field, value}` records (read a value by matching `field`), `zones` returns zone records with a `plugin_active` flag, and `rates quote` returns `{service, cost, days}` records.

Present final results:
```
SETUP COMPLETE
--------------
API: Connected (sandbox/test mode)   # "Connected" = rate test below returned rates; status has no api_connected field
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
Phase 1: SCAN
  -> products audit, stats, orders, current settings
  -> Present store summary

Phase 2: FIX DATA (if needed)
  -> audit-products approach
  -> Fix missing weight/dimensions

Phase 3: CONFIGURE BOXES
  -> select-boxes approach
  -> Analyze catalog, recommend boxes, apply

Phase 4: CONFIGURE CARRIER
  -> configure-shipping approach
  -> Ask origin, API key, services one at a time
  -> Apply settings

Phase 5: VERIFY
  -> verify-shipping approach
  -> Validate, test rates, check zones
  -> Present results
```

Ask questions ONE AT A TIME. Present clear progress at each phase transition. Do not proceed to the next phase until the current one is complete.
