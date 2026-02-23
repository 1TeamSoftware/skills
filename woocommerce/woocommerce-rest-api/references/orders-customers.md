# WooCommerce REST API v3: Orders, Customers & Coupons Reference

## Orders — `/wc/v3/orders`

### Endpoints

```
GET    /wc/v3/orders                     - List orders
POST   /wc/v3/orders                     - Create order
GET    /wc/v3/orders/{id}                - Get order
PUT    /wc/v3/orders/{id}                - Update order
DELETE /wc/v3/orders/{id}                - Delete order
POST   /wc/v3/orders/batch              - Batch create/update/delete
GET    /wc/v3/orders/statuses           - List order statuses
```

### Order Properties

**Core Fields:**
- `id` (integer) [RO] -- Unique identifier
- `parent_id` (integer) -- Parent order ID
- `number` (string) [RO] -- Order number
- `order_key` (string) [RO] -- Order key for verification
- `created_via` (string) -- How the order was created (checkout, rest-api, admin)
- `version` (string) [RO] -- WooCommerce version at order creation
- `status` (string) -- Order status enum: `auto-draft`, `pending`, `processing`, `on-hold`, `completed`, `cancelled`, `refunded`, `failed`, `checkout-draft`
- `currency` (string) -- ISO 4217 currency code (USD, EUR, GBP, etc.)

**Dates (all [RO]):**
- `date_created`, `date_created_gmt`
- `date_modified`, `date_modified_gmt`
- `date_paid`, `date_paid_gmt`
- `date_completed`, `date_completed_gmt`

**Totals (all [RO] except where noted):**
- `discount_total` -- Total discount amount
- `discount_tax` -- Total discount tax
- `shipping_total` -- Total shipping charge
- `shipping_tax` -- Total shipping tax
- `cart_tax` -- Cart subtotal tax
- `total` -- Grand total
- `total_tax` -- Sum of all taxes
- `prices_include_tax` (boolean) -- Whether prices include tax

**Customer Fields:**
- `customer_id` (integer) -- Customer user ID (0 = guest)
- `customer_ip_address` [RO] -- Customer IP address
- `customer_user_agent` [RO] -- Customer browser user agent
- `customer_note` (string) -- Note left by customer during checkout

**Billing Address (object):**
- `.first_name`, `.last_name`, `.company`
- `.address_1`, `.address_2`, `.city`, `.state`, `.postcode`, `.country`
- `.email`, `.phone`

**Shipping Address (object):**
- `.first_name`, `.last_name`, `.company`
- `.address_1`, `.address_2`, `.city`, `.state`, `.postcode`, `.country`

**Payment Fields:**
- `payment_method` (string) -- Payment gateway ID
- `payment_method_title` (string) -- Payment gateway display name
- `transaction_id` (string) -- Transaction ID from gateway
- `cart_hash` [RO] -- MD5 hash of cart items

**Line Items (array):**
- `[].id` -- Line item ID
- `[].name` -- Product name
- `[].parent_name` -- Parent product name (for variations)
- `[].product_id` -- Product ID
- `[].variation_id` -- Variation ID
- `[].quantity` -- Quantity ordered
- `[].tax_class` -- Tax class for the item
- `[].subtotal` -- Subtotal before discounts
- `[].subtotal_tax` -- Subtotal tax before discounts
- `[].total` -- Total after discounts
- `[].total_tax` -- Total tax after discounts
- `[].taxes` -- Tax line data
- `[].meta_data` -- Line item meta
- `[].sku` -- Product SKU
- `[].global_unique_id` -- Global unique ID
- `[].price` -- Unit price
- `[].image` -- Product image object

**Tax Lines (array) [RO]:**
- `[].id`, `[].rate_code`, `[].rate_id`, `[].label`
- `[].compound` (boolean), `[].tax_total`, `[].shipping_tax_total`
- `[].meta_data`

**Shipping Lines (array):**
- `[].id`, `[].method_title`, `[].method_id`, `[].instance_id`
- `[].total`, `[].total_tax`, `[].taxes`, `[].meta_data`

**Fee Lines (array):**
- `[].id`, `[].name`, `[].tax_class`, `[].tax_status`
- `[].total`, `[].total_tax`, `[].taxes`, `[].meta_data`

**Coupon Lines (array):**
- `[].id`, `[].code`, `[].discount`, `[].discount_tax`
- `[].discount_type`, `[].nominal_amount`, `[].free_shipping`
- `[].meta_data`

**Refunds (array) [RO]:**
- `[].id`, `[].reason`, `[].total`

