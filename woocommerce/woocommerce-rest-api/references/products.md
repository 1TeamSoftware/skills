# WooCommerce REST API v3 - Products Reference

## Products

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/wc/v3/products` | List products |
| POST | `/wc/v3/products` | Create product |
| GET | `/wc/v3/products/{id}` | Get product |
| PUT | `/wc/v3/products/{id}` | Update product |
| DELETE | `/wc/v3/products/{id}` | Delete product |
| POST | `/wc/v3/products/{id}/duplicate` | Duplicate product |
| POST | `/wc/v3/products/batch` | Batch create/update/delete |

### Product Properties

Use these properties when creating, updating, or reading products. Properties marked `[RO]` are read-only and returned in responses only.

| Property | Type | Notes |
|----------|------|-------|
| `id` | integer | [RO] Unique identifier |
| `name` | string | Product name |
| `slug` | string | Product slug |
| `permalink` | string | [RO] Product URL |
| `date_created` | date-time | Created date, site timezone |
| `date_created_gmt` | date-time | Created date, GMT |
| `date_modified` | date-time | [RO] Modified date, site timezone |
| `date_modified_gmt` | date-time | [RO] Modified date, GMT |
| `type` | string | Enum: `simple`, `grouped`, `external`, `variable` |
| `status` | string | Enum: `draft`, `pending`, `private`, `publish`, `future`, `auto-draft`, `trash` |
| `featured` | boolean | Featured product |
| `catalog_visibility` | string | Enum: `visible`, `catalog`, `search`, `hidden` |
| `description` | string | Product description (HTML allowed) |
| `short_description` | string | Product short description (HTML allowed) |
| `sku` | string | Stock Keeping Unit |
| `global_unique_id` | string | GTIN, UPC, EAN or ISBN |
| `price` | string | [RO] Current product price |
| `regular_price` | string | Product regular price |
| `sale_price` | string | Product sale price |
| `date_on_sale_from` | date-time | Sale start date, site timezone |
| `date_on_sale_from_gmt` | date-time | Sale start date, GMT |
| `date_on_sale_to` | date-time | Sale end date, site timezone |
| `date_on_sale_to_gmt` | date-time | Sale end date, GMT |
| `price_html` | string | [RO] Price formatted in HTML |
| `on_sale` | boolean | [RO] Whether product is on sale |
| `purchasable` | boolean | [RO] Whether product can be purchased |
| `total_sales` | integer | [RO] Total number of sales |
| `virtual` | boolean | Whether product is virtual (no shipping) |
| `downloadable` | boolean | Whether product is downloadable |
| `downloads` | array | List of downloadable files (see below) |
| `download_limit` | integer | Download limit per order (-1 for unlimited) |
| `download_expiry` | integer | Days until download link expires (-1 for never) |
| `external_url` | string | External product URL (external type only) |
| `button_text` | string | Buy button text (external type only) |
| `tax_status` | string | Enum: `taxable`, `shipping`, `none` |
| `tax_class` | string | Tax class slug |
| `manage_stock` | boolean | Enable stock management at product level |
| `stock_quantity` | integer | Stock quantity (when manage_stock is true) |
| `stock_status` | string | Enum: `instock`, `outofstock`, `onbackorder` |
| `backorders` | string | Enum: `no`, `notify`, `yes` |
| `backorders_allowed` | boolean | [RO] Whether backorders are allowed |
| `backordered` | boolean | [RO] Whether product is on backorder |
| `low_stock_amount` | integer\|null | Low stock notification threshold |
| `sold_individually` | boolean | Limit to one per order |
| `weight` | string | Product weight (in store weight unit) |
| `dimensions` | object | Product dimensions (see below) |
| `shipping_required` | boolean | [RO] Whether product requires shipping |
| `shipping_taxable` | boolean | [RO] Whether shipping is taxable |
| `shipping_class` | string | Shipping class slug |
| `shipping_class_id` | string | [RO] Shipping class ID |
| `reviews_allowed` | boolean | Allow customer reviews |
| `post_password` | string | Post password for restricted access |
| `average_rating` | string | [RO] Average customer rating |
| `rating_count` | integer | [RO] Number of ratings/reviews |
| `related_ids` | array | [RO] List of related product IDs |
| `upsell_ids` | array | List of upsell product IDs |
| `cross_sell_ids` | array | List of cross-sell product IDs |
| `parent_id` | integer | Parent product ID (for grouped children) |
| `purchase_note` | string | Note shown to customer after purchase |
| `categories` | array | Product categories (see below) |
| `brands` | array | Product brands (see below) |
| `tags` | array | Product tags (see below) |
| `images` | array | Product images (see below) |
| `has_options` | boolean | [RO] Whether product requires configuration before buying |
| `attributes` | array | Product attributes (see below) |
| `default_attributes` | array | Default variation attributes (see below) |
| `variations` | array | [RO] List of variation IDs |
| `grouped_products` | array | [RO] List of grouped product IDs |
| `menu_order` | integer | Menu order for sorting |
| `meta_data` | array | Custom meta data (see below) |

#### Nested Object: downloads[]

| Property | Type | Notes |
|----------|------|-------|
| `id` | string | File ID |
| `name` | string | File name |
| `file` | string | File URL |

#### Nested Object: dimensions

| Property | Type | Notes |
|----------|------|-------|
| `length` | string | Product length (in store dimension unit) |
| `width` | string | Product width |
| `height` | string | Product height |

#### Nested Object: categories[], brands[], tags[]

| Property | Type | Notes |
|----------|------|-------|
| `id` | integer | Term ID (required when assigning) |
| `name` | string | [RO] Term name |
| `slug` | string | [RO] Term slug |

#### Nested Object: images[]

| Property | Type | Notes |
|----------|------|-------|
| `id` | integer | Image attachment ID |
| `src` | string | Image URL (use to upload by URL when creating) |
| `name` | string | Image name |
| `alt` | string | Image alt text |
| `date_created` | date-time | [RO] Upload date |
| `date_modified` | date-time | [RO] Last modified date |

#### Nested Object: attributes[]

| Property | Type | Notes |
|----------|------|-------|
| `id` | integer | Attribute ID (0 for custom product attribute) |
| `name` | string | Attribute name |
| `position` | integer | Attribute position/order |
| `visible` | boolean | Show on product page |
| `variation` | boolean | Use for variations |
| `options` | array | List of available term names/values |

#### Nested Object: default_attributes[]

| Property | Type | Notes |
|----------|------|-------|
| `id` | integer | Attribute ID |
| `name` | string | Attribute name |
| `option` | string | Selected default term/value |

#### Nested Object: meta_data[]

| Property | Type | Notes |
|----------|------|-------|
| `id` | integer | [RO] Meta ID |
| `key` | string | Meta key |
| `value` | mixed | Meta value |

### List Query Parameters

Use these parameters when listing products via `GET /wc/v3/products`.

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `context` | string | `view` | Scope: `view` or `edit` |
| `page` | integer | `1` | Current page |
| `per_page` | integer | `10` | Items per page (max 100) |
| `search` | string | | Search term |
| `after` | string | | Limit to products created after date (ISO8601) |
| `before` | string | | Limit to products created before date (ISO8601) |
| `modified_after` | string | | Limit to products modified after date (ISO8601) |
| `modified_before` | string | | Limit to products modified before date (ISO8601) |
| `dates_are_gmt` | boolean | `false` | Treat date params as GMT |
| `exclude` | array | | Exclude specific product IDs |
| `include` | array | | Limit to specific product IDs |
| `offset` | integer | | Offset result set by number |
| `order` | string | `desc` | Sort order: `asc` or `desc` |
| `orderby` | string | `date` | Sort by: `date`, `id`, `include`, `title`, `slug`, `modified`, `popularity`, `rating`, `price`, `sales`, `menu_order`, `random` |
| `parent` | array | | Limit to children of specific parent IDs |
| `parent_exclude` | array | | Exclude children of specific parent IDs |
| `brand` | array | | Limit to specific brand IDs |
| `slug` | string | | Limit to specific slug |
| `status` | string | `any` | Enum: `any`, `future`, `trash`, `draft`, `pending`, `private`, `publish` |
| `type` | string | | Enum: `simple`, `grouped`, `external`, `variable` |
| `sku` | string | | Limit to specific SKU |
| `featured` | boolean | | Limit to featured products |
| `category` | string | | Limit to specific category ID |
| `tag` | string | | Limit to specific tag ID |
| `shipping_class` | string | | Limit to specific shipping class ID |
| `attribute` | string | | Limit to specific attribute ID |
| `attribute_term` | string | | Limit to specific attribute term ID |
| `on_sale` | boolean | | Limit to products on sale |
| `min_price` | string | | Minimum price filter |
| `max_price` | string | | Maximum price filter |
| `include_meta` | array | | Limit meta_data to specific keys |
| `exclude_meta` | array | | Exclude specific meta_data keys |
| `stock_status` | string | | Enum: `instock`, `outofstock`, `onbackorder` |
| `search_sku` | string | | Search by SKU |
| `search_name_or_sku` | string | | Search by name or SKU |
| `search_fields` | array | | Fields to search in |
| `include_status` | array | | Include products with specific statuses |
| `exclude_status` | array | | Exclude products with specific statuses |
| `include_types` | array | | Include products of specific types |
| `exclude_types` | array | | Exclude products of specific types |
| `downloadable` | boolean | | Limit to downloadable products |
| `virtual` | boolean | | Limit to virtual products |

### Curl Examples

#### List Products with Filters

Retrieve published simple products in a specific category, sorted by price ascending, 25 per page.

```bash
curl -X GET "https://example.com/wp-json/wc/v3/products?status=publish&type=simple&category=15&orderby=price&order=asc&per_page=25" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json"
```

Retrieve products on sale with stock status filtering.

```bash
curl -X GET "https://example.com/wp-json/wc/v3/products?on_sale=true&stock_status=instock&per_page=50" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json"
```

Search products by SKU.

```bash
curl -X GET "https://example.com/wp-json/wc/v3/products?search_sku=ABC-123" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json"
```

#### Create a Simple Product

Create a simple physical product with all common attributes.

```bash
curl -X POST https://example.com/wp-json/wc/v3/products \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Premium Cotton T-Shirt",
    "type": "simple",
    "status": "publish",
    "featured": false,
    "catalog_visibility": "visible",
    "description": "<p>High-quality cotton t-shirt with a comfortable fit.</p>",
    "short_description": "<p>Premium cotton t-shirt.</p>",
    "sku": "TSHIRT-BLU-M",
    "global_unique_id": "0123456789012",
    "regular_price": "29.99",
    "sale_price": "24.99",
    "date_on_sale_from": "2025-01-01T00:00:00",
    "date_on_sale_to": "2025-01-31T23:59:59",
    "tax_status": "taxable",
    "tax_class": "",
    "manage_stock": true,
    "stock_quantity": 150,
    "stock_status": "instock",
    "backorders": "no",
    "low_stock_amount": 10,
    "sold_individually": false,
    "weight": "0.3",
    "dimensions": {
      "length": "30",
      "width": "25",
      "height": "2"
    },
    "shipping_class": "standard",
    "reviews_allowed": true,
    "purchase_note": "Thank you for your purchase!",
    "categories": [
      {"id": 15}
    ],
    "tags": [
      {"id": 10}
    ],
    "images": [
      {
        "src": "https://example.com/images/tshirt-blue-front.jpg",
        "name": "Front view",
        "alt": "Blue cotton t-shirt front view"
      },
      {
        "src": "https://example.com/images/tshirt-blue-back.jpg",
        "name": "Back view",
        "alt": "Blue cotton t-shirt back view"
      }
    ],
    "attributes": [
      {
        "id": 0,
        "name": "Material",
        "position": 0,
        "visible": true,
        "variation": false,
        "options": ["100% Cotton"]
      }
    ],
    "meta_data": [
      {
        "key": "_custom_field",
        "value": "custom_value"
      }
    ]
  }'
