# WooCommerce REST API v3: Shipping, Tax, Settings, Payment Gateways & System Status Reference

## Shipping Zones

### Endpoints

```
GET    /wc/v3/shipping/zones                       - List all shipping zones
POST   /wc/v3/shipping/zones                       - Create a shipping zone
GET    /wc/v3/shipping/zones/{id}                   - Retrieve a shipping zone
PUT    /wc/v3/shipping/zones/{id}                   - Update a shipping zone
DELETE /wc/v3/shipping/zones/{id}                   - Delete a shipping zone
```

### Zone Properties

| Property | Type | Description |
|----------|------|-------------|
| `id` | integer | Unique identifier. **Read-only.** |
| `name` | string | Shipping zone name. **Required on create.** |
| `order` | integer | Shipping zone order (sort priority). |

**Note:** Zone 0 is "Locations not covered by other zones" -- it cannot be created, updated, or deleted. Only add methods to Zone 0.

### List Zones

```bash
curl -X GET https://example.com/wp-json/wc/v3/shipping/zones \
  -u consumer_key:consumer_secret
```

### Create a Zone

```bash
curl -X POST https://example.com/wp-json/wc/v3/shipping/zones \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "US Domestic",
    "order": 1
  }'
```

### Update a Zone

```bash
curl -X PUT https://example.com/wp-json/wc/v3/shipping/zones/1 \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "United States",
    "order": 0
  }'
```

### Delete a Zone

```bash
curl -X DELETE https://example.com/wp-json/wc/v3/shipping/zones/1 \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "force": true
  }'
```

---

## Shipping Zone Locations

### Endpoints

```
GET    /wc/v3/shipping/zones/{id}/locations          - List locations for a zone
PUT    /wc/v3/shipping/zones/{id}/locations          - Update locations (replaces all)
```

**Important:** The PUT endpoint REPLACES ALL locations for the zone. To add a location, first GET existing locations, then PUT back the full list with the new location included.

### Location Properties

| Property | Type | Values | Description |
|----------|------|--------|-------------|
| `code` | string | | Location code (e.g., `"US"`, `"US:CA"`, `"90210"`) |
| `type` | string | `postcode`, `state`, `country`, `continent` | Location type |

**Location Type Codes:**

| Type | Code Format | Examples |
|------|-------------|---------|
| `continent` | Continent code | `NA`, `EU`, `AS`, `AF`, `OC`, `SA`, `AN` |
| `country` | ISO 3166-1 alpha-2 | `US`, `CA`, `GB`, `DE`, `AU` |
| `state` | Country:State | `US:CA`, `US:NY`, `CA:ON`, `GB:LND` |
| `postcode` | ZIP/postal code | `90210`, `10001`, `SW1A 1AA` |

### List Locations

```bash
curl -X GET https://example.com/wp-json/wc/v3/shipping/zones/1/locations \
  -u consumer_key:consumer_secret
```

### Set Locations (Single Country)

```bash
curl -X PUT https://example.com/wp-json/wc/v3/shipping/zones/1/locations \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '[
    {"code": "US", "type": "country"}
  ]'
```

### Set Locations (Multiple Countries)

```bash
curl -X PUT https://example.com/wp-json/wc/v3/shipping/zones/1/locations \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '[
    {"code": "US", "type": "country"},
    {"code": "CA", "type": "country"}
  ]'
```

### Set Locations (Specific States)

```bash
curl -X PUT https://example.com/wp-json/wc/v3/shipping/zones/1/locations \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '[
    {"code": "US:CA", "type": "state"},
    {"code": "US:NY", "type": "state"},
    {"code": "US:TX", "type": "state"}
  ]'
```

### Set Locations (Continent)

```bash
curl -X PUT https://example.com/wp-json/wc/v3/shipping/zones/3/locations \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '[
    {"code": "EU", "type": "continent"}
  ]'
```

### Set Locations (Postcodes)

```bash
curl -X PUT https://example.com/wp-json/wc/v3/shipping/zones/1/locations \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '[
    {"code": "90210", "type": "postcode"},
    {"code": "10001", "type": "postcode"}
  ]'
```

### Set Locations (Mixed Types)

```bash
curl -X PUT https://example.com/wp-json/wc/v3/shipping/zones/1/locations \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '[
    {"code": "US", "type": "country"},
    {"code": "CA:ON", "type": "state"},
    {"code": "90210", "type": "postcode"}
  ]'
```

---

## Shipping Zone Methods

### Endpoints

```
GET    /wc/v3/shipping/zones/{zone_id}/methods                      - List methods in zone
POST   /wc/v3/shipping/zones/{zone_id}/methods                      - Add method to zone
GET    /wc/v3/shipping/zones/{zone_id}/methods/{instance_id}        - Retrieve a method
PUT    /wc/v3/shipping/zones/{zone_id}/methods/{instance_id}        - Update a method
DELETE /wc/v3/shipping/zones/{zone_id}/methods/{instance_id}        - Delete a method
```

### Method Properties

| Property | Type | Description |
|----------|------|-------------|
| `id` | integer | Unique identifier. **Read-only.** |
| `instance_id` | integer | Shipping method instance ID. **Read-only.** |
| `title` | string | Shipping method title. **Read-only.** |
| `order` | integer | Sort order. |
| `enabled` | boolean | Whether the method is enabled. |
| `method_id` | string | Shipping method ID (e.g., `flat_rate`). **Read-only.** |
| `method_title` | string | Shipping method full title. **Read-only.** |
| `method_description` | string | Shipping method description. **Read-only.** |
| `settings` | object | Method settings. Each key has `.id`, `.label`, `.description`, `.type`, `.value`, `.default`, `.tip`, `.placeholder`. |