**Meta & Other Fields:**
- `meta_data` (array) -- Custom meta: `[].id`, `[].key`, `[].value`
- `payment_url` [RO] -- URL to pay for the order
- `set_paid` (boolean) -- Mark as paid on create/update (write-only)
- `is_editable` [RO] -- Whether the order is editable
- `needs_payment` [RO] -- Whether the order needs payment
- `needs_processing` [RO] -- Whether the order needs processing
- `manual_update` (boolean) -- Flag for manual status update

### List Query Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `context` | string | `view` | Scope: view, edit |
| `page` | integer | 1 | Page number |
| `per_page` | integer | 10 | Results per page (max: 100) |
| `search` | string | | Search orders |
| `after` | ISO 8601 | | Orders created after date |
| `before` | ISO 8601 | | Orders created before date |
| `modified_after` | ISO 8601 | | Orders modified after date |
| `modified_before` | ISO 8601 | | Orders modified before date |
| `dates_are_gmt` | boolean | false | Treat date params as GMT |
| `exclude` | array | | Exclude specific order IDs |
| `include` | array | | Limit to specific order IDs |
| `offset` | integer | | Skip first N results |
| `order` | string | desc | Sort direction: asc, desc |
| `orderby` | string | date | Sort by: date, id, include, title, slug, modified |
| `parent` | array | | Filter by parent order IDs |
| `parent_exclude` | array | | Exclude parent order IDs |
| `status` | string | any | Filter by status (comma-separated for multiple) |
| `customer` | integer | | Filter by customer user ID |
| `product` | integer | | Filter by product ID |
| `dp` | integer | 2 | Decimal points for totals |
| `order_item_display_meta` | boolean | | Include item display meta |
| `include_meta` | array | | Include specific meta keys |
| `exclude_meta` | array | | Exclude specific meta keys |
| `created_via` | string | | Filter by creation method |

### List Orders

```bash
# List all orders (default: page 1, 10 per page)
curl -X GET "https://example.com/wp-json/wc/v3/orders" \
  -u consumer_key:consumer_secret

# Filter by status
curl -X GET "https://example.com/wp-json/wc/v3/orders?status=processing" \
  -u consumer_key:consumer_secret

# Filter by customer and date range
curl -X GET "https://example.com/wp-json/wc/v3/orders?customer=5&after=2026-01-01T00:00:00&before=2026-02-01T00:00:00" \
  -u consumer_key:consumer_secret

# Paginate with 50 per page
curl -X GET "https://example.com/wp-json/wc/v3/orders?per_page=50&page=2" \
  -u consumer_key:consumer_secret

# Filter by product
curl -X GET "https://example.com/wp-json/wc/v3/orders?product=123" \
  -u consumer_key:consumer_secret

# Multiple statuses
curl -X GET "https://example.com/wp-json/wc/v3/orders?status=processing,on-hold" \
  -u consumer_key:consumer_secret
```

### Get Order

```bash
curl -X GET "https://example.com/wp-json/wc/v3/orders/42" \
  -u consumer_key:consumer_secret
```

### Create Order

```bash
# Minimal order
curl -X POST "https://example.com/wp-json/wc/v3/orders" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "status": "pending",
    "customer_id": 5
  }'

# Full order with line items, billing, and shipping
curl -X POST "https://example.com/wp-json/wc/v3/orders" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "payment_method": "bacs",
    "payment_method_title": "Direct Bank Transfer",
    "set_paid": true,
    "status": "processing",
    "customer_id": 5,
    "billing": {
      "first_name": "John",
      "last_name": "Doe",
      "company": "Acme Inc",
      "address_1": "123 Main St",
      "address_2": "Suite 100",
      "city": "Anytown",
      "state": "CA",
      "postcode": "90210",
      "country": "US",
      "email": "john@example.com",
      "phone": "555-1234"
    },
    "shipping": {
      "first_name": "John",
      "last_name": "Doe",
      "company": "Acme Inc",
      "address_1": "123 Main St",
      "address_2": "Suite 100",
      "city": "Anytown",
      "state": "CA",
      "postcode": "90210",
      "country": "US"
    },
    "line_items": [
      {
        "product_id": 123,
        "quantity": 2
      },
      {
        "product_id": 456,
        "variation_id": 789,
        "quantity": 1
      }
    ],
    "shipping_lines": [
      {
        "method_id": "flat_rate",
        "method_title": "Flat Rate",
        "total": "10.00"
      }
    ]
  }'

# Order with fee lines and coupon
curl -X POST "https://example.com/wp-json/wc/v3/orders" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "status": "processing",
    "customer_id": 5,
    "line_items": [
      {"product_id": 123, "quantity": 1}
    ],
    "fee_lines": [
      {"name": "Rush Processing", "total": "15.00"}
    ],
    "coupon_lines": [
      {"code": "SAVE10"}
    ],
    "set_paid": true
  }'

# Guest order (no customer_id or customer_id: 0)
curl -X POST "https://example.com/wp-json/wc/v3/orders" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "status": "pending",
    "billing": {
      "first_name": "Guest",
      "last_name": "User",
      "email": "guest@example.com",
      "address_1": "789 Elm St",
      "city": "Somewhere",
      "state": "TX",
      "postcode": "75001",
      "country": "US"
    },
    "line_items": [
      {"product_id": 123, "quantity": 1}
    ]
  }'

# Order with custom meta data
curl -X POST "https://example.com/wp-json/wc/v3/orders" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "status": "processing",
    "customer_id": 5,
    "line_items": [
      {"product_id": 123, "quantity": 1}
    ],
    "meta_data": [
      {"key": "order_source", "value": "api_import"},
      {"key": "_custom_tracking", "value": "TRACK123"}
    ],
    "set_paid": true
  }'
```

