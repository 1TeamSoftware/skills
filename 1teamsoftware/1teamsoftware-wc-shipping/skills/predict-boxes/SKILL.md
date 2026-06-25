---
name: predict-boxes
description: "Predict optimal box configuration by analyzing product dimensions, size clusters, and order patterns. Use when: (1) setting up boxes for a new store, (2) product catalog has changed significantly, (3) reviewing box coverage gaps, (4) planning multi-carrier box strategy. Works with all carrier plugins (Shippo, EasyPost, FedEx, UPS, ShipEngine, ShipStation, ShipMondo, StallionExpress, Chitchats)."
---

# Predict Box Configuration

## Arguments: $ARGUMENTS

Analyze product catalog dimensions, size distribution, and order patterns to predict and recommend the optimal set of shipping boxes. If the user provides a carrier name (e.g., "USPS"), include carrier-specific box options for that carrier.

## Discover the Plugin

```bash
wp plugin list --status=active --format=csv --fields=name,title 2>&1 | grep shipping
```

Store the namespace for all subsequent `<NAMESPACE>` references.

---

## Pre-Flight Checks

```bash
wp <NAMESPACE> products stats --format=json
```

This single command confirms:
- The CLI is available and functional
- Products exist (`summary.total_physical > 0`)
- Store units (`units.weight`, `units.dimension`) for all subsequent analysis

If `summary.total_physical` is 0: "No published products found. Add products with weight and dimensions first."

If `summary.with_complete_data` is 0: "No products have complete weight and dimensions. Run the audit-products skill first."

---

## Phase 1: PRODUCT ANALYSIS

```bash
wp <NAMESPACE> products stats --format=json
```

Returns structured JSON with:
- `units` -- weight and dimension units
- `summary` -- total_physical, with_complete_data, weight range, dimension range
- `size_distribution` -- array of {category, threshold, count, pct} for tiny/small/medium/large/oversized
- `top_products_by_volume` -- top 20 products sorted by volume descending

### Present the catalog analysis

```
PRODUCT CATALOG ANALYSIS
------------------------
Total physical products: X
With complete data: Y (Z%)
Dimension range: A x B x C to D x E x F <unit>
Weight range: G to H <unit> (avg: I <unit>)

SIZE DISTRIBUTION:
  Tiny (<100 cu in):      N (XX%) -- phones, mice, small accessories
  Small (100-500 cu in):  N (XX%) -- headphones, tablets, keyboards
  Medium (500-2000):      N (XX%) -- laptops, shoe boxes, small appliances
  Large (2000-8000):      N (XX%) -- monitors, printers
  Oversized (>8000):      N (XX%) -- furniture, large equipment

LARGEST PRODUCTS (by volume):
  1. Product Name -- LxWxH <unit>, W <unit>, Vol cu <unit>
  2. Product Name -- LxWxH <unit>, W <unit>, Vol cu <unit>
  ...
```

### Size cluster insight

Identify the dominant cluster(s). For example:
- If 70%+ are tiny/small: focus on small flat-rate or custom parcel boxes
- If medium is dominant: standard medium boxes cover most products
- If large/oversized is significant: ensure large box coverage or note dimensional weight impact

---

## Phase 2: ORDER ANALYSIS

```bash
wp <NAMESPACE> products orders --format=json
```

Returns structured JSON with:
- `order_count` -- total completed/processing orders
- `date_range` -- from/to dates
- `item_count_distribution` -- array of {items, count, pct}
- `top_destinations` -- array of {state, count, pct}
- `domestic_vs_international` -- {domestic, international}
- `largest_multi_item_orders` -- array of {order_id, items, total_volume, total_weight}

If `order_count` is 0: Skip and note "No order history -- basing recommendations on product catalog only. Re-run after orders accumulate."

### Present the order analysis

```
ORDER PATTERN ANALYSIS
----------------------
Total orders: X (from DATE to DATE)

ITEM COUNT DISTRIBUTION:
  1 item:  N (XX%) -- single product per shipment
  2 items: N (XX%) -- typical multi-item
  3 items: N (XX%)
  4+ items: N (XX%) -- need largest box or multiple boxes

TOP DESTINATIONS: <state list with percentages>
DOMESTIC vs INTERNATIONAL: D domestic, I international

LARGEST MULTI-ITEM ORDERS:
  Order #ID: X items, total volume Y cu <unit>, total weight Z <unit>
```

### Multi-item box sizing insight

The `largest_multi_item_orders` with `total_volume` reveals how big boxes need to be for real orders. A box that fits the largest single product may not cover multi-item orders. Use `total_volume` to estimate minimum box volume for the multi-item case.

---

## Phase 3: BOX MATCHING

### Get carrier box presets

```bash
wp <NAMESPACE> boxes presets --format=json 2>/dev/null
```

Returns `dimension_unit`, `weight_unit`, `carriers`, and `presets` nested by carrier. Each preset has: `type`, `name`, `carrier`, `length`, `width`, `height`, `weight`, `maxweight`.

### Test candidate boxes with fit-box

For each candidate box (carrier preset or custom size), test product coverage:

```bash
wp <NAMESPACE> products fit-box --length=L --width=W --height=H --format=json
```

Returns: `products_fit`, `coverage_pct`, `unfit_products_sample` (top 5 by volume that do not fit).

**Dimension rotation**: The `fit-box` command handles this automatically -- it sorts both box and product dimensions ascending, then checks each axis. A product 3x8x5 fits in a box 6x6x6 because sorted product [3,5,8] fits sorted box [6,6,6].

