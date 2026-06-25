---
name: optimize-rates
description: "Optimize shipping rates with markup/markdown, rate floors/ceilings, display limits, and free shipping thresholds. Use when: (1) user wants to add markup or markdown to shipping rates, (2) user wants to set minimum or maximum rate costs, (3) user wants to limit the number of rates shown at checkout, (4) user wants to set a free shipping threshold, (5) user wants to compare carrier pricing across products, (6) user says 'rates are too cheap', 'rates are too expensive', 'too many shipping options', 'want to offer free shipping'. Works with all carrier plugins (Shippo, EasyPost, FedEx, UPS, ShipEngine, ShipStation, ShipMondo, StallionExpress, Chitchats)."
---

# Shipping Rate Optimization

## Arguments: $ARGUMENTS

Guide the user through adjusting shipping rates: markup/markdown, rate floors/ceilings, display limits, and free shipping thresholds. If `$ARGUMENTS` contains a namespace, use it. Otherwise discover it automatically.

## Discover the Plugin

```bash
wp plugin list --status=active --format=csv --fields=name,title 2>&1 | grep shipping
```

Store the namespace for all subsequent commands.

---

## Phase 1: BASELINE -- Current Rate Configuration

Read all rate-related settings:

```bash
wp <NAMESPACE> settings get priceAdjustment --raw
wp <NAMESPACE> settings get priceAdjustmentPercent --raw
wp <NAMESPACE> settings get minRateCost --raw
wp <NAMESPACE> settings get maxRateCost --raw
wp <NAMESPACE> settings get maxShippingRates --raw
```

Also check the plugin status for context:

```bash
wp <NAMESPACE> status
```

### Present the current config

```
CURRENT RATE CONFIGURATION
--------------------------
Fixed adjustment:   $X.XX (or "none")
Percent multiplier: X.XX (or "none" -- 1.00 means no change)
Rate floor:         $X.XX (or "none")
Rate ceiling:       $X.XX (or "none")
Max rates shown:    N (or "all")
```

If all values are default (no adjustments), note that rates are currently passed through as-is from the carrier.

---

## Phase 2: RATE SURVEY -- Compare Current Rates

### Find representative products

```bash
wp wc product list --status=publish --fields=id,name,weight --format=json --user=1
```

Pick 3 products spanning different sizes:
- **Small** -- lightest product (under 1 lb / 0.5 kg)
- **Medium** -- mid-weight product
- **Large** -- heaviest product

If the store has fewer than 3 products, use whatever is available.

### Quote rates for each product

Use the origin address as the domestic destination:

```bash
wp <NAMESPACE> settings get origin
```

Then quote each product:

```bash
wp <NAMESPACE> rates quote --products=<small_id> --destination="<street>, <city>, <state> <zip>, <country>" --format=json
wp <NAMESPACE> rates quote --products=<medium_id> --destination="<street>, <city>, <state> <zip>, <country>" --format=json
wp <NAMESPACE> rates quote --products=<large_id> --destination="<street>, <city>, <state> <zip>, <country>" --format=json
```

If origin is not set, use: `"123 Main St, New York, NY 10005, US"`

### Present the rate comparison table

```
CARRIER RATE COMPARISON (domestic, before adjustments)
-------------------------------------------------------
Service                  | Small (<name>) | Medium (<name>) | Large (<name>)
-------------------------|-----------------|------------------|----------------
USPS Priority Mail       | $7.25          | $9.80            | $15.40
USPS Priority Express    | $22.10         | $28.50           | $42.00
UPS Ground               | $8.50          | $11.20           | $18.60
UPS 2nd Day Air          | $18.90         | $24.30           | $38.10
```

This gives the user a clear picture of what customers see before any optimization.

---

## Phase 3: OPTIMIZATION OPTIONS

Present these options and ask which to apply:

### A. Fixed markup/markdown (`priceAdjustment`)

Add or subtract a fixed dollar amount from every rate.

```bash
# Add $2 to every rate
wp <NAMESPACE> settings set priceAdjustment "+2.00"

# Subtract $1 from every rate
wp <NAMESPACE> settings set priceAdjustment "-1.00"

# Remove fixed adjustment
wp <NAMESPACE> settings set priceAdjustment "+0.00"
```

Use when: you want a consistent profit margin per order regardless of carrier or service.

### B. Percentage multiplier (`priceAdjustmentPercent`)

**IMPORTANT: This is a MULTIPLIER, not a percentage.**

- `1.10` = add 10% to rates
- `1.15` = add 15% to rates
- `0.90` = subtract 10% from rates
- `0.85` = subtract 15% from rates
- `1.00` = no change

**WARNING**: Values like `"10"` would multiply rates by 10x. Values like `"0.10"` would cut rates to 10% (a 90% discount). Always use the decimal multiplier format.

```bash
# Add 15% markup
wp <NAMESPACE> settings set priceAdjustmentPercent "1.15"

# Subtract 10% markdown
wp <NAMESPACE> settings set priceAdjustmentPercent "0.90"

# Remove percentage adjustment
wp <NAMESPACE> settings set priceAdjustmentPercent "1.00"
```

Use when: you want markup proportional to the carrier cost (e.g., higher-cost services get a bigger margin).

### C. Rate floor/ceiling (`minRateCost`, `maxRateCost`)