### Update Order

```bash
# Update order status
curl -X PUT "https://example.com/wp-json/wc/v3/orders/42" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "status": "completed"
  }'

# Update billing address
curl -X PUT "https://example.com/wp-json/wc/v3/orders/42" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "billing": {
      "phone": "555-9999"
    }
  }'

# Add customer note
curl -X PUT "https://example.com/wp-json/wc/v3/orders/42" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "customer_note": "Please ship ASAP"
  }'

# Update tracking meta
curl -X PUT "https://example.com/wp-json/wc/v3/orders/42" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "meta_data": [
      {"key": "tracking_number", "value": "1Z999AA10123456784"}
    ]
  }'
```

### Delete Order

```bash
# Trash order (move to trash)
curl -X DELETE "https://example.com/wp-json/wc/v3/orders/42" \
  -u consumer_key:consumer_secret

# Permanently delete order
curl -X DELETE "https://example.com/wp-json/wc/v3/orders/42?force=true" \
  -u consumer_key:consumer_secret
```

### Batch Orders

```bash
# Batch create, update, and delete in a single request
curl -X POST "https://example.com/wp-json/wc/v3/orders/batch" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "create": [
      {
        "status": "pending",
        "customer_id": 5,
        "line_items": [{"product_id": 123, "quantity": 1}]
      }
    ],
    "update": [
      {
        "id": 42,
        "status": "completed"
      },
      {
        "id": 43,
        "status": "processing"
      }
    ],
    "delete": [44, 45]
  }'
```

### Order Actions (Email)

```
GET    /wc/v3/orders/{id}/actions/email_templates    - Get available email templates
POST   /wc/v3/orders/{id}/actions/send_email         - Send order email
POST   /wc/v3/orders/{id}/actions/send_order_details - Send order details
```

```bash
# Get available email templates for an order
curl -X GET "https://example.com/wp-json/wc/v3/orders/42/actions/email_templates" \
  -u consumer_key:consumer_secret

# Send order email using a specific template
curl -X POST "https://example.com/wp-json/wc/v3/orders/42/actions/send_email" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "template_id": "customer_processing_order"
  }'

# Send order details email to customer
curl -X POST "https://example.com/wp-json/wc/v3/orders/42/actions/send_order_details" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{}'
```

### Order Receipt

```
GET    /wc/v3/orders/{id}/receipt   - Get order receipt
POST   /wc/v3/orders/{id}/receipt   - Generate order receipt
```

```bash
# Get existing receipt for an order
curl -X GET "https://example.com/wp-json/wc/v3/orders/42/receipt" \
  -u consumer_key:consumer_secret

# Generate a new receipt for an order
curl -X POST "https://example.com/wp-json/wc/v3/orders/42/receipt" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{}'
```

---

## Order Notes -- `/wc/v3/orders/{order_id}/notes`

### Endpoints

```
GET    /wc/v3/orders/{order_id}/notes          - List notes
POST   /wc/v3/orders/{order_id}/notes          - Create note
GET    /wc/v3/orders/{order_id}/notes/{id}     - Get note
DELETE /wc/v3/orders/{order_id}/notes/{id}     - Delete note
```

**Note:** No PUT/UPDATE endpoint exists for order notes. Delete and recreate to modify a note.

### Note Properties

| Property | Type | Access | Description |
|----------|------|--------|-------------|
| `id` | integer | RO | Unique note identifier |
| `author` | string | RO | Note author name |
| `date_created` | date-time | RO | Date created (site timezone) |
| `date_created_gmt` | date-time | RO | Date created (UTC) |
| `note` | string | RW | Note content (required on create) |
| `customer_note` | boolean | RW | Visible to customer and sent via email (default: false) |
| `added_by_user` | boolean | RW | Added by a user vs system (default: false) |

### List Notes

```bash
# List all notes for an order
curl -X GET "https://example.com/wp-json/wc/v3/orders/42/notes" \
  -u consumer_key:consumer_secret

# Filter by note type
curl -X GET "https://example.com/wp-json/wc/v3/orders/42/notes?type=customer" \
  -u consumer_key:consumer_secret
```