### Box type strategy: carrier box vs parcel

- `type: "parcel"` -- ALL carriers quote on this box. Standard dimensional weight pricing.
- `type: "<carrier-specific ID>"` -- ONLY that carrier quotes. Unlocks special rates (flat rate, packaging pricing).
- **Carrier box advantage**: Flat-rate boxes charge fixed price regardless of weight (up to max). Heavy items in flat-rate boxes can save 50%+ vs parcel rates.
- **Parcel advantage**: Works with every carrier. Better for lightweight items where dimensional weight is favorable. Enables rate shopping across carriers.
- **Recommended hybrid**: Carrier-specific boxes for flat-rate savings on heavy items + custom parcels for full multi-carrier coverage.

### Multi-carrier strategy

When multiple carriers are active:
1. Start with custom `parcel` boxes that cover all size clusters -- these get rates from every carrier
2. Add carrier-specific boxes ONLY where they provide pricing advantage (e.g., USPS flat rate for heavy items)
3. Avoid redundant boxes -- if a parcel box and a carrier box cover the same size range, keep the one with better rates
4. Each carrier's rates are independent -- the plugin picks the cheapest qualified rate per carrier

### Present coverage analysis

```
BOX COVERAGE ANALYSIS
------------------------------------------------------------
Box                    | Type ID              | Fits N/Y (Z%) | Recommendation
------------------------------------------------------------
USPS Small Flat Rate   | USPS_SmallFlatRateBox| 520/1735 (30%)| Keep (flat rate)
USPS Medium Flat Rate  | USPS_MediumFlatRateBox1|1420/1735(82%)| Keep (covers most)
Custom 10x8x6 parcel   | parcel               | 1350/1735(78%)| Keep (multi-carrier)
Custom 24x18x12 parcel | parcel               | 1710/1735(99%)| Keep (catches large)
------------------------------------------------------------

COVERAGE GAPS:
  25 products (1.4%) don't fit ANY box:
    - Largest: Product Name (39x10.6x6 <unit>, 14.9 <weight_unit>)
    - Needs custom: 40x12x7 parcel
```

Use actual preset names and type IDs from `boxes presets` output. Do NOT hardcode carrier names or type IDs.

---

## Phase 4: RECOMMENDATIONS

### Recommendation rules

1. **Start with custom parcel boxes** (`type: "parcel"`) -- work with ALL carriers
   - Size to cover each size cluster (tiny, small, medium, large)
   - Add 1-2 <unit> padding to each dimension for packing material
2. **Add carrier-specific boxes** ONLY when they provide pricing advantage (flat rate for heavy items)
3. **Avoid redundant boxes** -- if a custom parcel covers the same range as a carrier box, pick one
4. **Ensure 100% product coverage** -- every product must fit at least one box
5. **Consider multi-item orders** -- the largest typical multi-item order volume (from Phase 2) should fit in your largest box

### Present recommendation

```
RECOMMENDED BOX CONFIGURATION
------------------------------------------------------------
CARRIER-SPECIFIC BOXES (special rates from this carrier only):
1. <name> | <type> | <dims> | Covers XX% | <reason>

CUSTOM PARCEL BOXES (rates from ALL carriers):
2. Custom Small | parcel | <dims> | Covers XX% | <product types>
3. Custom Large | parcel | <dims> | Covers XX% | <product types>

TOTAL COVERAGE: XX% of products fit at least one box
```

### Sandbox rate limitation

Carrier sandbox/test mode does NOT show flat-rate pricing differences. Rate comparisons in sandbox are unreliable for evaluating flat-rate vs standard pricing. Full pricing differentiation only appears in production/live mode.

---

## Phase 5: APPLY

After user approval:

```bash
wp <NAMESPACE> settings set boxes '[... approved box JSON ...]'
```

### Box JSON format

Each box object requires: `enabled` ("yes"), `boxName`, `type`, `length`, `width`, `height`, `weight`. Optional: `maxweight`.

When using presets from `boxes presets`, map `name` -> `boxName` and add `enabled: "yes"`.

### Verify

```bash
wp <NAMESPACE> settings get boxes
```

Test rates with different product sizes:
```bash
wp <NAMESPACE> rates quote --products=<small_id> --destination="<origin address>"
wp <NAMESPACE> rates quote --products=<large_id> --destination="<origin address>"
```

---

## Technical Notes

1. **Structured CLI output** -- All data comes from `ProductsCommand` subcommands (`stats`, `orders`, `fit-box`) which return structured JSON. No raw SQL or `wp db query` is used.
2. **Dimension rotation** -- The `fit-box` command handles dimension rotation automatically. Products are tested in all orientations against the box.
3. **Carrier box exclusivity** -- Carrier-specific type IDs (e.g., `USPS_SmallFlatRateBox`) only get rates from that carrier.
4. **Parcel type** -- `type: "parcel"` gets rates from ALL carriers using dimensional weight.
5. **Padding** -- Add 1-2 <unit> to each product dimension when calculating minimum box size for packing material.
6. **Multi-item orders** -- Phase 2 `largest_multi_item_orders` with `total_volume` helps size boxes for real multi-item shipments.
7. **No orders** -- If no completed orders, skip Phase 2. Re-run after orders accumulate.
8. **Caching** -- `ProductsCommand` caches results for 1 hour. Product edits invalidate the cache automatically.

For carrier-specific box dimensions and type IDs, see [references/carrier-boxes.md](../select-boxes/references/carrier-boxes.md).
