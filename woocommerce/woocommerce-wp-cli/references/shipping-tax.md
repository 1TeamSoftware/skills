# WooCommerce WP-CLI: Shipping & Tax Reference

## Shipping Zones — `wp wc shipping_zone`

### List Zones

```bash
wp wc shipping_zone list --user=1
wp wc shipping_zone list --user=1 --format=json
wp wc shipping_zone list --user=1 --fields=id,name,order
```

### Get Zone

```bash
wp wc shipping_zone get 1 --user=1
wp wc shipping_zone get 1 --user=1 --format=json
```

### Create Zone

```bash
# Basic zone
wp wc shipping_zone create --name="US Domestic" --order=1 --user=1

# Get zone ID for scripting
ZONE_ID=$(wp wc shipping_zone create --name="Canada" --order=2 --user=1 --porcelain)

# Multiple zones
wp wc shipping_zone create --name="US Domestic" --order=1 --user=1
wp wc shipping_zone create --name="Canada" --order=2 --user=1
wp wc shipping_zone create --name="Europe" --order=3 --user=1
wp wc shipping_zone create --name="Rest of World" --order=4 --user=1
```

**Zone Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--name` | string | Zone name (required) |
| `--order` | integer | Sort order (0 = first) |

### Update Zone

```bash
wp wc shipping_zone update 1 --name="United States" --user=1
wp wc shipping_zone update 1 --order=0 --user=1
```

### Delete Zone

```bash
wp wc shipping_zone delete 1 --force=true --user=1
```

**Note:** Zone 0 is "Locations not covered by other zones" — it cannot be created, updated, or deleted. Only methods can be added to Zone 0. It acts as the catch-all for any locations not matched by other zones.

---

## Shipping Zone Locations — `wp wc shipping_zone_location`

> **Important:** The `wp wc shipping_zone_location` CLI only supports the `list` subcommand. There is **no** `update` subcommand. To update (replace) locations for a zone, you must use `wp eval` to call the WooCommerce REST API internally. See examples below.

### List Locations

```bash
wp wc shipping_zone_location list 1 --user=1
wp wc shipping_zone_location list 1 --user=1 --format=json
```

### Update Locations (Replace All) — via `wp eval`

Since there is no CLI `update` subcommand, use `wp eval` to invoke the WooCommerce REST API. The PUT request to `/wc/v3/shipping/zones/{id}/locations` **replaces all locations** for a zone. Include all desired locations in one call.

```bash
# Single country
wp eval '
  wp_set_current_user(1);
  $r = new WP_REST_Request("PUT", "/wc/v3/shipping/zones/1/locations");
  $r->set_body(json_encode([["code" => "US", "type" => "country"]]));
  $r->set_header("Content-Type", "application/json");
  rest_do_request($r);
'

# Multiple countries
wp eval '
  wp_set_current_user(1);
  $r = new WP_REST_Request("PUT", "/wc/v3/shipping/zones/1/locations");
  $r->set_body(json_encode([
    ["code" => "US", "type" => "country"],
    ["code" => "CA", "type" => "country"]
  ]));
  $r->set_header("Content-Type", "application/json");
  rest_do_request($r);
'

# Specific states
wp eval '
  wp_set_current_user(1);
  $r = new WP_REST_Request("PUT", "/wc/v3/shipping/zones/1/locations");
  $r->set_body(json_encode([
    ["code" => "US:CA", "type" => "state"],
    ["code" => "US:NY", "type" => "state"],
    ["code" => "US:TX", "type" => "state"]
  ]));
  $r->set_header("Content-Type", "application/json");
  rest_do_request($r);
'

# Postcodes/ZIP codes
wp eval '
  wp_set_current_user(1);
  $r = new WP_REST_Request("PUT", "/wc/v3/shipping/zones/1/locations");
  $r->set_body(json_encode([
    ["code" => "90210", "type" => "postcode"],
    ["code" => "10001", "type" => "postcode"]
  ]));
  $r->set_header("Content-Type", "application/json");
  rest_do_request($r);