### Create Note

```bash
# Internal note (admin only, not sent to customer)
curl -X POST "https://example.com/wp-json/wc/v3/orders/42/notes" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "note": "Verified payment manually. Order ready to ship."
  }'

# Customer note (visible to customer, triggers email notification)
curl -X POST "https://example.com/wp-json/wc/v3/orders/42/notes" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "note": "Your order has been shipped! Tracking number: ABC123",
    "customer_note": true
  }'
```

### Get Note

```bash
curl -X GET "https://example.com/wp-json/wc/v3/orders/42/notes/15" \
  -u consumer_key:consumer_secret
```

### Delete Note

```bash
# Delete a note (force=true required)
curl -X DELETE "https://example.com/wp-json/wc/v3/orders/42/notes/15?force=true" \
  -u consumer_key:consumer_secret
```

---

## Order Refunds -- `/wc/v3/orders/{order_id}/refunds`

### Endpoints

```
GET    /wc/v3/orders/{order_id}/refunds          - List refunds
POST   /wc/v3/orders/{order_id}/refunds          - Create refund
GET    /wc/v3/orders/{order_id}/refunds/{id}     - Get refund
DELETE /wc/v3/orders/{order_id}/refunds/{id}     - Delete refund
```

**Note:** No PUT/UPDATE endpoint exists for refunds. Delete and recreate to modify.

### Refund Properties

| Property | Type | Access | Description |
|----------|------|--------|-------------|
| `id` | integer | RO | Unique refund identifier |
| `date_created` | date-time | RO | Date created (site timezone) |
| `date_created_gmt` | date-time | RO | Date created (UTC) |
| `amount` | string | RW | Refund amount (required) |
| `reason` | string | RW | Reason for refund |
| `refunded_by` | integer | RW | User ID who processed refund |
| `refunded_payment` | boolean | RO | Whether payment was refunded via gateway |
| `meta_data` | array | RW | Custom meta: `[{"key":"k","value":"v"}]` |
| `line_items` | array | RO | Refunded line items |
| `tax_lines` | array | RO | Refund tax lines |
| `shipping_lines` | array | RW | Refunded shipping lines |
| `fee_lines` | array | RW | Refunded fee lines |
| `api_refund` | boolean | WO | Process refund through payment gateway (default: true) |
| `api_restock` | boolean | WO | Restock refunded items (default: true) |

### Create Refund

```bash
# Full refund (processes via payment gateway)
curl -X POST "https://example.com/wp-json/wc/v3/orders/42/refunds" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "amount": "49.99",
    "reason": "Customer requested full refund"
  }'

# Partial refund with specific line items
curl -X POST "https://example.com/wp-json/wc/v3/orders/42/refunds" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "amount": "19.99",
    "reason": "Defective item returned",
    "line_items": [
      {
        "id": 1,
        "refund_total": "19.99",
        "refund_tax": []
      }
    ]
  }'

# Partial refund with quantity-based line item refund
curl -X POST "https://example.com/wp-json/wc/v3/orders/42/refunds" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "amount": "19.99",
    "reason": "1 of 2 items returned",
    "line_items": [
      {
        "id": 1,
        "quantity": 1,
        "refund_total": "19.99",
        "refund_tax": []
      }
    ]
  }'

# Manual refund (do not process via payment gateway)
curl -X POST "https://example.com/wp-json/wc/v3/orders/42/refunds" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "amount": "49.99",
    "reason": "Refund processed outside gateway",
    "api_refund": false
  }'

# Refund without restocking items
curl -X POST "https://example.com/wp-json/wc/v3/orders/42/refunds" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "amount": "19.99",
    "reason": "Courtesy discount - item not returned",
    "api_restock": false
  }'
```

### List Refunds

```bash
# List refunds for a specific order
curl -X GET "https://example.com/wp-json/wc/v3/orders/42/refunds" \
  -u consumer_key:consumer_secret
```

### Get Refund

```bash
curl -X GET "https://example.com/wp-json/wc/v3/orders/42/refunds/10" \
  -u consumer_key:consumer_secret
```

### Delete Refund

```bash
# Delete a refund (force=true required)
curl -X DELETE "https://example.com/wp-json/wc/v3/orders/42/refunds/10?force=true" \
  -u consumer_key:consumer_secret
```

### Global Refunds Endpoint

Use `/wc/v3/refunds` to list all refunds across all orders.

```
GET    /wc/v3/refunds  - List all refunds across orders
```

