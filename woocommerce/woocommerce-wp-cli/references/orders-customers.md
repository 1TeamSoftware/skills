# WooCommerce WP-CLI: Orders, Customers & Coupons Reference

## Orders — `wp wc shop_order`

### List Orders

```bash
wp wc shop_order list --user=1
wp wc shop_order list --user=1 --status=processing
wp wc shop_order list --user=1 --customer=5
wp wc shop_order list --user=1 --after="2026-01-01T00:00:00" --before="2026-02-01T00:00:00"
wp wc shop_order list --user=1 --format=json
wp wc shop_order list --user=1 --fields=id,status,total,date_created
wp wc shop_order list --user=1 --per_page=50
wp wc shop_order list --user=1 --product=123  # Orders containing product
```

**List Filter Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--page` | integer | Page number (default: 1) |
| `--per_page` | integer | Per page (default: 10, max: 100) |
| `--search` | string | Search orders |
| `--after` | ISO 8601 | Orders after date |
| `--before` | ISO 8601 | Orders before date |
| `--exclude` | array | Exclude IDs |
| `--include` | array | Include IDs only |
| `--offset` | integer | Skip N results |
| `--order` | string | asc, desc (default: desc) |
| `--orderby` | string | date, id, include, title, slug |
| `--parent` | array | Parent order IDs |
| `--parent_exclude` | array | Exclude parent IDs |
| `--status` | string | pending, processing, on-hold, completed, cancelled, refunded, failed, trash, any |
| `--customer` | integer | Customer user ID |
| `--product` | integer | Product ID filter |
| `--dp` | integer | Decimal points in totals |

### Get Order

```bash
wp wc shop_order get 42 --user=1
wp wc shop_order get 42 --user=1 --format=json
wp wc shop_order get 42 --user=1 --field=total
wp wc shop_order get 42 --user=1 --fields=id,status,total,billing
```

### Create Order

```bash
# Minimal order
wp wc shop_order create --status=processing --user=1

# Full order with line items
wp wc shop_order create \
  --status=processing \
  --customer_id=5 \
  --billing='{"first_name":"John","last_name":"Doe","address_1":"123 Main St","city":"Anytown","state":"CA","postcode":"90210","country":"US","email":"john@example.com","phone":"555-1234"}' \
  --shipping='{"first_name":"John","last_name":"Doe","address_1":"123 Main St","city":"Anytown","state":"CA","postcode":"90210","country":"US"}' \
  --line_items='[{"product_id":123,"quantity":2},{"product_id":456,"quantity":1,"variation_id":789}]' \
  --shipping_lines='[{"method_id":"flat_rate","method_title":"Flat Rate","total":"10.00"}]' \
  --payment_method="cod" \
  --payment_method_title="Cash on Delivery" \
  --set_paid=true \
  --user=1

# Order with fee lines
wp wc shop_order create \
  --status=processing \
  --line_items='[{"product_id":123,"quantity":1}]' \
  --fee_lines='[{"name":"Rush Processing","total":"15.00"}]' \
  --user=1

# Order with coupon
wp wc shop_order create \
  --status=processing \
  --line_items='[{"product_id":123,"quantity":1}]' \
  --coupon_lines='[{"code":"SAVE10"}]' \
  --user=1

# Get just the ID
wp wc shop_order create --status=pending --user=1 --porcelain
```

**Order Create/Update Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--parent_id` | integer | Parent order ID |
| `--status` | string | Order status |
| `--currency` | string | Currency code (default: store currency) |
| `--customer_id` | integer | Customer user ID (0 = guest) |
| `--customer_note` | string | Customer order note |
| `--billing` | JSON object | Billing address (see below) |
| `--shipping` | JSON object | Shipping address (see below) |
| `--payment_method` | string | Payment method ID |
| `--payment_method_title` | string | Payment method title |
| `--transaction_id` | string | Transaction ID |
| `--line_items` | JSON array | Products in order |
| `--shipping_lines` | JSON array | Shipping charges |
| `--fee_lines` | JSON array | Fee charges |
| `--coupon_lines` | JSON array | Applied coupons |
| `--set_paid` | boolean | Mark as paid (default: false) |
| `--meta_data` | JSON array | Custom meta |

**Billing/Shipping Address Fields:**

```json
{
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
}
```

**Line Item Fields:**