'

# Postcode ranges
wp eval '
  wp_set_current_user(1);
  $r = new WP_REST_Request("PUT", "/wc/v3/shipping/zones/1/locations");
  $r->set_body(json_encode([["code" => "90000...99999", "type" => "postcode"]]));
  $r->set_header("Content-Type", "application/json");
  rest_do_request($r);
'

# Continent
wp eval '
  wp_set_current_user(1);
  $r = new WP_REST_Request("PUT", "/wc/v3/shipping/zones/1/locations");
  $r->set_body(json_encode([["code" => "EU", "type" => "continent"]]));
  $r->set_header("Content-Type", "application/json");
  rest_do_request($r);
'

# Mixed location types
wp eval '
  wp_set_current_user(1);
  $r = new WP_REST_Request("PUT", "/wc/v3/shipping/zones/1/locations");
  $r->set_body(json_encode([
    ["code" => "US", "type" => "country"],
    ["code" => "CA:ON", "type" => "state"],
    ["code" => "90210", "type" => "postcode"]
  ]));
  $r->set_header("Content-Type", "application/json");
  rest_do_request($r);
'
```

**Location Types:**

| Type | Code Format | Example |
|------|-------------|---------|
| `continent` | Continent code | `NA`, `EU`, `AS`, `AF`, `OC`, `SA`, `AN` |
| `country` | ISO 3166-1 alpha-2 | `US`, `CA`, `GB`, `DE`, `AU` |
| `state` | Country:State | `US:CA`, `US:NY`, `CA:ON`, `GB:LND` |
| `postcode` | ZIP/postal code | `90210`, `10001`, `SW1A 1AA` |

**Continent Codes:**

| Code | Continent |
|------|-----------|
| `NA` | North America |
| `SA` | South America |
| `EU` | Europe |
| `AF` | Africa |
| `AS` | Asia |
| `OC` | Oceania |
| `AN` | Antarctica |

---

## Shipping Zone Methods — `wp wc shipping_zone_method`

### List Methods in Zone

```bash
wp wc shipping_zone_method list 1 --user=1
wp wc shipping_zone_method list 1 --user=1 --format=json
```

### Add Method to Zone

```bash
# Flat rate
wp wc shipping_zone_method create 1 --method_id="flat_rate" --user=1

# Free shipping
wp wc shipping_zone_method create 1 --method_id="free_shipping" --user=1

# Local pickup
wp wc shipping_zone_method create 1 --method_id="local_pickup" --user=1

# Get instance ID for configuration
INSTANCE_ID=$(wp wc shipping_zone_method create 1 --method_id="flat_rate" --user=1 --porcelain)
```

**Available Method IDs:**

| Method ID | Description |
|-----------|-------------|
| `flat_rate` | Fixed cost shipping |
| `free_shipping` | Free shipping (can require minimum order/coupon) |
| `local_pickup` | Customer picks up locally |

Third-party plugins may register additional methods (e.g., `table_rate`, `woocommerce_shipping_usps`).

### Get Method

```bash
wp wc shipping_zone_method get 1 5 --user=1
```

### Update Method

```bash
# Enable/disable
wp wc shipping_zone_method update 1 5 --enabled=true --user=1
wp wc shipping_zone_method update 1 5 --enabled=false --user=1

# Update settings
wp wc shipping_zone_method update 1 5 \
  --settings='{"title":"Standard Shipping","cost":"9.99"}' --user=1

# Flat rate with formula
wp wc shipping_zone_method update 1 5 \
  --settings='{"title":"Weight-Based","cost":"[qty] * 2.50"}' --user=1

# Free shipping with minimum order
wp wc shipping_zone_method update 1 6 \
  --settings='{"title":"Free Shipping","requires":"min_amount","min_amount":"50.00"}' --user=1

# Free shipping with coupon
wp wc shipping_zone_method update 1 6 \
  --settings='{"requires":"coupon"}' --user=1