```

#### Create a Variable Product with Attributes

Create a variable product with color and size attributes, then create variations separately.

Step 1: Create the variable product with attributes marked for variation.

```bash
curl -X POST https://example.com/wp-json/wc/v3/products \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Classic Hoodie",
    "type": "variable",
    "status": "publish",
    "description": "<p>Warm and comfortable hoodie available in multiple sizes and colors.</p>",
    "short_description": "<p>Classic hoodie.</p>",
    "categories": [
      {"id": 15}
    ],
    "images": [
      {
        "src": "https://example.com/images/hoodie-main.jpg",
        "alt": "Classic hoodie"
      }
    ],
    "attributes": [
      {
        "id": 1,
        "name": "Color",
        "position": 0,
        "visible": true,
        "variation": true,
        "options": ["Red", "Blue", "Black"]
      },
      {
        "id": 2,
        "name": "Size",
        "position": 1,
        "visible": true,
        "variation": true,
        "options": ["S", "M", "L", "XL"]
      }
    ],
    "default_attributes": [
      {
        "id": 1,
        "name": "Color",
        "option": "Blue"
      },
      {
        "id": 2,
        "name": "Size",
        "option": "M"
      }
    ]
  }'
```

Step 2: Create individual variations (see Product Variations section below).

#### Update a Product

Update the price, stock, and description of an existing product.

```bash
curl -X PUT https://example.com/wp-json/wc/v3/products/123 \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "regular_price": "34.99",
    "sale_price": "29.99",
    "stock_quantity": 200,
    "short_description": "<p>Updated short description.</p>",
    "categories": [
      {"id": 15},
      {"id": 22}
    ]
  }'