**Available method_id Values:**

| Method ID | Description |
|-----------|-------------|
| `flat_rate` | Fixed or formula-based cost shipping |
| `free_shipping` | Free shipping (can require minimum order or coupon) |
| `local_pickup` | Customer picks up at store |

Third-party plugins may register additional methods (e.g., `table_rate`, `woocommerce_shipping_usps`).

### Flat Rate Settings

| Setting | Type | Description |
|---------|------|-------------|
| `title` | string | Method title shown to customer |
| `tax_status` | string | `taxable` or `none` |
| `cost` | string | Cost amount (supports formulas) |

**Flat Rate Cost Formulas:**

| Placeholder | Description |
|-------------|-------------|
| `[qty]` | Number of items in cart |
| `[cost]` | Cost of items |
| `[fee percent="10" min_fee="5"]` | Percentage-based fee with optional minimum |

Examples:
- `"10.00"` -- Flat $10
- `"[qty] * 2.50"` -- $2.50 per item
- `"10 + ([qty] - 1) * 2"` -- $10 base + $2 per additional item
- `"[fee percent=\"10\" min_fee=\"5\"]"` -- 10% of cart total, minimum $5

### Free Shipping Settings

| Setting | Type | Description |
|---------|------|-------------|
| `title` | string | Method title |
| `requires` | string | Requirement: (empty), `coupon`, `min_amount`, `either`, `both` |
| `min_amount` | string | Minimum order amount |
| `ignore_discounts` | string | Apply min order rule before coupon discounts (`yes`/`no`) |

### Local Pickup Settings

| Setting | Type | Description |
|---------|------|-------------|
| `title` | string | Method title |
| `tax_status` | string | `taxable` or `none` |
| `cost` | string | Cost for local pickup |

### List Methods in a Zone

```bash
curl -X GET https://example.com/wp-json/wc/v3/shipping/zones/1/methods \
  -u consumer_key:consumer_secret
```

### Add Flat Rate Method

```bash
curl -X POST https://example.com/wp-json/wc/v3/shipping/zones/1/methods \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "method_id": "flat_rate"
  }'
```

### Add Free Shipping Method

```bash
curl -X POST https://example.com/wp-json/wc/v3/shipping/zones/1/methods \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "method_id": "free_shipping"
  }'
```

### Add Local Pickup Method

```bash
curl -X POST https://example.com/wp-json/wc/v3/shipping/zones/1/methods \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "method_id": "local_pickup"
  }'
```

### Update Flat Rate Cost

```bash
curl -X PUT https://example.com/wp-json/wc/v3/shipping/zones/1/methods/5 \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "settings": {
      "title": "Standard Shipping",
      "cost": "9.99"
    }
  }'
```

### Update Flat Rate with Formula

```bash
curl -X PUT https://example.com/wp-json/wc/v3/shipping/zones/1/methods/5 \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "settings": {
      "title": "Weight-Based Shipping",
      "cost": "[qty] * 2.50"
    }
  }'
```

### Update Free Shipping with Minimum Amount

```bash
curl -X PUT https://example.com/wp-json/wc/v3/shipping/zones/1/methods/6 \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "settings": {
      "title": "Free Shipping",
      "requires": "min_amount",
      "min_amount": "50.00"
    }
  }'
```

### Update Free Shipping with Minimum Amount AND Coupon

```bash
curl -X PUT https://example.com/wp-json/wc/v3/shipping/zones/1/methods/6 \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "settings": {
      "requires": "both",
      "min_amount": "75.00"
    }
  }'
```

### Enable/Disable a Method

```bash
curl -X PUT https://example.com/wp-json/wc/v3/shipping/zones/1/methods/5 \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "enabled": false
  }'
```

### Delete a Method

```bash
curl -X DELETE https://example.com/wp-json/wc/v3/shipping/zones/1/methods/5 \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "force": true
  }'
```

---

## Shipping Methods (Global List)

### Endpoints

```
GET    /wc/v3/shipping_methods          - List all available shipping methods
GET    /wc/v3/shipping_methods/{id}     - Retrieve a shipping method
```

### Properties

| Property | Type | Description |
|----------|------|-------------|
| `id` | string | Method ID. **Read-only.** |
| `title` | string | Shipping method title. **Read-only.** |
| `description` | string | Shipping method description. **Read-only.** |

### List All Shipping Methods

```bash
curl -X GET https://example.com/wp-json/wc/v3/shipping_methods \
  -u consumer_key:consumer_secret
```

### Get a Shipping Method

```bash
curl -X GET https://example.com/wp-json/wc/v3/shipping_methods/flat_rate \
  -u consumer_key:consumer_secret
```

---

## Complete Shipping Zone Setup Example

Set up a full shipping configuration with multiple zones, locations, and methods.