# Free shipping with minimum amount OR coupon
wp wc shipping_zone_method update 1 6 \
  --settings='{"requires":"either","min_amount":"75.00"}' --user=1

# Free shipping with minimum amount AND coupon
wp wc shipping_zone_method update 1 6 \
  --settings='{"requires":"both","min_amount":"75.00"}' --user=1
```

**Flat Rate Settings:**

| Setting | Type | Description |
|---------|------|-------------|
| `title` | string | Method title shown to customer |
| `tax_status` | string | taxable, none |
| `cost` | string | Cost (supports formulas) |

**Flat Rate Cost Formulas:**

| Placeholder | Description |
|------------|-------------|
| `[qty]` | Number of items in cart |
| `[cost]` | Cost of items |
| `[fee percent="10" min_fee="5"]` | Percentage-based fee with optional minimum |

Examples:
- `"10.00"` — Flat $10
- `"[qty] * 2.50"` — $2.50 per item
- `"10 + ([qty] - 1) * 2"` — $10 base + $2 per additional item
- `"[fee percent=\"10\" min_fee=\"5\"]"` — 10% of cart total, minimum $5

**Free Shipping Settings:**

| Setting | Type | Description |
|---------|------|-------------|
| `title` | string | Method title |
| `requires` | string | Requirement: (empty), coupon, min_amount, either, both |
| `min_amount` | string | Minimum order amount |
| `ignore_discounts` | string | Apply min order rule before coupon discounts (yes/no, default: no) |

**Local Pickup Settings:**

| Setting | Type | Description |
|---------|------|-------------|
| `title` | string | Method title |
| `tax_status` | string | taxable, none |
| `cost` | string | Cost for local pickup |

### Delete Method from Zone

```bash
wp wc shipping_zone_method delete 1 5 --force=true --user=1
```

---

## Available Shipping Methods — `wp wc shipping_method`

### List All Methods

```bash
wp wc shipping_method list --user=1
wp wc shipping_method list --user=1 --format=json
```

### Get Method Details

```bash
wp wc shipping_method get flat_rate --user=1
```

**Default Methods:**

| ID | Title | Description |
|----|-------|-------------|
| `flat_rate` | Flat rate | Fixed cost shipping |
| `free_shipping` | Free shipping | Zero-cost shipping |
| `local_pickup` | Local pickup | In-store pickup |

---

## Shipping Classes — `wp wc product_shipping_class`

See `references/products.md` for shipping class CRUD commands.

Shipping classes allow different flat rate costs per class:

```bash
# Create shipping classes
wp wc product_shipping_class create --name="Standard" --slug="standard" --user=1
wp wc product_shipping_class create --name="Heavy" --slug="heavy" --user=1
wp wc product_shipping_class create --name="Oversized" --slug="oversized" --user=1

# Configure class costs in flat rate method via wp option
# Shipping method settings include per-class costs
wp wc shipping_zone_method update 1 5 \
  --settings='{"title":"Flat Rate","cost":"5.00","class_cost_standard":"5.00","class_cost_heavy":"15.00","class_cost_oversized":"25.00","no_class_cost":"5.00","type":"class"}' --user=1
```

**Shipping Class Cost Calculation Types:**

| Type | Description |
|------|-------------|
| `class` | Per shipping class — charge shipping for each class individually |
| `order` | Per order — charge shipping for the most expensive class |

---

## Tax Rates — `wp wc tax`

### List Tax Rates

```bash
wp wc tax list --user=1
wp wc tax list --user=1 --format=json
wp wc tax list --user=1 --class=standard
wp wc tax list --user=1 --per_page=100
```

**List Filter Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--page` | integer | Page number |
| `--per_page` | integer | Per page (max: 100) |
| `--offset` | integer | Skip N |
| `--order` | string | asc, desc |
| `--orderby` | string | id, order, priority |
| `--class` | string | Tax class: standard, reduced-rate, zero-rate |

### Get Tax Rate

```bash
wp wc tax get 1 --user=1
wp wc tax get 1 --user=1 --format=json
```

### Create Tax Rate