```

#### Delete a Product

Delete a product permanently (use `force=true` to bypass trash).

```bash
curl -X DELETE "https://example.com/wp-json/wc/v3/products/123?force=true" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json"
```

Move a product to trash (omit `force` or set to `false`).

```bash
curl -X DELETE "https://example.com/wp-json/wc/v3/products/123" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json"
```

#### Duplicate a Product

Create a copy of an existing product.

```bash
curl -X POST https://example.com/wp-json/wc/v3/products/123/duplicate \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json"
```

#### Batch Operations

Create, update, and delete products in a single request.

```bash
curl -X POST https://example.com/wp-json/wc/v3/products/batch \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "create": [
      {
        "name": "New Product A",
        "type": "simple",
        "regular_price": "19.99",
        "sku": "PROD-A",
        "status": "publish"
      },
      {
        "name": "New Product B",
        "type": "simple",
        "regular_price": "39.99",
        "sku": "PROD-B",
        "status": "draft"
      }
    ],
    "update": [
      {
        "id": 456,
        "regular_price": "24.99",
        "stock_quantity": 50
      }
    ],
    "delete": [
      789
    ]
  }'
```

---

## Product Variations

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/wc/v3/products/{product_id}/variations` | List variations |
| POST | `/wc/v3/products/{product_id}/variations` | Create variation |
| GET | `/wc/v3/products/{product_id}/variations/{id}` | Get variation |
| PUT | `/wc/v3/products/{product_id}/variations/{id}` | Update variation |
| DELETE | `/wc/v3/products/{product_id}/variations/{id}` | Delete variation |
| POST | `/wc/v3/products/{product_id}/variations/batch` | Batch create/update/delete |
| POST | `/wc/v3/products/{product_id}/variations/generate` | Generate variations from attributes |