```bash
#!/bin/bash
# Complete shipping zone setup via REST API

BASE_URL="https://example.com/wp-json/wc/v3"
AUTH="consumer_key:consumer_secret"

# 1. Create US Domestic zone
US_ZONE_ID=$(curl -s -X POST "$BASE_URL/shipping/zones" \
  -u "$AUTH" \
  -H "Content-Type: application/json" \
  -d '{"name": "United States", "order": 1}' | jq -r '.id')

# 2. Set US zone locations
curl -X PUT "$BASE_URL/shipping/zones/$US_ZONE_ID/locations" \
  -u "$AUTH" \
  -H "Content-Type: application/json" \
  -d '[{"code": "US", "type": "country"}]'

# 3. Add flat rate to US zone
US_FLAT_ID=$(curl -s -X POST "$BASE_URL/shipping/zones/$US_ZONE_ID/methods" \
  -u "$AUTH" \
  -H "Content-Type: application/json" \
  -d '{"method_id": "flat_rate"}' | jq -r '.instance_id')

# 4. Configure flat rate settings
curl -X PUT "$BASE_URL/shipping/zones/$US_ZONE_ID/methods/$US_FLAT_ID" \
  -u "$AUTH" \
  -H "Content-Type: application/json" \
  -d '{"settings": {"title": "Standard Shipping", "cost": "7.99", "tax_status": "taxable"}}'

# 5. Add free shipping for orders over $50
US_FREE_ID=$(curl -s -X POST "$BASE_URL/shipping/zones/$US_ZONE_ID/methods" \
  -u "$AUTH" \
  -H "Content-Type: application/json" \
  -d '{"method_id": "free_shipping"}' | jq -r '.instance_id')

curl -X PUT "$BASE_URL/shipping/zones/$US_ZONE_ID/methods/$US_FREE_ID" \
  -u "$AUTH" \
  -H "Content-Type: application/json" \
  -d '{"settings": {"title": "Free Shipping", "requires": "min_amount", "min_amount": "50.00"}}'

# 6. Add local pickup
curl -X POST "$BASE_URL/shipping/zones/$US_ZONE_ID/methods" \
  -u "$AUTH" \
  -H "Content-Type: application/json" \
  -d '{"method_id": "local_pickup"}'

# 7. Create Europe zone
EU_ZONE_ID=$(curl -s -X POST "$BASE_URL/shipping/zones" \
  -u "$AUTH" \
  -H "Content-Type: application/json" \
  -d '{"name": "Europe", "order": 2}' | jq -r '.id')

curl -X PUT "$BASE_URL/shipping/zones/$EU_ZONE_ID/locations" \
  -u "$AUTH" \
  -H "Content-Type: application/json" \
  -d '[{"code": "EU", "type": "continent"}]'

EU_FLAT_ID=$(curl -s -X POST "$BASE_URL/shipping/zones/$EU_ZONE_ID/methods" \
  -u "$AUTH" \
  -H "Content-Type: application/json" \
  -d '{"method_id": "flat_rate"}' | jq -r '.instance_id')

curl -X PUT "$BASE_URL/shipping/zones/$EU_ZONE_ID/methods/$EU_FLAT_ID" \
  -u "$AUTH" \
  -H "Content-Type: application/json" \
  -d '{"settings": {"title": "International Shipping", "cost": "24.99"}}'

# 8. Add method to Zone 0 (Rest of World) -- zone 0 always exists
ROW_FLAT_ID=$(curl -s -X POST "$BASE_URL/shipping/zones/0/methods" \
  -u "$AUTH" \
  -H "Content-Type: application/json" \
  -d '{"method_id": "flat_rate"}' | jq -r '.instance_id')

curl -X PUT "$BASE_URL/shipping/zones/0/methods/$ROW_FLAT_ID" \
  -u "$AUTH" \
  -H "Content-Type: application/json" \
  -d '{"settings": {"title": "Worldwide Shipping", "cost": "39.99"}}'

echo "Shipping zones configured."
```

---

## Tax Rates

### Endpoints

```
GET    /wc/v3/taxes          - List all tax rates
POST   /wc/v3/taxes          - Create a tax rate
GET    /wc/v3/taxes/{id}     - Retrieve a tax rate
PUT    /wc/v3/taxes/{id}     - Update a tax rate
DELETE /wc/v3/taxes/{id}     - Delete a tax rate
POST   /wc/v3/taxes/batch    - Batch create/update/delete tax rates
```

### Tax Rate Properties

| Property | Type | Description |
|----------|------|-------------|
| `id` | integer | Unique identifier. **Read-only.** |
| `country` | string | Country ISO 3166-1 alpha-2 code. |
| `state` | string | State code. |
| `postcode` | string | Postcode/ZIP. **Deprecated** -- use `postcodes`. |
| `city` | string | City name. **Deprecated** -- use `cities`. |
| `postcodes` | array | Array of postcodes/ZIPs. Supports ranges (e.g., `"90000...90999"`). |
| `cities` | array | Array of city names. |
| `rate` | string | Tax rate percentage (e.g., `"7.25"`). |
| `name` | string | Tax rate name. |
| `priority` | integer | Tax priority. Rates with same priority are combined. |
| `compound` | boolean | Whether tax is compound (applied on top of other taxes). |
| `shipping` | boolean | Whether tax applies to shipping. Default: `true`. |
| `order` | integer | Sort order. |
| `class` | string | Tax class. Values: `standard`, `reduced-rate`, `zero-rate`. Default: `standard`. |

### List Query Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `context` | string | `view` | Scope: `view` or `edit` |
| `page` | integer | `1` | Page number |
| `per_page` | integer | `10` | Results per page (max: 100) |
| `offset` | integer | | Offset to skip results |
| `order` | string | `asc` | Sort order: `asc` or `desc` |
| `orderby` | string | `order` | Sort by: `id`, `order`, `priority` |
| `class` | string | | Filter by tax class: `standard`, `reduced-rate`, `zero-rate` |

### List Tax Rates

```bash
curl -X GET https://example.com/wp-json/wc/v3/taxes \
  -u consumer_key:consumer_secret
```

### List Tax Rates by Class

```bash
curl -X GET "https://example.com/wp-json/wc/v3/taxes?class=standard&per_page=100" \
  -u consumer_key:consumer_secret
```

### Create a Tax Rate

```bash
curl -X POST https://example.com/wp-json/wc/v3/taxes \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "country": "US",
    "state": "CA",
    "rate": "7.25",
    "name": "CA State Tax",
    "shipping": true,
    "class": "standard"
  }'
```