```bash
# Basic tax rate
wp wc tax create \
  --country="US" \
  --state="CA" \
  --rate="7.25" \
  --name="CA State Tax" \
  --user=1

# Tax rate with all options
wp wc tax create \
  --country="US" \
  --state="CA" \
  --postcode="90210" \
  --city="Beverly Hills" \
  --rate="9.50" \
  --name="Beverly Hills Tax" \
  --priority=1 \
  --compound=false \
  --shipping=true \
  --order=1 \
  --class="standard" \
  --user=1

# Wildcard postcode (applies to all postcodes)
wp wc tax create --country="US" --state="NY" --rate="8.00" --name="NY Tax" --user=1

# Postcode range
wp wc tax create --country="US" --state="CA" --postcode="90000...90999" --rate="9.00" --name="LA Area Tax" --user=1

# Reduced rate class
wp wc tax create --country="US" --state="CA" --rate="0" --name="No Tax" --class="reduced-rate" --user=1

# Multiple states
wp wc tax create --country="US" --state="CA" --rate="7.25" --name="CA" --user=1
wp wc tax create --country="US" --state="NY" --rate="8.00" --name="NY" --user=1
wp wc tax create --country="US" --state="TX" --rate="6.25" --name="TX" --user=1
wp wc tax create --country="US" --state="FL" --rate="6.00" --name="FL" --user=1
```

**Tax Rate Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--country` | string | ISO 3166-1 alpha-2 country code |
| `--state` | string | State code |
| `--postcode` | string | Postcode or range (90000...90999) |
| `--city` | string | City name |
| `--rate` | string | Tax rate percentage |
| `--name` | string | Tax rate name |
| `--priority` | integer | Priority (rates with same priority are combined) |
| `--compound` | boolean | Compound tax (applied on top of other taxes) |
| `--shipping` | boolean | Apply to shipping (default: true) |
| `--order` | integer | Sort order |
| `--class` | string | Tax class: standard, reduced-rate, zero-rate |

### Update Tax Rate

```bash
wp wc tax update 1 --rate="7.50" --user=1
wp wc tax update 1 --name="Updated CA Tax" --user=1
wp wc tax update 1 --compound=true --user=1
```

### Delete Tax Rate

```bash
wp wc tax delete 1 --force=true --user=1
```

### Delete All Tax Rates (System Tool)

```bash
wp wc tool run delete_taxes --user=1
```

---

## Tax Classes — `wp wc tax_class`

### List Tax Classes

```bash
wp wc tax_class list --user=1
wp wc tax_class list --user=1 --format=json
```

**Default Tax Classes:**

| Slug | Name |
|------|------|
| `standard` | Standard |
| `reduced-rate` | Reduced rate |
| `zero-rate` | Zero rate |

### Create Tax Class

```bash
wp wc tax_class create --name="Luxury Rate" --user=1
```

**Tax Class Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--name` | string | Tax class name (required) |

### Get Tax Class

```bash
wp wc tax_class get standard --user=1
wp wc tax_class get reduced-rate --user=1 --format=json
```

### Delete Tax Class

```bash
wp wc tax_class delete luxury-rate --force=true --user=1
```

**Note:** Standard rate cannot be deleted.

---

## Tax-Related WP Options

Configure tax display and calculation behavior via `wp option update`:

```bash
# Enable taxes
wp option update woocommerce_calc_taxes "yes"

# Tax calculation based on
wp option update woocommerce_tax_based_on "shipping"  # shipping, billing, base

# Shipping tax class
wp option update woocommerce_shipping_tax_class ""  # empty = based on cart items

# Rounding
wp option update woocommerce_tax_round_at_subtotal "no"

# Display in shop
wp option update woocommerce_tax_display_shop "excl"  # excl, incl

# Display in cart
wp option update woocommerce_tax_display_cart "excl"  # excl, incl

# Price suffix
wp option update woocommerce_price_display_suffix ""  # e.g. "incl. VAT"

# Tax totals display
wp option update woocommerce_tax_total_display "itemized"  # itemized, single

# Prices entered with tax
wp option update woocommerce_prices_include_tax "no"  # yes, no
```