**Query Parameters:**

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `context` | string | `view` | Scope: view, edit |
| `page` | integer | 1 | Page number |
| `per_page` | integer | 10 | Results per page (max: 100) |
| `search` | string | | Search refunds |
| `after` | ISO 8601 | | Refunds created after date |
| `before` | ISO 8601 | | Refunds created before date |
| `modified_after` | ISO 8601 | | Refunds modified after date |
| `modified_before` | ISO 8601 | | Refunds modified before date |
| `dates_are_gmt` | boolean | false | Treat date params as GMT |
| `exclude` | array | | Exclude specific refund IDs |
| `include` | array | | Limit to specific refund IDs |
| `offset` | integer | | Skip first N results |
| `order` | string | desc | Sort direction: asc, desc |
| `orderby` | string | date | Sort by: date, id, include, title, slug, modified |
| `parent` | array | | Filter by parent order IDs |
| `parent_exclude` | array | | Exclude by parent order IDs |
| `dp` | integer | 2 | Decimal points for totals |
| `include_meta` | array | | Include specific meta keys |
| `exclude_meta` | array | | Exclude specific meta keys |

```bash
# List all refunds across all orders
curl -X GET "https://example.com/wp-json/wc/v3/refunds" \
  -u consumer_key:consumer_secret

# Filter refunds by date range and parent order
curl -X GET "https://example.com/wp-json/wc/v3/refunds?after=2026-01-01T00:00:00&parent=42,43" \
  -u consumer_key:consumer_secret
```

---

## Customers -- `/wc/v3/customers`

### Endpoints

```
GET    /wc/v3/customers                              - List customers
POST   /wc/v3/customers                              - Create customer
GET    /wc/v3/customers/{id}                          - Get customer
PUT    /wc/v3/customers/{id}                          - Update customer
DELETE /wc/v3/customers/{id}                          - Delete customer
POST   /wc/v3/customers/batch                        - Batch create/update/delete
GET    /wc/v3/customers/{customer_id}/downloads      - List customer downloads
```

### Customer Properties

| Property | Type | Access | Description |
|----------|------|--------|-------------|
| `id` | integer | RO | Unique customer identifier |
| `date_created` | date-time | RO | Date created (site timezone) |
| `date_created_gmt` | date-time | RO | Date created (UTC) |
| `date_modified` | date-time | RO | Date modified (site timezone) |
| `date_modified_gmt` | date-time | RO | Date modified (UTC) |
| `email` | string | RW | Email address (required on create) |
| `first_name` | string | RW | First name |
| `last_name` | string | RW | Last name |
| `role` | string | RO | WordPress user role |
| `username` | string | RW | Username (required on create, cannot be changed) |
| `password` | string | WO | Password (write-only) |
| `billing` | object | RW | Billing address (see fields below) |
| `shipping` | object | RW | Shipping address (see fields below) |
| `is_paying_customer` | boolean | RO | Has completed at least one paid order |
| `avatar_url` | string | RO | Gravatar URL |
| `meta_data` | array | RW | Custom meta: `[{"key":"k","value":"v"}]` |

**Billing Address Fields:**
- `.first_name`, `.last_name`, `.company`
- `.address_1`, `.address_2`, `.city`, `.state`, `.postcode`, `.country`
- `.email`, `.phone`

**Shipping Address Fields:**
- `.first_name`, `.last_name`, `.company`
- `.address_1`, `.address_2`, `.city`, `.state`, `.postcode`, `.country`
- `.phone`

### List Query Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `context` | string | `view` | Scope: view, edit |
| `page` | integer | 1 | Page number |
| `per_page` | integer | 10 | Results per page (max: 100) |
| `search` | string | | Search customers |
| `exclude` | array | | Exclude specific customer IDs |
| `include` | array | | Limit to specific customer IDs |
| `offset` | integer | | Skip first N results |
| `order` | string | asc | Sort direction: asc, desc |
| `orderby` | string | name | Sort by: id, include, name, registered_date |
| `email` | string | | Filter by exact email |
| `role` | string | customer | Filter by role: all, administrator, editor, author, contributor, subscriber, customer, shop_manager |

### List Customers

```bash
# List all customers
curl -X GET "https://example.com/wp-json/wc/v3/customers" \
  -u consumer_key:consumer_secret

# Search by name or email
curl -X GET "https://example.com/wp-json/wc/v3/customers?search=John" \
  -u consumer_key:consumer_secret

# Filter by exact email
curl -X GET "https://example.com/wp-json/wc/v3/customers?email=john@example.com" \
  -u consumer_key:consumer_secret

# Filter by role, sort by registration date
curl -X GET "https://example.com/wp-json/wc/v3/customers?role=customer&orderby=registered_date&order=desc" \
  -u consumer_key:consumer_secret

# Paginate
curl -X GET "https://example.com/wp-json/wc/v3/customers?per_page=50&page=2" \
  -u consumer_key:consumer_secret
```

### Get Customer