### Create a Tax Rate with Postcodes and Cities

```bash
curl -X POST https://example.com/wp-json/wc/v3/taxes \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "country": "US",
    "state": "CA",
    "postcodes": ["90210", "90211", "90212"],
    "cities": ["Beverly Hills"],
    "rate": "9.50",
    "name": "Beverly Hills Tax",
    "priority": 1,
    "compound": false,
    "shipping": true,
    "class": "standard"
  }'
```

### Create a Tax Rate with Postcode Range

```bash
curl -X POST https://example.com/wp-json/wc/v3/taxes \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "country": "US",
    "state": "CA",
    "postcodes": ["90000...90999"],
    "rate": "9.00",
    "name": "LA Area Tax"
  }'
```

### Create a Compound Tax Rate

```bash
curl -X POST https://example.com/wp-json/wc/v3/taxes \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "country": "CA",
    "state": "QC",
    "rate": "9.975",
    "name": "QST",
    "priority": 2,
    "compound": true,
    "shipping": true
  }'
```

### Update a Tax Rate

```bash
curl -X PUT https://example.com/wp-json/wc/v3/taxes/1 \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "rate": "7.50",
    "name": "Updated CA Tax"
  }'
```

### Delete a Tax Rate

```bash
curl -X DELETE https://example.com/wp-json/wc/v3/taxes/1 \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "force": true
  }'
```

### Batch Create/Update/Delete Tax Rates

```bash
curl -X POST https://example.com/wp-json/wc/v3/taxes/batch \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "create": [
      {
        "country": "US",
        "state": "NY",
        "rate": "8.00",
        "name": "NY State Tax"
      },
      {
        "country": "US",
        "state": "TX",
        "rate": "6.25",
        "name": "TX State Tax"
      }
    ],
    "update": [
      {
        "id": 1,
        "rate": "7.50"
      }
    ],
    "delete": [2, 3]
  }'
```

---

## Tax Classes

### Endpoints

```
GET    /wc/v3/taxes/classes          - List all tax classes
POST   /wc/v3/taxes/classes          - Create a tax class
DELETE /wc/v3/taxes/classes/{slug}   - Delete a tax class
```

### Tax Class Properties

| Property | Type | Description |
|----------|------|-------------|
| `slug` | string | Unique identifier (URL-safe). **Read-only.** |
| `name` | string | Tax class name. **Required on create.** |

**Default Tax Classes:**

| Slug | Name |
|------|------|
| `standard` | Standard |
| `reduced-rate` | Reduced rate |
| `zero-rate` | Zero rate |

**Note:** The `standard` class cannot be deleted.

### List Tax Classes

```bash
curl -X GET https://example.com/wp-json/wc/v3/taxes/classes \
  -u consumer_key:consumer_secret
```

### Create a Tax Class

```bash
curl -X POST https://example.com/wp-json/wc/v3/taxes/classes \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Luxury Rate"
  }'
```

### Delete a Tax Class

```bash
curl -X DELETE https://example.com/wp-json/wc/v3/taxes/classes/luxury-rate \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "force": true
  }'
```

---

## Settings

### Endpoints

```
GET    /wc/v3/settings                                    - List all setting groups
GET    /wc/v3/settings/{group_id}                         - List all settings in a group
GET    /wc/v3/settings/{group_id}/{id}                    - Retrieve a single setting
PUT    /wc/v3/settings/{group_id}/{id}                    - Update a single setting
POST   /wc/v3/settings/{group_id}/batch                   - Batch update settings in a group
POST   /wc/v3/settings/batch                              - Batch update settings across groups
```

### Setting Group Properties

| Property | Type | Description |
|----------|------|-------------|
| `id` | string | Unique group identifier. |
| `label` | string | Group display label. |
| `description` | string | Group description. |
| `parent_id` | string | Parent group ID (for sub-groups). |
| `sub_groups` | array | Child group IDs. |

### Setting Properties

| Property | Type | Description |
|----------|------|-------------|
| `id` | string | Unique setting identifier. |
| `label` | string | Setting display label. |
| `description` | string | Setting description. |
| `type` | string | Setting type (e.g., `text`, `select`, `checkbox`, `textarea`, `multiselect`). |
| `value` | mixed | Current value. |
| `default` | mixed | Default value. |
| `tip` | string | Help text. |
| `placeholder` | string | Placeholder text. |
| `options` | object | Available options for `select`/`multiselect` types. |

### Available Setting Groups

| Group ID | Label | Parent |
|----------|-------|--------|
| `wc_admin` | WooCommerce Admin | |
| `general` | General | |
| `products` | Products | |
| `tax` | Tax | |
| `shipping` | Shipping | |
| `checkout` | Payments | |
| `account` | Accounts & Privacy | |
| `email` | Emails | |
| `integration` | Integration | |
| `site-visibility` | Site visibility | |
| `advanced` | Advanced | |
| `email_new_order` | New order | `email` |
| `email_cancelled_order` | Cancelled order | `email` |
| `email_customer_cancelled_order` | Cancelled order | `email` |
| `email_failed_order` | Failed order | `email` |
| `email_customer_failed_order` | Failed order | `email` |
| `email_customer_on_hold_order` | Order on-hold | `email` |
| `email_customer_processing_order` | Processing order | `email` |
| `email_customer_completed_order` | Completed order | `email` |
| `email_customer_refunded_order` | Refunded order | `email` |
| `email_customer_invoice` | Order details | `email` |
| `email_customer_note` | Customer note | `email` |
| `email_customer_reset_password` | Reset password | `email` |
| `email_customer_new_account` | New account | `email` |

### Common Settings by Group

**general:**

