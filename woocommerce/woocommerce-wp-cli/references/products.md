# WooCommerce WP-CLI: Products Reference

## Product CRUD — `wp wc product`

### List Products

```bash
wp wc product list --user=1
wp wc product list --user=1 --format=json
wp wc product list --user=1 --fields=id,name,price,stock_quantity
wp wc product list --user=1 --per_page=50 --page=2
wp wc product list --user=1 --status=publish
wp wc product list --user=1 --type=simple
wp wc product list --user=1 --category=15
wp wc product list --user=1 --sku=WIDGET-001
wp wc product list --user=1 --search="widget"
wp wc product list --user=1 --min_price=10 --max_price=50
wp wc product list --user=1 --stock_status=instock
wp wc product list --user=1 --on_sale=true
wp wc product list --user=1 --featured=true
wp wc product list --user=1 --orderby=date --order=desc
```

**List Filter Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--page` | integer | Page number (default: 1) |
| `--per_page` | integer | Results per page (default: 10, max: 100) |
| `--search` | string | Search by keyword |
| `--after` | ISO 8601 | Products created after date |
| `--before` | ISO 8601 | Products created before date |
| `--exclude` | array | Exclude specific IDs |
| `--include` | array | Include specific IDs only |
| `--offset` | integer | Skip first N results |
| `--order` | string | asc or desc (default: desc) |
| `--orderby` | string | date, id, include, title, slug, price, popularity, rating |
| `--slug` | string | Filter by slug |
| `--status` | string | publish, draft, pending, private, trash, any |
| `--type` | string | simple, grouped, external, variable |
| `--sku` | string | Filter by exact SKU |
| `--featured` | boolean | Filter featured products |
| `--category` | string | Category ID filter |
| `--tag` | string | Tag ID filter |
| `--shipping_class` | string | Shipping class ID filter |
| `--attribute` | string | Attribute slug filter |
| `--attribute_term` | string | Attribute term ID filter |
| `--tax_class` | string | Tax class filter |
| `--on_sale` | boolean | Filter products on sale |
| `--min_price` | string | Minimum price filter |
| `--max_price` | string | Maximum price filter |
| `--stock_status` | string | instock, outofstock, onbackorder |

### Get Product

```bash
wp wc product get 123 --user=1
wp wc product get 123 --user=1 --format=json
wp wc product get 123 --user=1 --fields=id,name,weight,dimensions
wp wc product get 123 --user=1 --field=weight
```

### Create Product

```bash
# Simple product - minimal
wp wc product create --name="Basic Widget" --type=simple --regular_price="19.99" --user=1

# Simple product - full physical attributes
wp wc product create \
  --name="Shipping Widget" \
  --type=simple \
  --status=publish \
  --regular_price="49.99" \
  --sale_price="39.99" \
  --sku="SW-001" \
  --weight="2.5" \
  --dimensions='{"length":"10","width":"8","height":"6"}' \
  --manage_stock=true \
  --stock_quantity=100 \
  --backorders="no" \
  --sold_individually=false \
  --shipping_class="standard" \
  --tax_status="taxable" \
  --tax_class="" \
  --categories='[{"id":15},{"id":22}]' \
  --tags='[{"id":5}]' \
  --description="Full product description here" \
  --short_description="Short summary" \
  --reviews_allowed=true \
  --purchase_note="Thank you for your purchase!" \
  --user=1

# Virtual product (no shipping)
wp wc product create \
  --name="Online Course" \
  --type=simple \
  --regular_price="99.99" \
  --virtual=true \
  --user=1

# Downloadable product
wp wc product create \
  --name="eBook" \
  --type=simple \
  --regular_price="14.99" \
  --virtual=true \
  --downloadable=true \
  --downloads='[{"name":"ebook-v1.pdf","file":"https://example.com/ebook.pdf"}]' \
  --download_limit=3 \
  --download_expiry=30 \
  --user=1