```bash
curl -X GET "https://example.com/wp-json/wc/v3/customers/5" \
  -u consumer_key:consumer_secret
```

### Create Customer

```bash
# Minimal customer
curl -X POST "https://example.com/wp-json/wc/v3/customers" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "email": "jane@example.com",
    "first_name": "Jane",
    "last_name": "Smith",
    "username": "janesmith",
    "password": "securepassword123"
  }'

# Full customer with billing and shipping addresses
curl -X POST "https://example.com/wp-json/wc/v3/customers" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "email": "jane@example.com",
    "first_name": "Jane",
    "last_name": "Smith",
    "username": "janesmith",
    "password": "securepassword123",
    "billing": {
      "first_name": "Jane",
      "last_name": "Smith",
      "company": "Smith Corp",
      "address_1": "456 Oak Ave",
      "address_2": "",
      "city": "Somewhere",
      "state": "NY",
      "postcode": "10001",
      "country": "US",
      "email": "jane@example.com",
      "phone": "555-5678"
    },
    "shipping": {
      "first_name": "Jane",
      "last_name": "Smith",
      "company": "Smith Corp",
      "address_1": "456 Oak Ave",
      "address_2": "",
      "city": "Somewhere",
      "state": "NY",
      "postcode": "10001",
      "country": "US"
    },
    "meta_data": [
      {"key": "referral_source", "value": "google_ads"}
    ]
  }'
```

### Update Customer

```bash
# Update name
curl -X PUT "https://example.com/wp-json/wc/v3/customers/5" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "first_name": "Janet",
    "last_name": "Smith-Jones"
  }'

# Update billing phone
curl -X PUT "https://example.com/wp-json/wc/v3/customers/5" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "billing": {
      "phone": "555-9999"
    }
  }'

# Update shipping address
curl -X PUT "https://example.com/wp-json/wc/v3/customers/5" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "shipping": {
      "address_1": "789 New Street",
      "city": "Newtown",
      "state": "CA",
      "postcode": "90001"
    }
  }'
```

### Delete Customer

```bash
# Delete customer (force=true required, reassign content to another user)
curl -X DELETE "https://example.com/wp-json/wc/v3/customers/5?force=true&reassign=1" \
  -u consumer_key:consumer_secret
```

### Batch Customers

```bash
curl -X POST "https://example.com/wp-json/wc/v3/customers/batch" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "create": [
      {
        "email": "user1@example.com",
        "first_name": "User",
        "last_name": "One",
        "username": "user1",
        "password": "password123"
      }
    ],
    "update": [
      {
        "id": 5,
        "first_name": "Updated Name"
      }
    ],
    "delete": [6, 7]
  }'
```

### Customer Downloads

```bash
# List all downloads available to a customer
curl -X GET "https://example.com/wp-json/wc/v3/customers/5/downloads" \
  -u consumer_key:consumer_secret
```

**Download Fields (all readonly):**
- `download_id` -- Download permission ID
- `download_url` -- URL for customer to download file
- `product_id` -- Product ID
- `product_name` -- Product name
- `download_name` -- File name
- `order_id` -- Order ID
- `order_key` -- Order key
- `downloads_remaining` -- Remaining downloads (empty = unlimited)
- `access_expires` -- Expiry date (empty = never)
- `file` -- File details

---

## Coupons -- `/wc/v3/coupons`

### Endpoints

```
GET    /wc/v3/coupons          - List coupons
POST   /wc/v3/coupons          - Create coupon
GET    /wc/v3/coupons/{id}     - Get coupon
PUT    /wc/v3/coupons/{id}     - Update coupon
DELETE /wc/v3/coupons/{id}     - Delete coupon
POST   /wc/v3/coupons/batch   - Batch create/update/delete
```

### Coupon Properties