| Setting ID | Description |
|------------|-------------|
| `woocommerce_store_address` | Store street address |
| `woocommerce_store_address_2` | Store address line 2 |
| `woocommerce_store_city` | Store city |
| `woocommerce_default_country` | Country/State (e.g., `US:CA`) |
| `woocommerce_store_postcode` | Store postcode/ZIP |
| `woocommerce_allowed_countries` | Selling locations: `all`, `specific`, `all_except` |
| `woocommerce_specific_allowed_countries` | Array of allowed country codes |
| `woocommerce_ship_to_countries` | Shipping locations |
| `woocommerce_default_customer_address` | Default customer location: `""`, `base`, `geolocation`, `geolocation_ajax` |
| `woocommerce_calc_taxes` | Enable taxes: `yes`/`no` |
| `woocommerce_currency` | Currency code (e.g., `USD`) |
| `woocommerce_currency_pos` | Currency position: `left`, `right`, `left_space`, `right_space` |
| `woocommerce_price_thousand_sep` | Thousands separator |
| `woocommerce_price_decimal_sep` | Decimal separator |
| `woocommerce_price_num_decimals` | Number of decimals |
| `woocommerce_shop_page_id` | Shop page ID |
| `woocommerce_enable_coupons` | Enable coupons: `yes`/`no` |
| `woocommerce_calc_discounts_sequentially` | Calculate discounts sequentially: `yes`/`no` |

**products:** Product display settings, inventory management, downloadable product settings, review settings, measurement units.

**email:**

| Setting ID | Description |
|------------|-------------|
| `woocommerce_email_from_name` | "From" name |
| `woocommerce_email_from_address` | "From" email address |
| `woocommerce_email_header_image` | Header image URL |
| `woocommerce_email_footer_text` | Footer text |
| `woocommerce_email_base_color` | Base color |
| `woocommerce_email_background_color` | Background color |
| `woocommerce_email_body_background_color` | Body background color |
| `woocommerce_email_text_color` | Text color |

### List All Setting Groups

```bash
curl -X GET https://example.com/wp-json/wc/v3/settings \
  -u consumer_key:consumer_secret
```

### List All Settings in a Group

```bash
curl -X GET https://example.com/wp-json/wc/v3/settings/general \
  -u consumer_key:consumer_secret
```

### Retrieve a Single Setting

```bash
curl -X GET https://example.com/wp-json/wc/v3/settings/general/woocommerce_currency \
  -u consumer_key:consumer_secret
```

### Update a Single Setting

```bash
curl -X PUT https://example.com/wp-json/wc/v3/settings/general/woocommerce_currency \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "value": "EUR"
  }'
```

### Update Store Address

```bash
curl -X PUT https://example.com/wp-json/wc/v3/settings/general/woocommerce_store_address \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "value": "123 Main St"
  }'
```

### Update Currency Position

```bash
curl -X PUT https://example.com/wp-json/wc/v3/settings/general/woocommerce_currency_pos \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "value": "left"
  }'
```

### Enable Tax Calculation

```bash
curl -X PUT https://example.com/wp-json/wc/v3/settings/general/woocommerce_calc_taxes \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "value": "yes"
  }'
```

### Update Email Settings

```bash
curl -X PUT https://example.com/wp-json/wc/v3/settings/email/woocommerce_email_from_name \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "value": "My Store"
  }'
```

### Batch Update Settings in a Group

```bash
curl -X POST https://example.com/wp-json/wc/v3/settings/general/batch \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "update": [
      {
        "id": "woocommerce_store_address",
        "value": "123 Main St"
      },
      {
        "id": "woocommerce_store_city",
        "value": "San Francisco"
      },
      {
        "id": "woocommerce_default_country",
        "value": "US:CA"
      },
      {
        "id": "woocommerce_store_postcode",
        "value": "94105"
      },
      {
        "id": "woocommerce_currency",
        "value": "USD"
      }
    ]
  }'
```

### Batch Update Settings Across Groups

```bash
curl -X POST https://example.com/wp-json/wc/v3/settings/batch \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "update": [
      {
        "group_id": "general",
        "id": "woocommerce_currency",
        "value": "EUR"
      },
      {
        "group_id": "email",
        "id": "woocommerce_email_from_name",
        "value": "My European Store"
      }
    ]
  }'
```

---

## Payment Gateways

### Endpoints

```
GET    /wc/v3/payment_gateways              - List all payment gateways
GET    /wc/v3/payment_gateways/{id}         - Retrieve a payment gateway
PUT    /wc/v3/payment_gateways/{id}         - Update a payment gateway
```

**Note:** No POST (create) or DELETE endpoints exist. Gateways are registered by plugins and cannot be created or deleted via the API.

### Properties

| Property | Type | Description |
|----------|------|-------------|
| `id` | string | Gateway ID. **Read-only.** |
| `title` | string | Gateway title (shown to customers). |
| `description` | string | Gateway description (shown to customers). |
| `order` | integer | Sort order. |
| `enabled` | boolean | Whether the gateway is enabled. |
| `method_title` | string | Gateway method title. **Read-only.** |
| `method_description` | string | Gateway method description. **Read-only.** |
| `method_supports` | array | Supported features (e.g., `products`, `refunds`). **Read-only.** |
| `settings` | object | Gateway settings. Each key has `.id`, `.label`, `.description`, `.type`, `.value`, `.default`, `.tip`, `.placeholder`. |

**Default Gateway IDs:**

| ID | Name | Description |
|----|------|-------------|
| `bacs` | Direct bank transfer | Manual bank transfer |
| `cheque` | Check payments | Manual check payment |
| `cod` | Cash on delivery | Pay upon delivery |
| `paypal` | PayPal Standard | PayPal redirect |