### Variation Properties

| Property | Type | Notes |
|----------|------|-------|
| `id` | integer | [RO] Unique identifier |
| `type` | string | [RO] Variation type |
| `date_created` | date-time | [RO] Created date, site timezone |
| `date_created_gmt` | date-time | [RO] Created date, GMT |
| `date_modified` | date-time | [RO] Modified date, site timezone |
| `date_modified_gmt` | date-time | [RO] Modified date, GMT |
| `description` | string | Variation description |
| `permalink` | string | [RO] Variation URL |
| `sku` | string | Stock Keeping Unit |
| `global_unique_id` | string | GTIN, UPC, EAN or ISBN |
| `price` | string | [RO] Current variation price |
| `regular_price` | string | Variation regular price |
| `sale_price` | string | Variation sale price |
| `date_on_sale_from` | date-time | Sale start date, site timezone |
| `date_on_sale_from_gmt` | date-time | Sale start date, GMT |
| `date_on_sale_to` | date-time | Sale end date, site timezone |
| `date_on_sale_to_gmt` | date-time | Sale end date, GMT |
| `on_sale` | boolean | [RO] Whether variation is on sale |
| `status` | string | Enum: `draft`, `pending`, `private`, `publish` |
| `purchasable` | boolean | [RO] Whether variation can be purchased |
| `virtual` | boolean | Whether variation is virtual |
| `downloadable` | boolean | Whether variation is downloadable |
| `downloads` | array | Downloadable files: `[].id`, `[].name`, `[].file` |
| `download_limit` | integer | Download limit (-1 for unlimited) |
| `download_expiry` | integer | Days until expiry (-1 for never) |
| `tax_status` | string | Enum: `taxable`, `shipping`, `none` |
| `tax_class` | string | Tax class slug |
| `manage_stock` | boolean\|string | Enable stock management (boolean or `"parent"`) |
| `stock_quantity` | integer | Stock quantity |
| `stock_status` | string | Enum: `instock`, `outofstock`, `onbackorder` |
| `backorders` | string | Enum: `no`, `notify`, `yes` |
| `low_stock_amount` | integer\|null | Low stock threshold |
| `weight` | string | Variation weight |
| `dimensions` | object | `length`, `width`, `height` (strings) |
| `shipping_class` | string | Shipping class slug |
| `shipping_class_id` | string | [RO] Shipping class ID |
| `image` | object | Single image: `id`, `src`, `name`, `alt` |
| `attributes` | array | Variation attributes: `[].id`, `[].name`, `[].option` |
| `menu_order` | integer | Menu order for sorting |
| `meta_data` | array | Custom meta data: `[].id`, `[].key`, `[].value` |