| Property | Type | Access | Description |
|----------|------|--------|-------------|
| `id` | integer | RO | Unique coupon identifier |
| `code` | string | RW | Coupon code (required, case-insensitive) |
| `amount` | string | RW | Discount amount |
| `status` | string | RW | Coupon post status (publish, draft, pending, etc.) |
| `date_created` | date-time | RO | Date created (site timezone) |
| `date_created_gmt` | date-time | RO | Date created (UTC) |
| `date_modified` | date-time | RO | Date modified (site timezone) |
| `date_modified_gmt` | date-time | RO | Date modified (UTC) |
| `discount_type` | string | RW | Enum: `percent`, `fixed_cart`, `fixed_product` |
| `description` | string | RW | Coupon description |
| `date_expires` | date-time | RW | Expiry date (site timezone) |
| `date_expires_gmt` | date-time | RW | Expiry date (UTC) |
| `usage_count` | integer | RO | Number of times coupon has been used |
| `individual_use` | boolean | RW | Cannot combine with other coupons (default: false) |
| `product_ids` | array | RW | Product IDs coupon applies to |
| `excluded_product_ids` | array | RW | Product IDs excluded from coupon |
| `usage_limit` | integer | RW | Total usage limit (empty = unlimited) |
| `usage_limit_per_user` | integer | RW | Per-user usage limit (empty = unlimited) |
| `limit_usage_to_x_items` | integer | RW | Max items the discount applies to (empty = all qualifying) |
| `free_shipping` | boolean | RW | Grants free shipping (default: false) |
| `product_categories` | array | RW | Category IDs coupon applies to |
| `excluded_product_categories` | array | RW | Category IDs excluded from coupon |
| `exclude_sale_items` | boolean | RW | Exclude products already on sale (default: false) |
| `minimum_amount` | string | RW | Minimum cart subtotal required |
| `maximum_amount` | string | RW | Maximum cart subtotal allowed |
| `email_restrictions` | array | RW | Restrict to specific customer emails |
| `used_by` | array | RO | List of customer IDs/emails that have used the coupon |
| `meta_data` | array | RW | Custom meta: `[{"key":"k","value":"v"}]` |

### List Query Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `context` | string | `view` | Scope: view, edit |
| `page` | integer | 1 | Page number |
| `per_page` | integer | 10 | Results per page (max: 100) |
| `search` | string | | Search coupons |
| `after` | ISO 8601 | | Coupons created after date |
| `before` | ISO 8601 | | Coupons created before date |
| `modified_after` | ISO 8601 | | Coupons modified after date |
| `modified_before` | ISO 8601 | | Coupons modified before date |
| `dates_are_gmt` | boolean | false | Treat date params as GMT |
| `exclude` | array | | Exclude specific coupon IDs |
| `include` | array | | Limit to specific coupon IDs |
| `offset` | integer | | Skip first N results |
| `order` | string | desc | Sort direction: asc, desc |
| `orderby` | string | date | Sort by: date, id, include, title, slug, modified |
| `code` | string | | Filter by exact coupon code |

### List Coupons

```bash
# List all coupons
curl -X GET "https://example.com/wp-json/wc/v3/coupons" \
  -u consumer_key:consumer_secret

# Search by keyword
curl -X GET "https://example.com/wp-json/wc/v3/coupons?search=summer" \
  -u consumer_key:consumer_secret

# Filter by exact code
curl -X GET "https://example.com/wp-json/wc/v3/coupons?code=SAVE10" \
  -u consumer_key:consumer_secret
```

### Get Coupon

```bash
curl -X GET "https://example.com/wp-json/wc/v3/coupons/10" \
  -u consumer_key:consumer_secret
```

### Create Coupon

```bash
# Percentage discount coupon
curl -X POST "https://example.com/wp-json/wc/v3/coupons" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "code": "SUMMER20",
    "discount_type": "percent",
    "amount": "20",
    "description": "20% off summer sale",
    "date_expires": "2026-09-01T00:00:00",
    "individual_use": true,
    "usage_limit": 100,
    "usage_limit_per_user": 1,
    "minimum_amount": "25.00",
    "exclude_sale_items": true
  }'

# Fixed cart discount coupon
curl -X POST "https://example.com/wp-json/wc/v3/coupons" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "code": "FLAT10",
    "discount_type": "fixed_cart",
    "amount": "10",
    "description": "$10 off entire cart",
    "minimum_amount": "50.00"
  }'

# Fixed product discount (specific products only)
curl -X POST "https://example.com/wp-json/wc/v3/coupons" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "code": "WIDGET5OFF",
    "discount_type": "fixed_product",
    "amount": "5",
    "description": "$5 off selected widgets",
    "product_ids": [123, 456],
    "excluded_product_ids": [789],
    "limit_usage_to_x_items": 3
  }'

# Free shipping coupon
curl -X POST "https://example.com/wp-json/wc/v3/coupons" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "code": "FREESHIP",
    "discount_type": "percent",
    "amount": "0",
    "description": "Free shipping on all orders",
    "free_shipping": true,
    "minimum_amount": "25.00"
  }'

# Category-restricted coupon with email restrictions
curl -X POST "https://example.com/wp-json/wc/v3/coupons" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "code": "VIP15",
    "discount_type": "percent",
    "amount": "15",
    "description": "15% off electronics for VIP customers",
    "product_categories": [10, 11],
    "excluded_product_categories": [12],
    "email_restrictions": ["vip1@example.com", "vip2@example.com"],
    "individual_use": true,
    "usage_limit_per_user": 2,
    "maximum_amount": "500.00"
  }'

# Coupon with custom meta data
curl -X POST "https://example.com/wp-json/wc/v3/coupons" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "code": "PARTNER2026",
    "discount_type": "percent",
    "amount": "10",
    "meta_data": [
      {"key": "partner_id", "value": "ACME-001"},
      {"key": "campaign", "value": "spring_2026"}
    ]
  }'
```