Third-party plugins add more (e.g., `stripe`, `ppcp-gateway`, `square`).

### List All Payment Gateways

```bash
curl -X GET https://example.com/wp-json/wc/v3/payment_gateways \
  -u consumer_key:consumer_secret
```

### Retrieve a Payment Gateway

```bash
curl -X GET https://example.com/wp-json/wc/v3/payment_gateways/bacs \
  -u consumer_key:consumer_secret
```

### Enable a Payment Gateway

```bash
curl -X PUT https://example.com/wp-json/wc/v3/payment_gateways/cod \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "enabled": true
  }'
```

### Disable a Payment Gateway

```bash
curl -X PUT https://example.com/wp-json/wc/v3/payment_gateways/cheque \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "enabled": false
  }'
```

### Update Gateway Title and Description

```bash
curl -X PUT https://example.com/wp-json/wc/v3/payment_gateways/bacs \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Direct Bank Transfer",
    "description": "Make payment directly to our bank account. Your order will ship after funds clear."
  }'
```

### Update Gateway Settings

```bash
curl -X PUT https://example.com/wp-json/wc/v3/payment_gateways/bacs \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "settings": {
      "title": "Wire Transfer",
      "instructions": "Please transfer to Account #12345 at First National Bank."
    }
  }'
```

### Reorder Payment Gateways

```bash
# Set gateway display order
curl -X PUT https://example.com/wp-json/wc/v3/payment_gateways/bacs \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{"order": 0}'

curl -X PUT https://example.com/wp-json/wc/v3/payment_gateways/cod \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{"order": 1}'

curl -X PUT https://example.com/wp-json/wc/v3/payment_gateways/paypal \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{"order": 2}'
```

---

## Webhooks

### Endpoints

```
GET    /wc/v3/webhooks          - List all webhooks
POST   /wc/v3/webhooks          - Create a webhook
GET    /wc/v3/webhooks/{id}     - Retrieve a webhook
PUT    /wc/v3/webhooks/{id}     - Update a webhook
DELETE /wc/v3/webhooks/{id}     - Delete a webhook
POST   /wc/v3/webhooks/batch    - Batch create/update/delete webhooks
```

### Properties

| Property | Type | Description |
|----------|------|-------------|
| `id` | integer | Unique identifier. **Read-only.** |
| `name` | string | Friendly name for the webhook. |
| `status` | string | Status: `active`, `paused`, `disabled`. |
| `topic` | string | Webhook topic (event trigger). **Required on create.** |
| `resource` | string | Webhook resource (derived from topic). **Read-only.** |
| `event` | string | Webhook event (derived from topic). **Read-only.** |
| `hooks` | array | WordPress action hooks attached. **Read-only.** |
| `delivery_url` | string | URL to receive webhook payloads. **Required on create. Read-only on update.** |
| `secret` | string | Secret key for payload signature verification. |
| `date_created` | string | Creation date (site timezone). **Read-only.** |
| `date_created_gmt` | string | Creation date (UTC). **Read-only.** |
| `date_modified` | string | Last modification date (site timezone). **Read-only.** |
| `date_modified_gmt` | string | Last modification date (UTC). **Read-only.** |

### Available Topics

| Topic | Description |
|-------|-------------|
| `order.created` | Triggered when an order is created |
| `order.updated` | Triggered when an order is updated |
| `order.deleted` | Triggered when an order is deleted |
| `order.restored` | Triggered when an order is restored from trash |
| `product.created` | Triggered when a product is created |
| `product.updated` | Triggered when a product is updated |
| `product.deleted` | Triggered when a product is deleted |
| `product.restored` | Triggered when a product is restored from trash |
| `customer.created` | Triggered when a customer is created |
| `customer.updated` | Triggered when a customer is updated |
| `customer.deleted` | Triggered when a customer is deleted |
| `coupon.created` | Triggered when a coupon is created |
| `coupon.updated` | Triggered when a coupon is updated |
| `coupon.deleted` | Triggered when a coupon is deleted |
| `coupon.restored` | Triggered when a coupon is restored from trash |
| `action.woocommerce_*` | Custom action-based webhooks (any WooCommerce action hook) |

### List Query Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `context` | string | `view` | Scope: `view` or `edit` |
| `page` | integer | `1` | Page number |
| `per_page` | integer | `10` | Results per page (max: 100) |
| `search` | string | | Search by webhook name |
| `after` | string | | Filter by date (ISO 8601) |
| `before` | string | | Filter by date (ISO 8601) |
| `exclude` | array | | Exclude specific IDs |
| `include` | array | | Include specific IDs |
| `offset` | integer | | Offset to skip results |
| `order` | string | `desc` | Sort order: `asc` or `desc` |
| `orderby` | string | `date` | Sort by: `date`, `id`, `title` |
| `status` | string | `all` | Filter by status: `all`, `active`, `paused`, `disabled` |

### List All Webhooks

```bash
curl -X GET https://example.com/wp-json/wc/v3/webhooks \
  -u consumer_key:consumer_secret
```

### List Active Webhooks

```bash
curl -X GET "https://example.com/wp-json/wc/v3/webhooks?status=active" \
  -u consumer_key:consumer_secret
```

### Create a Webhook

```bash
curl -X POST https://example.com/wp-json/wc/v3/webhooks \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Order Created Webhook",
    "topic": "order.created",
    "delivery_url": "https://myapp.example.com/webhooks/orders",
    "secret": "my-webhook-secret-123",
    "status": "active"
  }'
```

### Create a Webhook for Product Updates