Set minimum and maximum rate costs shown at checkout.

```bash
# Set minimum rate to $5 (hide anything cheaper)
wp <NAMESPACE> settings set minRateCost "5.00"

# Set maximum rate to $50 (cap expensive services)
wp <NAMESPACE> settings set maxRateCost "50.00"

# Remove floor
wp <NAMESPACE> settings set minRateCost ""

# Remove ceiling
wp <NAMESPACE> settings set maxRateCost ""
```

Use when: you want to avoid showing very cheap rates (e.g., $1.50 Media Mail) or very expensive ones (e.g., $120 overnight).

### D. Limit displayed rates (`maxShippingRates`)

Control how many rate options the customer sees at checkout.

```bash
# Show only the 3 cheapest rates
wp <NAMESPACE> settings set maxShippingRates "3"

# Show only the cheapest rate
wp <NAMESPACE> settings set maxShippingRates "1"

# Show all rates (no limit)
wp <NAMESPACE> settings set maxShippingRates ""
```

Use when: too many options overwhelm customers and reduce conversion.

### E. Free shipping threshold (WooCommerce native)

Free shipping is a separate WooCommerce `free_shipping` method, NOT a setting on the carrier rate-method instance. The `requires`/`min_amount` options belong to the core `free_shipping` method. Adding them to the carrier instance does NOT create "free shipping over $75". Instead, add a dedicated `free_shipping` method to the zone.

Find the shipping zone first:

```bash
wp wc shipping_zone list --fields=zone_id,zone_name --format=table --user=1
```

Create a `free_shipping` method on the chosen zone:

```bash
wp wc shipping_zone_method create --zone_id=<zone_id> --method_id=free_shipping --user=1
```

Note the returned `instance_id`, then configure its threshold (requires "a minimum order amount" and the amount):

```bash
wp wc shipping_zone_method update <free_shipping_instance_id> --user=1 --settings='{"requires":"min_amount","min_amount":"75"}'
```

To disable the free shipping offer, delete the method instance:

```bash
wp wc shipping_zone_method delete <free_shipping_instance_id> --zone_id=<zone_id> --user=1
```

Use when: you want "Free shipping on orders over $75" as a marketing incentive.

---

Ask the user: "Which optimizations would you like to apply? Choose any combination of A through E, or describe what you want to achieve and I will recommend settings."

Wait for user input before proceeding.

---

## Phase 4: APPLY & VERIFY

### Apply the chosen adjustments

Execute the settings commands the user selected. Apply one at a time and confirm each succeeds.

### Re-quote the same products

Using the same 3 products and destination from Phase 2:

```bash
wp <NAMESPACE> rates quote --products=<small_id> --destination="<address>" --format=json
wp <NAMESPACE> rates quote --products=<medium_id> --destination="<address>" --format=json
wp <NAMESPACE> rates quote --products=<large_id> --destination="<address>" --format=json
```

### Present before/after comparison

```
RATE OPTIMIZATION RESULTS
-------------------------
Settings applied:
  priceAdjustment: "+2.00"
  priceAdjustmentPercent: "1.15"
  minRateCost: "5.00"
  maxShippingRates: "3"

BEFORE vs AFTER (domestic rates)
---------------------------------
Service                  | Small Before | Small After | Medium Before | Medium After | Large Before | Large After
-------------------------|-------------|-------------|----------------|--------------|--------------|------------
USPS Priority Mail       | $7.25       | $10.34      | $9.80          | $13.27       | $15.40       | $19.81
UPS Ground               | $8.50       | $11.78      | $11.20         | $14.88       | $18.60       | $23.39

Change calculation: (carrier_rate * multiplier) + fixed_adjustment, floored at $5.00
```

If a rate hits the floor or ceiling, note it: `$5.00 (floor applied)`

---

## Technical Notes

1. **Adjustment order** -- The plugin applies adjustments in this order: carrier rate -> `priceAdjustmentPercent` (multiply) -> `priceAdjustment` (add/subtract) -> `minRateCost`/`maxRateCost` (clamp) -> `maxShippingRates` (limit count).
2. **Multiplier, not percentage** -- `priceAdjustmentPercent` is always a multiplier. `1.10` = +10%, `0.90` = -10%. Never use raw percentage values like `"10"` or `"0.10"` without understanding the effect.
3. **Settings are global** -- All rate adjustments apply to every rate the plugin returns, across all zones and services.
4. **Free shipping is a separate WooCommerce method** -- The free shipping threshold lives on a dedicated `free_shipping` method (`requires`/`min_amount` belong to it), not on the carrier rate-method instance and not on a plugin setting. Add a `free_shipping` method to the zone via `shipping_zone_method create --method_id=free_shipping`, then configure its `requires`/`min_amount`.
5. **Empty string removes limits** -- Setting `minRateCost`, `maxRateCost`, or `maxShippingRates` to `""` removes that constraint.
6. **Quote before committing** -- Always use `rates quote` to preview the effect of changes. The `--format=json` flag returns structured data for parsing.
7. **`<NAMESPACE>` is universal** -- The same commands work across all 9 carrier plugins. Discover the namespace via `wp plugin list`.
8. **`wp wc` commands require `--user=1`** -- All WooCommerce REST API commands need a valid admin user ID.