### Update Coupon

```bash
# Update discount amount
curl -X PUT "https://example.com/wp-json/wc/v3/coupons/10" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "amount": "25"
  }'

# Extend expiry date
curl -X PUT "https://example.com/wp-json/wc/v3/coupons/10" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "date_expires": "2026-12-31T23:59:59"
  }'

# Add product restrictions
curl -X PUT "https://example.com/wp-json/wc/v3/coupons/10" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "product_ids": [123, 456, 789],
    "exclude_sale_items": true
  }'

# Increase usage limits
curl -X PUT "https://example.com/wp-json/wc/v3/coupons/10" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "usage_limit": 500,
    "usage_limit_per_user": 3
  }'
```

### Delete Coupon

```bash
# Trash coupon
curl -X DELETE "https://example.com/wp-json/wc/v3/coupons/10" \
  -u consumer_key:consumer_secret

# Permanently delete coupon
curl -X DELETE "https://example.com/wp-json/wc/v3/coupons/10?force=true" \
  -u consumer_key:consumer_secret
```

### Batch Coupons

```bash
curl -X POST "https://example.com/wp-json/wc/v3/coupons/batch" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{
    "create": [
      {
        "code": "BATCH1",
        "discount_type": "percent",
        "amount": "10"
      },
      {
        "code": "BATCH2",
        "discount_type": "fixed_cart",
        "amount": "5"
      }
    ],
    "update": [
      {
        "id": 10,
        "amount": "30"
      }
    ],
    "delete": [11, 12]
  }'
```

---

## Order Status Reference

| Status | Slug | Description |
|--------|------|-------------|
| Auto Draft | `auto-draft` | Newly created, not yet saved |
| Pending Payment | `pending` | Awaiting payment |
| Processing | `processing` | Payment received, awaiting fulfillment |
| On Hold | `on-hold` | Awaiting payment confirmation (bank transfer, check) |
| Completed | `completed` | Fulfilled and complete |
| Cancelled | `cancelled` | Cancelled by admin or customer |
| Refunded | `refunded` | Fully refunded |
| Failed | `failed` | Payment failed or declined |
| Checkout Draft | `checkout-draft` | Created during block checkout, not yet submitted |

Retrieve all registered statuses (including custom) via:

```bash
curl -X GET "https://example.com/wp-json/wc/v3/orders/statuses" \
  -u consumer_key:consumer_secret
```

---

## Pagination and Response Headers

All list endpoints return pagination information in HTTP response headers. Use these headers to navigate paginated results.

| Header | Description |
|--------|-------------|
| `X-WP-Total` | Total number of records |
| `X-WP-TotalPages` | Total number of pages |
| `Link` | Links to next/previous pages |

```bash
# Inspect pagination headers with verbose output
curl -v -X GET "https://example.com/wp-json/wc/v3/orders?per_page=10" \
  -u consumer_key:consumer_secret 2>&1 | grep -i "x-wp-"
```

---

## Authentication Reference

All WooCommerce REST API requests require authentication. Use one of these methods.

**Basic Auth (over HTTPS -- recommended for server-to-server):**
```bash
curl -X GET "https://example.com/wp-json/wc/v3/orders" \
  -u consumer_key:consumer_secret
```

**Query String Auth (over HTTP -- less secure, use only for development):**
```bash
curl -X GET "http://example.com/wp-json/wc/v3/orders?consumer_key=ck_xxx&consumer_secret=cs_xxx"
```

Generate API keys in WooCommerce > Settings > Advanced > REST API. Assign read, write, or read/write permissions as needed.

---

## Error Handling

Common error responses to handle when working with these endpoints.

| HTTP Code | Error Code | Cause |
|-----------|------------|-------|
| 400 | `rest_invalid_param` | Invalid parameter value |
| 401 | `woocommerce_rest_authentication_error` | Invalid or missing API keys |
| 403 | `woocommerce_rest_cannot_view` | Insufficient permissions |
| 404 | `woocommerce_rest_shop_order_invalid_id` | Order/resource not found |
| 404 | `woocommerce_rest_customer_invalid_id` | Customer not found |
| 404 | `woocommerce_rest_shop_coupon_invalid_id` | Coupon not found |
| 409 | `woocommerce_rest_shop_coupon_code_already_exists` | Duplicate coupon code |
| 500 | `woocommerce_rest_refund_error` | Refund processing failed |

Handle errors by checking the response `code` and `message` fields:

```json
{
  "code": "woocommerce_rest_shop_order_invalid_id",
  "message": "Invalid ID.",
  "data": {
    "status": 404
  }
}
```