# External/affiliate product
wp wc product create \
  --name="Partner Product" \
  --type=external \
  --regular_price="29.99" \
  --external_url="https://partner.com/product" \
  --button_text="Buy on Partner Site" \
  --user=1

# Grouped product
wp wc product create \
  --name="Widget Bundle" \
  --type=grouped \
  --grouped_products='[10,11,12]' \
  --user=1

# Variable product (parent - create first, then add variations)
wp wc product create \
  --name="T-Shirt" \
  --type=variable \
  --description="Available in multiple sizes and colors" \
  --attributes='[{"name":"Size","options":["S","M","L","XL"],"visible":true,"variation":true},{"name":"Color","options":["Red","Blue","Green"],"visible":true,"variation":true}]' \
  --user=1

# Get just the ID
wp wc product create --name="Quick Product" --type=simple --regular_price="9.99" --user=1 --porcelain
```

**All Create/Update Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--name` | string | Product name |
| `--slug` | string | Product slug |
| `--type` | string | simple, grouped, external, variable |
| `--status` | string | publish, draft, pending, private |
| `--featured` | boolean | Featured product (default: false) |
| `--catalog_visibility` | string | visible, catalog, search, hidden |
| `--description` | string | Full description |
| `--short_description` | string | Short description |
| `--sku` | string | Stock keeping unit |
| `--regular_price` | string | Regular price |
| `--sale_price` | string | Sale price |
| `--date_on_sale_from` | ISO 8601 | Sale start date |
| `--date_on_sale_to` | ISO 8601 | Sale end date |
| `--virtual` | boolean | Virtual product (default: false) |
| `--downloadable` | boolean | Downloadable product (default: false) |
| `--downloads` | JSON array | Downloadable files |
| `--download_limit` | integer | Download limit (-1 = unlimited) |
| `--download_expiry` | integer | Days until download expires (-1 = never) |
| `--external_url` | string | External product URL |
| `--button_text` | string | External product button text |
| `--tax_status` | string | taxable, shipping, none |
| `--tax_class` | string | Tax class slug |
| `--manage_stock` | boolean | Enable stock management (default: false) |
| `--stock_quantity` | integer | Stock quantity |
| `--in_stock` | boolean | In stock flag |
| `--stock_status` | string | instock, outofstock, onbackorder |
| `--backorders` | string | no, notify, yes |
| `--sold_individually` | boolean | One per order (default: false) |
| `--weight` | string | Weight (in store's weight unit) |
| `--dimensions` | JSON object | `{"length":"","width":"","height":""}` |
| `--shipping_class` | string | Shipping class slug |
| `--reviews_allowed` | boolean | Allow reviews (default: true) |
| `--upsell_ids` | JSON array | Up-sell product IDs |
| `--cross_sell_ids` | JSON array | Cross-sell product IDs |
| `--parent_id` | integer | Parent product ID |
| `--purchase_note` | string | Post-purchase customer note |
| `--categories` | JSON array | `[{"id":15}]` |
| `--tags` | JSON array | `[{"id":5}]` |
| `--images` | JSON array | `[{"src":"https://...","alt":"Alt text"}]` |
| `--attributes` | JSON array | Product attributes |
| `--default_attributes` | JSON array | Default variation attributes |
| `--grouped_products` | JSON array | Product IDs for grouped type |
| `--menu_order` | integer | Menu order position |
| `--meta_data` | JSON array | Custom meta `[{"key":"k","value":"v"}]` |

### Update Product

```bash
# Update price
wp wc product update 123 --regular_price="59.99" --user=1

# Update weight and dimensions
wp wc product update 123 --weight="3.2" --dimensions='{"length":"15","width":"10","height":"8"}' --user=1

# Put on sale
wp wc product update 123 --sale_price="39.99" --date_on_sale_from="2026-03-01" --date_on_sale_to="2026-03-31" --user=1

# Update stock
wp wc product update 123 --stock_quantity=50 --user=1

# Change status
wp wc product update 123 --status=draft --user=1

# Update categories
wp wc product update 123 --categories='[{"id":15},{"id":22}]' --user=1

# Update shipping class
wp wc product update 123 --shipping_class="heavy-items" --user=1
```

### Delete Product

```bash
wp wc product delete 123 --user=1             # Trash
wp wc product delete 123 --force=true --user=1 # Permanent delete
```

---

## Product Variations — `wp wc product_variation`

### List Variations

```bash
wp wc product_variation list 123 --user=1
wp wc product_variation list 123 --user=1 --format=json
```

### Create Variation

```bash
wp wc product_variation create 123 \
  --regular_price="24.99" \
  --sku="TSHIRT-RED-M" \
  --weight="0.3" \
  --dimensions='{"length":"30","width":"20","height":"2"}' \
  --manage_stock=true \
  --stock_quantity=50 \
  --attributes='[{"id":1,"option":"Red"},{"id":2,"option":"M"}]' \
  --user=1
```

**Variation Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--description` | string | Variation description |
| `--sku` | string | SKU |
| `--regular_price` | string | Regular price |
| `--sale_price` | string | Sale price |
| `--status` | string | publish, private |
| `--virtual` | boolean | Virtual variation |
| `--downloadable` | boolean | Downloadable variation |
| `--downloads` | JSON array | Downloadable files |
| `--download_limit` | integer | Download limit |
| `--download_expiry` | integer | Download expiry days |
| `--tax_status` | string | taxable, shipping, none |
| `--tax_class` | string | Tax class |
| `--manage_stock` | boolean | Stock managed |
| `--stock_quantity` | integer | Stock amount |
| `--in_stock` | boolean | In stock |
| `--backorders` | string | no, notify, yes |
| `--weight` | string | Weight |
| `--dimensions` | JSON object | Length, width, height |
| `--shipping_class` | string | Shipping class slug |
| `--image` | JSON object | `{"src":"url","alt":"text"}` |
| `--attributes` | JSON array | `[{"id":1,"option":"Red"}]` |
| `--menu_order` | integer | Order position |
| `--meta_data` | JSON array | Custom meta |

### Get Variation

```bash
wp wc product_variation get 123 456 --user=1
wp wc product_variation get 123 456 --user=1 --format=json
wp wc product_variation get 123 456 --user=1 --fields=id,sku,regular_price,stock_quantity
```

### Update Variation

```bash
wp wc product_variation update 123 456 --regular_price="29.99" --stock_quantity=25 --user=1
```

### Delete Variation

```bash
wp wc product_variation delete 123 456 --force=true --user=1
```

---

## Product Attributes — `wp wc product_attribute`

### List Attributes

```bash
wp wc product_attribute list --user=1
```

### Create Attribute

```bash
wp wc product_attribute create \
  --name="Color" \
  --slug="color" \
  --type="select" \
  --order_by="menu_order" \
  --has_archives=true \
  --user=1
```

**Attribute Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--name` | string | Attribute name (required) |
| `--slug` | string | Attribute slug |
| `--type` | string | select (default) |
| `--order_by` | string | menu_order, name, name_num, id |
| `--has_archives` | boolean | Enable archives (default: false) |

### Get, Update, Delete Attribute

```bash
wp wc product_attribute get 1 --user=1
wp wc product_attribute update 1 --name="Colour" --user=1
wp wc product_attribute delete 1 --force=true --user=1
```

---

## Attribute Terms — `wp wc product_attribute_term`

### List Terms

```bash
wp wc product_attribute_term list 1 --user=1
```

### Create Term

```bash
wp wc product_attribute_term create 1 --name="Red" --slug="red" --user=1
wp wc product_attribute_term create 1 --name="Blue" --slug="blue" --menu_order=2 --user=1
```

**Term Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--name` | string | Term name (required) |
| `--slug` | string | Term slug |
| `--description` | string | Term description |
| `--menu_order` | integer | Sort order |

### Get, Update, Delete Term

```bash
wp wc product_attribute_term get 1 5 --user=1
wp wc product_attribute_term update 1 5 --name="Crimson" --user=1
wp wc product_attribute_term delete 1 5 --force=true --user=1
```

---

## Product Categories — `wp wc product_cat`

### List Categories

```bash
wp wc product_cat list --user=1
wp wc product_cat list --user=1 --parent=0     # Top-level only
wp wc product_cat list --user=1 --hide_empty=true
```

### Create Category

```bash
wp wc product_cat create --name="Electronics" --user=1
wp wc product_cat create --name="Phones" --parent=15 --user=1
wp wc product_cat create \
  --name="Laptops" \
  --slug="laptops" \
  --parent=15 \
  --description="All laptop computers" \
  --display="default" \
  --image='{"src":"https://example.com/laptops.jpg"}' \
  --menu_order=1 \
  --user=1
```

**Category Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--name` | string | Category name (required) |
| `--slug` | string | Category slug |
| `--parent` | integer | Parent category ID |
| `--description` | string | Description |
| `--display` | string | default, products, subcategories, both |
| `--image` | JSON object | `{"src":"url","alt":"text"}` |
| `--menu_order` | integer | Sort order |

### Get, Update, Delete Category

```bash
wp wc product_cat get 15 --user=1
wp wc product_cat update 15 --name="Consumer Electronics" --user=1
wp wc product_cat delete 15 --force=true --user=1
```

---

## Product Tags — `wp wc product_tag`

### List, Create, Get, Update, Delete

```bash
wp wc product_tag list --user=1
wp wc product_tag create --name="Summer Collection" --slug="summer" --user=1
wp wc product_tag get 5 --user=1
wp wc product_tag update 5 --name="Summer 2026" --user=1
wp wc product_tag delete 5 --force=true --user=1
```

**Tag Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--name` | string | Tag name (required) |
| `--slug` | string | Tag slug |
| `--description` | string | Description |

---

## Shipping Classes — `wp wc product_shipping_class`

### List, Create, Get, Update, Delete

```bash
wp wc product_shipping_class list --user=1
wp wc product_shipping_class create --name="Heavy Items" --slug="heavy" --description="Items over 50 lbs" --user=1
wp wc product_shipping_class get 3 --user=1
wp wc product_shipping_class update 3 --name="Oversized Items" --user=1
wp wc product_shipping_class delete 3 --force=true --user=1
```

**Shipping Class Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--name` | string | Class name (required) |
| `--slug` | string | Class slug |
| `--description` | string | Description |

---

## Product Reviews — `wp wc product_review`

### List Reviews

```bash
wp wc product_review list --user=1
wp wc product_review list --user=1 --product=123
wp wc product_review list --user=1 --status=approved
```

### Create Review

```bash
wp wc product_review create \
  --product_id=123 \
  --review="Great product!" \
  --reviewer="John Doe" \
  --reviewer_email="john@example.com" \
  --rating=5 \
  --user=1
```

**Review Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--product_id` | integer | Product ID (required) |
| `--status` | string | approved, hold, spam, unspam, trash, untrash |
| `--reviewer` | string | Reviewer name (required) |
| `--reviewer_email` | string | Reviewer email (required) |
| `--review` | string | Review content (required) |
| `--rating` | integer | Rating 0-5 |

### Get, Update, Delete Review

```bash
wp wc product_review get 42 --user=1
wp wc product_review update 42 --status=approved --user=1
wp wc product_review delete 42 --force=true --user=1
```

---

## Product Brands — `wp wc product_brand`

Available since WooCommerce 9.4. Similar to product categories but for brand taxonomy.

### List, Create, Get, Update, Delete

```bash
wp wc product_brand list --user=1
wp wc product_brand list --user=1 --per_page=50
wp wc product_brand create --name="Nike" --slug="nike" --user=1
wp wc product_brand create --name="Adidas" --slug="adidas" --description="Adidas brand" --user=1
wp wc product_brand get 10 --user=1
wp wc product_brand update 10 --name="Nike Inc." --user=1
wp wc product_brand delete 10 --force=true --user=1
```

**Brand Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--name` | string | Brand name (required) |
| `--slug` | string | Brand slug |
| `--parent` | integer | Parent brand ID |
| `--description` | string | Description |
| `--image` | JSON object | `{"src":"url","alt":"text"}` |
| `--menu_order` | integer | Sort order |

---

### Product Custom Fields (via meta_data)

WooCommerce does not have a dedicated custom field command. Custom fields are managed via the `--meta_data` parameter on product create/update:

```bash
wp wc product update 123 --meta_data='[{"key":"custom_field","value":"my_value"}]' --user=1
wp wc product create --name="Product" --meta_data='[{"key":"_custom_key","value":"data"}]' --user=1
```

---

## Product Field Reference (Complete Schema)

### Basic Info
- `id` (readonly) — Unique identifier
- `name` — Product name
- `slug` — URL slug
- `permalink` (readonly) — Product URL
- `type` — simple, variable, grouped, external
- `status` — publish, draft, pending, private, trash
- `description` — Full HTML description
- `short_description` — Short HTML description

### Pricing
- `price` (readonly) — Current active price
- `regular_price` — Regular price (string)
- `sale_price` — Sale price (string)
- `date_on_sale_from` / `date_on_sale_to` — Sale date range (ISO 8601)
- `price_html` (readonly) — Formatted price HTML
- `on_sale` (readonly) — Boolean

### Physical Attributes (Shipping)
- `weight` — Weight as string (unit from WC settings: kg, lbs, etc.)
- `dimensions.length` — Length as string
- `dimensions.width` — Width as string
- `dimensions.height` — Height as string
- `shipping_class` — Shipping class slug
- `shipping_class_id` (readonly) — Shipping class ID
- `shipping_required` (readonly) — Needs shipping boolean
- `shipping_taxable` (readonly) — Taxable shipping boolean
- `virtual` — No shipping needed (default: false)

### Stock Management
- `manage_stock` — Enable stock tracking (default: false)
- `stock_quantity` — Current stock level
- `stock_status` — instock, outofstock, onbackorder
- `in_stock` — Boolean flag
- `backorders` — no, notify, yes
- `backorders_allowed` (readonly)
- `backordered` (readonly)
- `sold_individually` — One per order (default: false)

### Tax
- `tax_status` — taxable, shipping, none
- `tax_class` — Tax class slug (empty = standard)

### Catalog
- `featured` — Featured product (default: false)
- `catalog_visibility` — visible, catalog, search, hidden
- `sku` — Stock keeping unit
- `reviews_allowed` — Allow reviews (default: true)
- `average_rating` (readonly) — Average star rating
- `rating_count` (readonly) — Number of ratings
- `total_sales` (readonly) — Total sales count
- `purchasable` (readonly) — Can be purchased

### Relations
- `parent_id` — Parent product ID
- `upsell_ids` — Array of up-sell IDs
- `cross_sell_ids` — Array of cross-sell IDs
- `grouped_products` — Array of IDs (grouped type)
- `variations` (readonly) — Array of variation IDs
- `related_ids` (readonly) — Related product IDs

### Downloads
- `downloadable` — Is downloadable (default: false)
- `downloads` — Array: `[{"name":"","file":"url"}]`
- `download_limit` — Max downloads (-1 = unlimited)
- `download_expiry` — Days until expiry (-1 = never)

### External
- `external_url` — Product URL (external type only)
- `button_text` — Button text (external type only)

### Meta
- `purchase_note` — Post-purchase note
- `menu_order` — Sort position
- `meta_data` — Custom meta: `[{"key":"k","value":"v"}]`
- `categories` — `[{"id":15}]`
- `tags` — `[{"id":5}]`
- `images` — `[{"src":"url","alt":"text"}]`
- `attributes` — `[{"name":"Color","options":["Red","Blue"],"visible":true,"variation":true}]`
- `default_attributes` — `[{"name":"Color","option":"Red"}]`

### Dates (all readonly)
- `date_created` / `date_created_gmt`
- `date_modified` / `date_modified_gmt`