```json
[
  {
    "product_id": 123,
    "variation_id": 0,
    "quantity": 2,
    "tax_class": "",
    "subtotal": "39.98",
    "total": "39.98",
    "meta_data": [{"key": "k", "value": "v"}]
  }
]
```

### Update Order

```bash
wp wc shop_order update 42 --status=completed --user=1
wp wc shop_order update 42 --customer_note="Ship ASAP" --user=1
wp wc shop_order update 42 --billing='{"phone":"555-9999"}' --user=1
wp wc shop_order update 42 --shipping='{"address_1":"456 Oak Ave"}' --user=1
```

### Delete Order

```bash
wp wc shop_order delete 42 --user=1              # Trash
wp wc shop_order delete 42 --force=true --user=1  # Permanent
```

---

## Order Notes — `wp wc order_note`

### List Notes

```bash
wp wc order_note list 42 --user=1
wp wc order_note list 42 --user=1 --type=customer  # Customer-visible notes only
```

### Create Note

```bash
# Internal note (admin only)
wp wc order_note create 42 --note="Verified payment manually" --user=1

# Customer note (sent via email)
wp wc order_note create 42 --note="Your order has been shipped! Tracking: ABC123" --customer_note=true --user=1
```

**Note Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--note` | string | Note content (required) |
| `--customer_note` | boolean | Visible to customer (default: false) |
| `--added_by_user` | boolean | Added by user vs system |

### Get, Delete Note

```bash
wp wc order_note get 42 15 --user=1
wp wc order_note delete 42 15 --force=true --user=1
```

---

## Order Refunds — `wp wc shop_order_refund`

### List Refunds

```bash
wp wc shop_order_refund list 42 --user=1
```

### Create Refund

```bash
# Full refund
wp wc shop_order_refund create 42 --amount="49.99" --reason="Customer request" --user=1

# Partial refund with line items
wp wc shop_order_refund create 42 \
  --amount="19.99" \
  --reason="Defective item" \
  --line_items='[{"id":1,"refund_total":"19.99","refund_tax":[]}]' \
  --user=1

# Refund via payment gateway (triggers actual refund)
wp wc shop_order_refund create 42 \
  --amount="49.99" \
  --reason="Return" \
  --api_refund=true \
  --user=1
```

**Refund Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--amount` | string | Refund amount (required) |
| `--reason` | string | Refund reason |
| `--refunded_by` | integer | User ID who processed refund |
| `--meta_data` | JSON array | Custom meta |
| `--line_items` | JSON array | Specific items to refund |
| `--api_refund` | boolean | Process via gateway (default: true) |

### Get, Delete Refund

```bash
wp wc shop_order_refund get 42 10 --user=1
wp wc shop_order_refund delete 42 10 --force=true --user=1
```

---

## Customers — `wp wc customer`

### List Customers

```bash
wp wc customer list --user=1
wp wc customer list --user=1 --role=customer
wp wc customer list --user=1 --email="john@example.com"
wp wc customer list --user=1 --search="John"
wp wc customer list --user=1 --orderby=registered_date --order=desc
wp wc customer list --user=1 --format=json
```

**List Filter Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--page` | integer | Page number |
| `--per_page` | integer | Per page (max: 100) |
| `--search` | string | Search customers |
| `--exclude` | array | Exclude IDs |
| `--include` | array | Include IDs only |
| `--offset` | integer | Skip N |
| `--order` | string | asc, desc |
| `--orderby` | string | id, include, name, registered_date |
| `--email` | string | Filter by email |
| `--role` | string | Filter by role (all, customer, etc.) |

### Get Customer

```bash
wp wc customer get 5 --user=1
wp wc customer get 5 --user=1 --format=json
```

### Create Customer

```bash
wp wc customer create \
  --email="jane@example.com" \
  --first_name="Jane" \
  --last_name="Smith" \
  --username="janesmith" \
  --password="securepassword" \
  --billing='{"first_name":"Jane","last_name":"Smith","company":"","address_1":"456 Oak Ave","city":"Somewhere","state":"NY","postcode":"10001","country":"US","email":"jane@example.com","phone":"555-5678"}' \
  --shipping='{"first_name":"Jane","last_name":"Smith","address_1":"456 Oak Ave","city":"Somewhere","state":"NY","postcode":"10001","country":"US"}' \
  --user=1