---

## Complete Shipping Zone Setup Example

```bash
#!/bin/bash
# Full shipping configuration script

USER=1

# Create shipping classes
wp wc product_shipping_class create --name="Standard" --slug="standard" --user=$USER
wp wc product_shipping_class create --name="Heavy" --slug="heavy" --user=$USER
wp wc product_shipping_class create --name="Fragile" --slug="fragile" --user=$USER

# Zone 1: US Domestic
US_ZONE=$(wp wc shipping_zone create --name="United States" --order=1 --user=$USER --porcelain)
wp eval "
  wp_set_current_user($USER);
  \$r = new WP_REST_Request('PUT', '/wc/v3/shipping/zones/$US_ZONE/locations');
  \$r->set_body(json_encode([['code' => 'US', 'type' => 'country']]));
  \$r->set_header('Content-Type', 'application/json');
  rest_do_request(\$r);
"

# Add flat rate to US zone
US_FLAT=$(wp wc shipping_zone_method create $US_ZONE --method_id="flat_rate" --user=$USER --porcelain)
wp wc shipping_zone_method update $US_ZONE $US_FLAT --settings='{"title":"Standard Shipping","cost":"7.99","class_cost_heavy":"15.00","class_cost_fragile":"12.00","type":"class"}' --user=$USER

# Add free shipping to US zone (orders over $50)
US_FREE=$(wp wc shipping_zone_method create $US_ZONE --method_id="free_shipping" --user=$USER --porcelain)
wp wc shipping_zone_method update $US_ZONE $US_FREE --settings='{"title":"Free Shipping","requires":"min_amount","min_amount":"50.00"}' --user=$USER

# Add local pickup to US zone
US_PICKUP=$(wp wc shipping_zone_method create $US_ZONE --method_id="local_pickup" --user=$USER --porcelain)
wp wc shipping_zone_method update $US_ZONE $US_PICKUP --settings='{"title":"Store Pickup","cost":"0"}' --user=$USER

# Zone 2: Canada
CA_ZONE=$(wp wc shipping_zone create --name="Canada" --order=2 --user=$USER --porcelain)
wp eval "
  wp_set_current_user($USER);
  \$r = new WP_REST_Request('PUT', '/wc/v3/shipping/zones/$CA_ZONE/locations');
  \$r->set_body(json_encode([['code' => 'CA', 'type' => 'country']]));
  \$r->set_header('Content-Type', 'application/json');
  rest_do_request(\$r);
"
CA_FLAT=$(wp wc shipping_zone_method create $CA_ZONE --method_id="flat_rate" --user=$USER --porcelain)
wp wc shipping_zone_method update $CA_ZONE $CA_FLAT --settings='{"title":"Standard International","cost":"14.99"}' --user=$USER

# Zone 3: Europe
EU_ZONE=$(wp wc shipping_zone create --name="Europe" --order=3 --user=$USER --porcelain)
wp eval "
  wp_set_current_user($USER);
  \$r = new WP_REST_Request('PUT', '/wc/v3/shipping/zones/$EU_ZONE/locations');
  \$r->set_body(json_encode([['code' => 'EU', 'type' => 'continent']]));
  \$r->set_header('Content-Type', 'application/json');
  rest_do_request(\$r);
"
EU_FLAT=$(wp wc shipping_zone_method create $EU_ZONE --method_id="flat_rate" --user=$USER --porcelain)
wp wc shipping_zone_method update $EU_ZONE $EU_FLAT --settings='{"title":"International Shipping","cost":"24.99"}' --user=$USER

# Zone 0 (Rest of World) already exists, add method
ROW_FLAT=$(wp wc shipping_zone_method create 0 --method_id="flat_rate" --user=$USER --porcelain)
wp wc shipping_zone_method update 0 $ROW_FLAT --settings='{"title":"Worldwide Shipping","cost":"39.99"}' --user=$USER

echo "Shipping zones configured!"
```