### Variation List Query Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `context` | string | `view` | Scope: `view` or `edit` |
| `page` | integer | `1` | Current page |
| `per_page` | integer | `10` | Items per page (max 100) |
| `search` | string | | Search term |
| `after` | string | | Created after date (ISO8601) |
| `before` | string | | Created before date (ISO8601) |
| `exclude` | array | | Exclude specific IDs |
| `include` | array | | Limit to specific IDs |
| `offset` | integer | | Offset result set |
| `order` | string | `desc` | Sort order: `asc` or `desc` |
| `orderby` | string | `date` | Sort by: `date`, `id`, `include`, `title`, `slug`, `menu_order` |
| `parent` | array | | Limit to children of specific parent IDs |
| `parent_exclude` | array | | Exclude children of specific parent IDs |
| `slug` | string | | Limit to specific slug |
| `status` | string | `any` | Status filter |
| `sku` | string | | Filter by SKU |
| `on_sale` | boolean | | Filter by sale status |
| `min_price` | string | | Minimum price |
| `max_price` | string | | Maximum price |
| `stock_status` | string | | Enum: `instock`, `outofstock`, `onbackorder` |
| `include_meta` | array | | Limit meta_data to specific keys |
| `exclude_meta` | array | | Exclude specific meta_data keys |
| `search_sku` | string | | Search by SKU |

### Curl Examples

#### Create a Variation

Create a variation for a variable product (product ID 100).

```bash
curl -X POST https://example.com/wp-json/wc/v3/products/100/variations \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "regular_price": "34.99",
    "sale_price": "29.99",
    "sku": "HOODIE-RED-M",
    "manage_stock": true,
    "stock_quantity": 50,
    "stock_status": "instock",
    "weight": "0.5",
    "dimensions": {
      "length": "35",
      "width": "30",
      "height": "5"
    },
    "image": {
      "src": "https://example.com/images/hoodie-red.jpg",
      "alt": "Red hoodie"
    },
    "attributes": [
      {
        "id": 1,
        "option": "Red"
      },
      {
        "id": 2,
        "option": "M"
      }
    ]
  }'
```

#### Generate Variations from Attributes

Automatically generate all possible variations from the parent product attributes. Set `delete=true` to remove existing variations first.

```bash
curl -X POST https://example.com/wp-json/wc/v3/products/100/variations/generate \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "delete": false
  }'
```

#### Batch Variation Operations

Create, update, and delete variations in one request.

```bash
curl -X POST https://example.com/wp-json/wc/v3/products/100/variations/batch \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "create": [
      {
        "regular_price": "39.99",
        "sku": "HOODIE-BLK-L",
        "attributes": [
          {"id": 1, "option": "Black"},
          {"id": 2, "option": "L"}
        ]
      }
    ],
    "update": [
      {
        "id": 501,
        "regular_price": "32.99",
        "stock_quantity": 75
      }
    ],
    "delete": [
      502
    ]
  }'
```

---

## Product Attributes

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/wc/v3/products/attributes` | List attributes |
| POST | `/wc/v3/products/attributes` | Create attribute |
| GET | `/wc/v3/products/attributes/{id}` | Get attribute |
| PUT | `/wc/v3/products/attributes/{id}` | Update attribute |
| DELETE | `/wc/v3/products/attributes/{id}` | Delete attribute |
| POST | `/wc/v3/products/attributes/batch` | Batch create/update/delete |

### Attribute Properties

| Property | Type | Notes |
|----------|------|-------|
| `id` | integer | [RO] Unique identifier |
| `name` | string | Attribute name (required) |
| `slug` | string | Attribute slug |
| `type` | string | Enum: `select` |
| `order_by` | string | Enum: `menu_order`, `name`, `name_num`, `id` |
| `has_archives` | boolean | Enable attribute archives |

### Curl Examples

#### Create an Attribute

```bash
curl -X POST https://example.com/wp-json/wc/v3/products/attributes \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Color",
    "slug": "pa_color",
    "type": "select",
    "order_by": "menu_order",
    "has_archives": true
  }'
```

#### List Attributes

```bash
curl -X GET https://example.com/wp-json/wc/v3/products/attributes \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json"
```

---

## Attribute Terms

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/wc/v3/products/attributes/{attribute_id}/terms` | List terms |
| POST | `/wc/v3/products/attributes/{attribute_id}/terms` | Create term |
| GET | `/wc/v3/products/attributes/{attribute_id}/terms/{id}` | Get term |
| PUT | `/wc/v3/products/attributes/{attribute_id}/terms/{id}` | Update term |
| DELETE | `/wc/v3/products/attributes/{attribute_id}/terms/{id}` | Delete term |
| POST | `/wc/v3/products/attributes/{attribute_id}/terms/batch` | Batch create/update/delete |