```bash
curl -X POST https://example.com/wp-json/wc/v3/webhooks \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Product Updated",
    "topic": "product.updated",
    "delivery_url": "https://myapp.example.com/webhooks/products",
    "secret": "product-webhook-secret"
  }'
```

### Create a Custom Action Webhook

```bash
curl -X POST https://example.com/wp-json/wc/v3/webhooks \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Low Stock Alert",
    "topic": "action.woocommerce_low_stock",
    "delivery_url": "https://myapp.example.com/webhooks/stock",
    "secret": "stock-webhook-secret"
  }'
```

### Update a Webhook

```bash
curl -X PUT https://example.com/wp-json/wc/v3/webhooks/1 \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Order Created (Updated)",
    "status": "paused"
  }'
```

### Delete a Webhook

```bash
curl -X DELETE https://example.com/wp-json/wc/v3/webhooks/1 \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "force": true
  }'
```

### Batch Create/Update/Delete Webhooks

```bash
curl -X POST https://example.com/wp-json/wc/v3/webhooks/batch \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "create": [
      {
        "name": "Order Updated",
        "topic": "order.updated",
        "delivery_url": "https://myapp.example.com/webhooks/orders",
        "secret": "order-secret"
      },
      {
        "name": "Customer Created",
        "topic": "customer.created",
        "delivery_url": "https://myapp.example.com/webhooks/customers",
        "secret": "customer-secret"
      }
    ],
    "update": [
      {
        "id": 5,
        "status": "paused"
      }
    ],
    "delete": [3, 4]
  }'
```

---

## System Status

### Endpoints

```
GET    /wc/v3/system_status                   - Retrieve full system status
GET    /wc/v3/system_status/tools             - List all system tools
GET    /wc/v3/system_status/tools/{id}        - Retrieve a system tool
PUT    /wc/v3/system_status/tools/{id}        - Run a system tool
```

### System Status Properties (All Read-Only)

**environment:**

| Property | Description |
|----------|-------------|
| `home_url` | Site home URL |
| `site_url` | WordPress site URL |
| `store_id` | Unique store identifier |
| `version` | WooCommerce version |
| `wp_version` | WordPress version |
| `wp_multisite` | Whether multisite is enabled |
| `wp_memory_limit` | WordPress memory limit |
| `wp_debug_mode` | Whether WP_DEBUG is enabled |
| `wp_cron` | Whether WP-Cron is active |
| `language` | Site language code |
| `server_info` | Server software |
| `php_version` | PHP version |
| `php_post_max_size` | PHP max POST size |
| `php_max_execution_time` | PHP max execution time |
| `mysql_version` | MySQL/MariaDB version |
| `max_upload_size` | Maximum upload file size |

**database:**

| Property | Description |
|----------|-------------|
| `wc_database_version` | WooCommerce database version |
| `database_prefix` | Table prefix |
| `database_tables` | Status of all WooCommerce database tables |

**active_plugins:** Array of active plugins with name, version, author, URL.

**inactive_plugins:** Array of inactive plugins.

**dropins_mu_plugins:** Array of drop-in and must-use plugins.

**theme:**

| Property | Description |
|----------|-------------|
| `name` | Active theme name |
| `version` | Theme version |
| `is_child_theme` | Whether a child theme is active |
| `is_block_theme` | Whether a block theme is active |
| `has_woocommerce_support` | Whether theme declares WooCommerce support |
| `overrides` | WooCommerce template overrides in the theme |

**settings:**

| Property | Description |
|----------|-------------|
| `api_enabled` | Whether REST API is enabled |
| `force_ssl` | Whether SSL is forced on checkout |
| `currency` | Store currency |
| `HPOS_enabled` | Whether High-Performance Order Storage is enabled |
| `HPOS_sync_enabled` | Whether HPOS data sync is enabled |

**security:**

| Property | Description |
|----------|-------------|
| `secure_connection` | Whether connection is secure (HTTPS) |
| `hide_errors` | Whether PHP errors are hidden |

**pages:** Array of WooCommerce pages (shop, cart, checkout, etc.) with existence/status.

**post_type_counts:** Counts of WooCommerce-related post types.

**logging:** Logging system status.

### Retrieve Full System Status

```bash
curl -X GET https://example.com/wp-json/wc/v3/system_status \
  -u consumer_key:consumer_secret
```

### Retrieve System Status (Specific Section)

The response returns all sections. Parse the JSON response to extract specific sections:

```bash
# Get environment info
curl -s -X GET https://example.com/wp-json/wc/v3/system_status \
  -u consumer_key:consumer_secret | jq '.environment'

# Get active plugins
curl -s -X GET https://example.com/wp-json/wc/v3/system_status \
  -u consumer_key:consumer_secret | jq '.active_plugins'

# Get theme info
curl -s -X GET https://example.com/wp-json/wc/v3/system_status \
  -u consumer_key:consumer_secret | jq '.theme'

# Get database status
curl -s -X GET https://example.com/wp-json/wc/v3/system_status \
  -u consumer_key:consumer_secret | jq '.database'
```

### System Tools

**Tool Properties:**

| Property | Type | Description |
|----------|------|-------------|
| `id` | string | Tool identifier. **Read-only.** |
| `name` | string | Tool name. **Read-only.** |
| `action` | string | Action to perform when run. **Read-only.** |
| `description` | string | Tool description. **Read-only.** |
| `success` | boolean | Whether the tool ran successfully (in response). **Read-only.** |
| `message` | string | Result message (in response). **Read-only.** |

**Available System Tools:**