```

**Customer Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--email` | string | Email (required) |
| `--first_name` | string | First name |
| `--last_name` | string | Last name |
| `--username` | string | Username |
| `--password` | string | Password (write-only) |
| `--billing` | JSON object | Billing address |
| `--shipping` | JSON object | Shipping address |
| `--meta_data` | JSON array | Custom meta |

### Update, Delete Customer

```bash
wp wc customer update 5 --first_name="Janet" --user=1
wp wc customer update 5 --billing='{"phone":"555-9999"}' --user=1
wp wc customer delete 5 --force=true --user=1
```

---

## Customer Downloads — `wp wc customer_download`

### List Downloads

```bash
wp wc customer_download list 5 --user=1
wp wc customer_download list 5 --user=1 --format=json
```

**Download Fields (readonly):**
- `download_id` — Download permission ID
- `download_url` — URL for download
- `product_id` — Product ID
- `product_name` — Product name
- `download_name` — File name
- `order_id` — Order ID
- `order_key` — Order key
- `downloads_remaining` — Remaining downloads
- `access_expires` — Expiry date
- `file` — File details

---

## Coupons — `wp wc shop_coupon`

### List Coupons

```bash
wp wc shop_coupon list --user=1
wp wc shop_coupon list --user=1 --code="SAVE10"
wp wc shop_coupon list --user=1 --search="summer"
wp wc shop_coupon list --user=1 --format=json
```

### Create Coupon

```bash
# Percentage discount
wp wc shop_coupon create \
  --code="SUMMER20" \
  --discount_type="percent" \
  --amount="20" \
  --description="20% off summer sale" \
  --date_expires="2026-09-01T00:00:00" \
  --individual_use=true \
  --usage_limit=100 \
  --usage_limit_per_user=1 \
  --minimum_amount="25.00" \
  --free_shipping=false \
  --user=1

# Fixed cart discount
wp wc shop_coupon create \
  --code="FLAT10" \
  --discount_type="fixed_cart" \
  --amount="10" \
  --user=1

# Fixed product discount
wp wc shop_coupon create \
  --code="WIDGET5OFF" \
  --discount_type="fixed_product" \
  --amount="5" \
  --product_ids='[123,456]' \
  --user=1

# Free shipping coupon
wp wc shop_coupon create \
  --code="FREESHIP" \
  --discount_type="percent" \
  --amount="0" \
  --free_shipping=true \
  --user=1
```

**Coupon Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `--code` | string | Coupon code (required) |
| `--amount` | string | Discount amount |
| `--discount_type` | string | percent, fixed_cart, fixed_product |
| `--description` | string | Description |
| `--date_expires` | ISO 8601 | Expiry date |
| `--individual_use` | boolean | Cannot combine (default: false) |
| `--product_ids` | JSON array | Applicable product IDs |
| `--excluded_product_ids` | JSON array | Excluded product IDs |
| `--usage_limit` | integer | Total usage limit |
| `--usage_limit_per_user` | integer | Per-user limit |
| `--limit_usage_to_x_items` | integer | Max items discount applies to |
| `--free_shipping` | boolean | Grants free shipping |
| `--product_categories` | JSON array | Category IDs |
| `--excluded_product_categories` | JSON array | Excluded categories |
| `--exclude_sale_items` | boolean | Exclude sale items |
| `--minimum_amount` | string | Min cart total |
| `--maximum_amount` | string | Max cart total |
| `--email_restrictions` | JSON array | Allowed emails |
| `--meta_data` | JSON array | Custom meta |

### Get, Update, Delete Coupon

```bash
wp wc shop_coupon get 10 --user=1
wp wc shop_coupon update 10 --amount="25" --user=1
wp wc shop_coupon update 10 --date_expires="2026-12-31T23:59:59" --user=1
wp wc shop_coupon delete 10 --force=true --user=1
```

---

## Order Status Reference

| Status | Slug | Description |
|--------|------|-------------|
| Pending payment | `pending` | Awaiting payment |
| Processing | `processing` | Payment received, awaiting fulfillment |
| On hold | `on-hold` | Awaiting payment confirmation |
| Completed | `completed` | Fulfilled and complete |
| Cancelled | `cancelled` | Cancelled by admin or customer |
| Refunded | `refunded` | Fully refunded |
| Failed | `failed` | Payment failed |
| Trash | `trash` | Trashed |