### Term Properties

| Property | Type | Notes |
|----------|------|-------|
| `id` | integer | [RO] Unique identifier |
| `name` | string | Term name (required) |
| `slug` | string | Term slug |
| `description` | string | Term description |
| `menu_order` | integer | Sort order |
| `count` | integer | [RO] Number of products with this term |

### Term List Query Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `context` | string | `view` | Scope: `view` or `edit` |
| `page` | integer | `1` | Current page |
| `per_page` | integer | `10` | Items per page |
| `search` | string | | Search term |
| `exclude` | array | | Exclude specific IDs |
| `include` | array | | Limit to specific IDs |
| `offset` | integer | | Offset result set |
| `order` | string | `asc` | Sort order: `asc` or `desc` |
| `orderby` | string | `name` | Sort by: `id`, `include`, `name`, `slug`, `term_group`, `description`, `count` |
| `hide_empty` | boolean | `false` | Hide terms with no products |
| `parent` | integer | | Limit to children of specific parent term |
| `product` | integer | | Limit to terms assigned to specific product |
| `slug` | string | | Limit to specific slug |

### Curl Examples

#### Create Attribute Terms

Add color terms to attribute ID 1.

```bash
curl -X POST https://example.com/wp-json/wc/v3/products/attributes/1/terms \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Red",
    "slug": "red",
    "description": "Bright red color"
  }'
```

#### Batch Create Terms

```bash
curl -X POST https://example.com/wp-json/wc/v3/products/attributes/1/terms/batch \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "create": [
      {"name": "Blue", "slug": "blue"},
      {"name": "Green", "slug": "green"},
      {"name": "Black", "slug": "black"}
    ]
  }'
```

---

## Product Categories

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/wc/v3/products/categories` | List categories |
| POST | `/wc/v3/products/categories` | Create category |
| GET | `/wc/v3/products/categories/{id}` | Get category |
| PUT | `/wc/v3/products/categories/{id}` | Update category |
| DELETE | `/wc/v3/products/categories/{id}` | Delete category |
| POST | `/wc/v3/products/categories/batch` | Batch create/update/delete |

### Category Properties

| Property | Type | Notes |
|----------|------|-------|
| `id` | integer | [RO] Unique identifier |
| `name` | string | Category name (required) |
| `slug` | string | Category slug |
| `parent` | integer | Parent category ID (0 for top-level) |
| `description` | string | Category description |
| `display` | string | Enum: `default`, `products`, `subcategories`, `both` |
| `image` | object | Category image: `id`, `src`, `name`, `alt` |
| `menu_order` | integer | Sort order |
| `count` | integer | [RO] Number of products in category |

### Category List Query Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `context` | string | `view` | Scope: `view` or `edit` |
| `page` | integer | `1` | Current page |
| `per_page` | integer | `10` | Items per page |
| `search` | string | | Search term |
| `exclude` | array | | Exclude specific IDs |
| `include` | array | | Limit to specific IDs |
| `offset` | integer | | Offset result set |
| `order` | string | `asc` | Sort order: `asc` or `desc` |
| `orderby` | string | `name` | Sort by: `id`, `include`, `name`, `slug`, `term_group`, `description`, `count` |
| `hide_empty` | boolean | `false` | Hide categories with no products |
| `parent` | integer | | Limit to children of specific parent |
| `product` | integer | | Limit to categories assigned to specific product |
| `slug` | string | | Limit to specific slug |

### Curl Examples

#### Create a Category with Image

```bash
curl -X POST https://example.com/wp-json/wc/v3/products/categories \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Clothing",
    "slug": "clothing",
    "parent": 0,
    "description": "All clothing items",
    "display": "default",
    "image": {
      "src": "https://example.com/images/clothing-category.jpg",
      "alt": "Clothing category"
    }
  }'
```

#### Create a Subcategory

```bash
curl -X POST https://example.com/wp-json/wc/v3/products/categories \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "T-Shirts",
    "slug": "t-shirts",
    "parent": 15,
    "description": "All t-shirts"
  }'
```

---

## Product Tags

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/wc/v3/products/tags` | List tags |
| POST | `/wc/v3/products/tags` | Create tag |
| GET | `/wc/v3/products/tags/{id}` | Get tag |
| PUT | `/wc/v3/products/tags/{id}` | Update tag |
| DELETE | `/wc/v3/products/tags/{id}` | Delete tag |
| POST | `/wc/v3/products/tags/batch` | Batch create/update/delete |