| Tool ID | Description |
|---------|-------------|
| `clear_transients` | Clear WooCommerce transients |
| `clear_expired_transients` | Clear expired transients |
| `delete_orphaned_variations` | Delete orphaned product variations |
| `recount_terms` | Recount product terms |
| `install_pages` | Install default WooCommerce pages (shop, cart, checkout, etc.) |
| `delete_taxes` | Delete all tax rates |
| `reset_tracking` | Reset usage tracking |
| `regenerate_thumbnails` | Regenerate shop thumbnails |
| `db_update_routine` | Run the database update routine |

### List All System Tools

```bash
curl -X GET https://example.com/wp-json/wc/v3/system_status/tools \
  -u consumer_key:consumer_secret
```

### Retrieve a System Tool

```bash
curl -X GET https://example.com/wp-json/wc/v3/system_status/tools/clear_transients \
  -u consumer_key:consumer_secret
```

### Run a System Tool

```bash
# Clear transients
curl -X PUT https://example.com/wp-json/wc/v3/system_status/tools/clear_transients \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{}'

# Install default pages
curl -X PUT https://example.com/wp-json/wc/v3/system_status/tools/install_pages \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{}'

# Delete all tax rates
curl -X PUT https://example.com/wp-json/wc/v3/system_status/tools/delete_taxes \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{}'

# Recount product terms
curl -X PUT https://example.com/wp-json/wc/v3/system_status/tools/recount_terms \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{}'

# Run database update
curl -X PUT https://example.com/wp-json/wc/v3/system_status/tools/db_update_routine \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{}'
```

---

## Reports

### Endpoints

```
GET    /wc/v3/reports                       - List all available reports
GET    /wc/v3/reports/sales                 - Retrieve sales report
GET    /wc/v3/reports/top_sellers           - Retrieve top sellers report
GET    /wc/v3/reports/coupons/totals        - Retrieve coupon totals
GET    /wc/v3/reports/customers/totals      - Retrieve customer totals
GET    /wc/v3/reports/orders/totals         - Retrieve order totals
GET    /wc/v3/reports/products/totals       - Retrieve product totals
GET    /wc/v3/reports/reviews/totals        - Retrieve review totals
```

### Sales Report Query Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `period` | string | Report period: `week`, `month`, `last_month`, `year` |
| `date_min` | string | Start date (format: `YYYY-MM-DD`) |
| `date_max` | string | End date (format: `YYYY-MM-DD`) |

### List Available Reports

```bash
curl -X GET https://example.com/wp-json/wc/v3/reports \
  -u consumer_key:consumer_secret
```

### Retrieve Sales Report

```bash
# Current month
curl -X GET "https://example.com/wp-json/wc/v3/reports/sales?period=month" \
  -u consumer_key:consumer_secret

# Custom date range
curl -X GET "https://example.com/wp-json/wc/v3/reports/sales?date_min=2025-01-01&date_max=2025-01-31" \
  -u consumer_key:consumer_secret

# Last month
curl -X GET "https://example.com/wp-json/wc/v3/reports/sales?period=last_month" \
  -u consumer_key:consumer_secret
```

### Retrieve Top Sellers Report

```bash
curl -X GET "https://example.com/wp-json/wc/v3/reports/top_sellers?period=month" \
  -u consumer_key:consumer_secret
```

### Retrieve Totals Reports

```bash
# Order totals (counts by status)
curl -X GET https://example.com/wp-json/wc/v3/reports/orders/totals \
  -u consumer_key:consumer_secret

# Customer totals
curl -X GET https://example.com/wp-json/wc/v3/reports/customers/totals \
  -u consumer_key:consumer_secret

# Product totals
curl -X GET https://example.com/wp-json/wc/v3/reports/products/totals \
  -u consumer_key:consumer_secret

# Coupon totals
curl -X GET https://example.com/wp-json/wc/v3/reports/coupons/totals \
  -u consumer_key:consumer_secret

# Review totals
curl -X GET https://example.com/wp-json/wc/v3/reports/reviews/totals \
  -u consumer_key:consumer_secret
```

---

## Data

### Endpoints

```
GET    /wc/v3/data                          - List all data endpoints
GET    /wc/v3/data/continents               - List all continents
GET    /wc/v3/data/continents/{code}        - Retrieve a continent
GET    /wc/v3/data/countries                - List all countries
GET    /wc/v3/data/countries/{code}         - Retrieve a country
GET    /wc/v3/data/currencies               - List all currencies
GET    /wc/v3/data/currencies/{code}        - Retrieve a currency
GET    /wc/v3/data/currencies/current       - Retrieve the store's current currency
```

### List Data Endpoints

```bash
curl -X GET https://example.com/wp-json/wc/v3/data \
  -u consumer_key:consumer_secret
```

### List Continents

```bash
curl -X GET https://example.com/wp-json/wc/v3/data/continents \
  -u consumer_key:consumer_secret
```

### Retrieve a Continent (with Countries and States)

```bash
curl -X GET https://example.com/wp-json/wc/v3/data/continents/NA \
  -u consumer_key:consumer_secret
```

### List Countries

```bash
curl -X GET https://example.com/wp-json/wc/v3/data/countries \
  -u consumer_key:consumer_secret
```

### Retrieve a Country (with States)

```bash
curl -X GET https://example.com/wp-json/wc/v3/data/countries/US \
  -u consumer_key:consumer_secret
```

### List Currencies

```bash
curl -X GET https://example.com/wp-json/wc/v3/data/currencies \
  -u consumer_key:consumer_secret
```

### Retrieve a Currency

```bash
curl -X GET https://example.com/wp-json/wc/v3/data/currencies/USD \
  -u consumer_key:consumer_secret
```

### Retrieve the Store's Current Currency

```bash
curl -X GET https://example.com/wp-json/wc/v3/data/currencies/current \
  -u consumer_key:consumer_secret
```