### Tag Properties

| Property | Type | Notes |
|----------|------|-------|
| `id` | integer | [RO] Unique identifier |
| `name` | string | Tag name (required) |
| `slug` | string | Tag slug |
| `description` | string | Tag description |
| `count` | integer | [RO] Number of products with this tag |

### Tag List Query Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `context` | string | `view` | Scope: `view` or `edit` |
| `page` | integer | `1` | Current page |
| `per_page` | integer | `10` | Items per page |
| `search` | string | | Search term |
| `exclude` | array | | Exclude specific IDs |
| `include` | array | | Limit to specific IDs |
| `offset` | integer | | Offset result set |
| `order` | string | `asc` | Sort order: `asc` or `desc` |
| `orderby` | string | `name` | Sort by: `id`, `include`, `name`, `slug`, `term_group`, `description`, `count` |
| `hide_empty` | boolean | `false` | Hide tags with no products |
| `product` | integer | | Limit to tags assigned to specific product |
| `slug` | string | | Limit to specific slug |

### Curl Examples

#### Create a Tag

```bash
curl -X POST https://example.com/wp-json/wc/v3/products/tags \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Summer Collection",
    "slug": "summer-collection",
    "description": "Products from the summer collection"
  }'
```

---

## Product Brands

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/wc/v3/products/brands` | List brands |
| POST | `/wc/v3/products/brands` | Create brand |
| GET | `/wc/v3/products/brands/{id}` | Get brand |
| PUT | `/wc/v3/products/brands/{id}` | Update brand |
| DELETE | `/wc/v3/products/brands/{id}` | Delete brand |
| POST | `/wc/v3/products/brands/batch` | Batch create/update/delete |

### Brand Properties

| Property | Type | Notes |
|----------|------|-------|
| `id` | integer | [RO] Unique identifier |
| `name` | string | Brand name (required) |
| `slug` | string | Brand slug |
| `parent` | integer | Parent brand ID (0 for top-level) |
| `description` | string | Brand description |
| `display` | string | Enum: `default`, `products`, `subcategories`, `both` |
| `image` | object | Brand image: `id`, `src`, `name`, `alt` |
| `menu_order` | integer | Sort order |
| `count` | integer | [RO] Number of products with this brand |

### Curl Examples

#### Create a Brand

```bash
curl -X POST https://example.com/wp-json/wc/v3/products/brands \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Acme Corp",
    "slug": "acme-corp",
    "description": "Quality products by Acme Corp",
    "image": {
      "src": "https://example.com/images/acme-logo.jpg",
      "alt": "Acme Corp logo"
    }
  }'
```

---

## Product Shipping Classes

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/wc/v3/products/shipping_classes` | List shipping classes |
| POST | `/wc/v3/products/shipping_classes` | Create shipping class |
| GET | `/wc/v3/products/shipping_classes/{id}` | Get shipping class |
| PUT | `/wc/v3/products/shipping_classes/{id}` | Update shipping class |
| DELETE | `/wc/v3/products/shipping_classes/{id}` | Delete shipping class |
| POST | `/wc/v3/products/shipping_classes/batch` | Batch create/update/delete |
| GET | `/wc/v3/products/shipping_classes/slug-suggestion` | Get slug suggestion |

### Shipping Class Properties

| Property | Type | Notes |
|----------|------|-------|
| `id` | integer | [RO] Unique identifier |
| `name` | string | Shipping class name (required) |
| `slug` | string | Shipping class slug |
| `description` | string | Shipping class description |
| `count` | integer | [RO] Number of products with this class |

### Curl Examples

#### Create a Shipping Class

```bash
curl -X POST https://example.com/wp-json/wc/v3/products/shipping_classes \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Heavy Items",
    "slug": "heavy-items",
    "description": "Shipping class for items over 10kg"
  }'
```

#### Get Slug Suggestion

```bash
curl -X GET "https://example.com/wp-json/wc/v3/products/shipping_classes/slug-suggestion?name=Fragile+Items" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json"
```

---

## Product Reviews

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/wc/v3/products/reviews` | List reviews |
| POST | `/wc/v3/products/reviews` | Create review |
| GET | `/wc/v3/products/reviews/{id}` | Get review |
| PUT | `/wc/v3/products/reviews/{id}` | Update review |
| DELETE | `/wc/v3/products/reviews/{id}` | Delete review |
| POST | `/wc/v3/products/reviews/batch` | Batch create/update/delete |

### Review Properties

| Property | Type | Notes |
|----------|------|-------|
| `id` | integer | [RO] Unique identifier |
| `date_created` | date-time | [RO] Created date, site timezone |
| `date_created_gmt` | date-time | [RO] Created date, GMT |
| `product_id` | integer | Product ID the review belongs to (required) |
| `product_name` | string | [RO] Product name |
| `product_permalink` | string | [RO] Product URL |
| `status` | string | Enum: `approved`, `hold`, `spam`, `unspam`, `trash`, `untrash` |
| `reviewer` | string | Reviewer name (required) |
| `reviewer_email` | string | Reviewer email (required) |
| `review` | string | Review content (HTML allowed) |
| `rating` | integer | Rating from 0 to 5 |
| `verified` | boolean | [RO] Whether reviewer purchased the product |
| `reviewer_avatar_urls` | object | [RO] Avatar URLs: `.24`, `.48`, `.96` (pixel sizes) |

### Review List Query Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `context` | string | `view` | Scope: `view` or `edit` |
| `page` | integer | `1` | Current page |
| `per_page` | integer | `10` | Items per page |
| `search` | string | | Search term |
| `after` | string | | Created after date (ISO8601) |
| `before` | string | | Created before date (ISO8601) |
| `exclude` | array | | Exclude specific IDs |
| `include` | array | | Limit to specific IDs |
| `offset` | integer | | Offset result set |
| `order` | string | `desc` | Sort order: `asc` or `desc` |
| `orderby` | string | `date_gmt` | Sort by: `date`, `date_gmt`, `id`, `include`, `product` |
| `reviewer` | array | | Limit to specific reviewer user IDs |
| `reviewer_exclude` | array | | Exclude specific reviewer user IDs |
| `reviewer_email` | string | | Filter by reviewer email |
| `product` | array | | Limit to reviews for specific product IDs |
| `status` | string | `approved` | Enum: `all`, `hold`, `approved`, `spam`, `trash` |

### Curl Examples

#### Create a Review

```bash
curl -X POST https://example.com/wp-json/wc/v3/products/reviews \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "product_id": 123,
    "review": "Excellent quality t-shirt. The cotton is soft and the fit is perfect.",
    "reviewer": "John Doe",
    "reviewer_email": "john@example.com",
    "rating": 5,
    "status": "approved"
  }'
```

#### List Reviews for a Product

```bash
curl -X GET "https://example.com/wp-json/wc/v3/products/reviews?product=123&status=approved&per_page=20&orderby=date_gmt&order=desc" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json"
```

---

## Other Product Endpoints

### Custom Field Names

Retrieve a list of all custom field (meta) key names used across products.

```
GET /wc/v3/products/custom-fields/names
```

```bash
curl -X GET https://example.com/wp-json/wc/v3/products/custom-fields/names \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json"
```

### Suggested Products

Retrieve suggested products (used by WooCommerce admin for linked product selection).

```
GET /wc/v3/products/suggested-products
```

```bash
curl -X GET "https://example.com/wp-json/wc/v3/products/suggested-products?search=hoodie" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json"
```

---

## Pagination and Response Headers

Read these response headers when listing resources to handle pagination.

| Header | Description |
|--------|-------------|
| `X-WP-Total` | Total number of items matching the query |
| `X-WP-TotalPages` | Total number of pages |
| `Link` | Contains `rel="next"` and `rel="prev"` links when applicable |

Paginate through all products by incrementing the `page` parameter until `page` exceeds `X-WP-TotalPages`.

---

## Delete Behavior

Pass `force=true` as a query parameter on DELETE requests to permanently remove the resource. Omit `force` or set to `false` to move the product to trash (products only; taxonomy terms are always permanently deleted).

```bash
# Move to trash
curl -X DELETE "https://example.com/wp-json/wc/v3/products/123" \
  -u consumer_key:consumer_secret

# Permanently delete
curl -X DELETE "https://example.com/wp-json/wc/v3/products/123?force=true" \
  -u consumer_key:consumer_secret
```

---

## Batch Operation Notes

Apply batch operations by sending a POST request to the `/batch` endpoint with a JSON body containing `create`, `update`, and/or `delete` arrays. Observe these constraints:

- Limit batch operations to 100 items per request by default (configurable server-side).
- Provide the `id` field in each `update` item.
- Provide an array of integer IDs for `delete`.
- Omit `id` in `create` items (it is auto-assigned).
- The response contains separate `create`, `update`, and `delete` arrays with the results.
