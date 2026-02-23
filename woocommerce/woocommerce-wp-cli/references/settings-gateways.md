# WooCommerce WP-CLI: Settings & Payment Gateways Reference

## Important: No Dedicated Settings CLI Command

WooCommerce does **NOT** register `wp wc setting` or `wp wc setting-option` as CLI subcommands.
These commands do not exist in `wp wc --help` output. All WooCommerce store settings
must be managed through WordPress's standard `wp option` commands.

### Reading Settings

```bash
wp option get woocommerce_currency
wp option get woocommerce_store_address
wp option get woocommerce_calc_taxes
wp option get woocommerce_default_country
```

### Updating Settings

```bash
wp option update woocommerce_currency "USD"
wp option update woocommerce_store_address "123 Main St"
wp option update woocommerce_calc_taxes "yes"
wp option update woocommerce_default_country "US:CA"
```

**Setting Groups Reference:**

WooCommerce settings are logically organized into the following categories (used by the REST API and admin UI, but not the CLI):

| Group ID | Label | Description |
|----------|-------|-------------|
| `general` | General | Store address, currency, selling locations |
| `products` | Products | Shop page, measurements, inventory, downloads |
| `tax` | Tax | Tax calculation options |
| `shipping` | Shipping | Shipping options |
| `checkout` | Payments | Checkout and payment options |
| `account` | Accounts & Privacy | Registration, privacy settings |
| `email` | Emails | Email sender and template settings |
| `advanced` | Advanced | Page setup, REST API |
| `email_new_order` | New order | New order email settings |
| `email_cancelled_order` | Cancelled order | Cancelled order email |
| `email_failed_order` | Failed order | Failed order email |
| `email_customer_on_hold_order` | Order on-hold | On-hold email |
| `email_customer_processing_order` | Processing order | Processing email |
| `email_customer_completed_order` | Completed order | Completed email |
| `email_customer_refunded_order` | Refunded order | Refunded email |
| `email_customer_new_account` | New account | New account email |
| `email_customer_note` | Customer note | Customer note email |
| `email_customer_reset_password` | Reset password | Password reset email |
| `email_customer_invoice` | Customer invoice / Order details | Invoice email |

---

## General Settings

### Store Address

```bash
wp option update woocommerce_store_address "123 Main St"
wp option update woocommerce_store_address_2 "Suite 100"
wp option update woocommerce_store_city "San Francisco"
wp option update woocommerce_default_country "US:CA"
wp option update woocommerce_store_postcode "94105"
```

### Selling Locations

```bash
# Sell to all countries
wp option update woocommerce_allowed_countries "all"

# Sell to specific countries
wp option update woocommerce_allowed_countries "specific"
wp option update woocommerce_specific_allowed_countries '["US","CA","GB"]' --format=json

# Sell to all except specific
wp option update woocommerce_allowed_countries "all_except"
wp option update woocommerce_all_except_countries '["RU","CN"]' --format=json
```

### Shipping Locations

```bash
wp option update woocommerce_ship_to_countries "shipping"
# Options: "", "specific", "disabled" (ship to billing countries, specific, disable shipping)
```

### Customer Location

```bash
wp option update woocommerce_default_customer_address "base"
# Options: "", "base", "geolocation", "geolocation_ajax"
```

### Taxes & Coupons

```bash
wp option update woocommerce_calc_taxes "yes"
wp option update woocommerce_enable_coupons "yes"
```

### Currency

```bash
wp option update woocommerce_currency "USD"
wp option update woocommerce_currency_pos "left"
# Options: left, right, left_space, right_space

wp option update woocommerce_price_thousand_sep ","
wp option update woocommerce_price_decimal_sep "."
wp option update woocommerce_price_num_decimals "2"
```

---

## Product Settings

### Shop Page

```bash
wp option update woocommerce_shop_page_id "10"
wp option update woocommerce_cart_redirect_after_add "no"
```

### Measurements

```bash
wp option update woocommerce_weight_unit "lbs"
# Options: kg, g, lbs, oz

wp option update woocommerce_dimension_unit "in"
# Options: m, cm, mm, in, yd
```

### Reviews

```bash
wp option update woocommerce_enable_reviews "yes"
wp option update woocommerce_review_rating_verification_required "yes"
```

### Inventory

```bash
wp option update woocommerce_manage_stock "yes"
wp option update woocommerce_hold_stock_minutes "60"
wp option update woocommerce_notify_low_stock "yes"
wp option update woocommerce_notify_no_stock "yes"
wp option update woocommerce_stock_email_recipient "admin@example.com"
wp option update woocommerce_notify_low_stock_amount "2"
wp option update woocommerce_notify_no_stock_amount "0"
wp option update woocommerce_hide_out_of_stock_items "no"
wp option update woocommerce_stock_format ""
# Options: "" (always show), "low_amount" (only show low stock), "no_amount" (never show)
```

### Downloadable Products

```bash
wp option update woocommerce_file_download_method "force"
# Options: force, xsendfile, redirect

wp option update woocommerce_downloads_require_login "no"
wp option update woocommerce_downloads_grant_access_after_payment "yes"
```

---

## Tax Settings

```bash
wp option update woocommerce_prices_include_tax "no"
# Options: yes, no

wp option update woocommerce_tax_based_on "shipping"
# Options: shipping, billing, base

wp option update woocommerce_shipping_tax_class ""
# Options: "" (based on cart), standard, reduced-rate, zero-rate

wp option update woocommerce_tax_round_at_subtotal "no"
wp option update woocommerce_tax_display_shop "excl"
wp option update woocommerce_tax_display_cart "excl"
wp option update woocommerce_price_display_suffix ""
wp option update woocommerce_tax_total_display "itemized"
# Options: itemized, single
```

---

## Email Settings

### Global Email Settings

```bash
wp option update woocommerce_email_from_name "My Store"
wp option update woocommerce_email_from_address "info@mystore.com"
wp option update woocommerce_email_header_image "https://mystore.com/logo.png"
wp option update woocommerce_email_footer_text "{site_title} - Powered by WooCommerce"
wp option update woocommerce_email_base_color "#96588a"
wp option update woocommerce_email_background_color "#f7f7f7"
wp option update woocommerce_email_body_background_color "#ffffff"
wp option update woocommerce_email_text_color "#3c3c3c"
```

### Per-Email Settings

Individual email settings are stored as serialized arrays in `wp_options`. Use `wp option update` with `--format=json`:

```bash
# New order email
wp option update woocommerce_new_order_settings --format=json '{
  "enabled": "yes",
  "recipient": "admin@example.com,manager@example.com",
  "subject": "[{site_title}]: New order #{order_number}",
  "heading": "New Customer Order"
}'

# Cancelled order email
wp option update woocommerce_cancelled_order_settings --format=json '{
  "enabled": "yes",
  "recipient": "admin@example.com"
}'

# Failed order email
wp option update woocommerce_failed_order_settings --format=json '{
  "enabled": "yes",
  "recipient": "admin@example.com"
}'

# Customer processing order
wp option update woocommerce_customer_processing_order_settings --format=json '{
  "enabled": "yes"
}'

# Customer completed order
wp option update woocommerce_customer_completed_order_settings --format=json '{
  "enabled": "yes"
}'

# Customer refunded order
wp option update woocommerce_customer_refunded_order_settings --format=json '{
  "enabled": "yes"
}'

# Customer new account
wp option update woocommerce_customer_new_account_settings --format=json '{
  "enabled": "yes"
}'

# Customer note
wp option update woocommerce_customer_note_settings --format=json '{
  "enabled": "yes"
}'

# Customer invoice
wp option update woocommerce_customer_invoice_settings --format=json '{
  "enabled": "yes"
}'

# Password reset
wp option update woocommerce_customer_reset_password_settings --format=json '{
  "enabled": "yes"
}'
```

---

## Account & Privacy Settings

```bash
# Guest checkout
wp option update woocommerce_enable_guest_checkout "yes"

# Account creation
wp option update woocommerce_enable_checkout_login_reminder "yes"
wp option update woocommerce_enable_signup_and_login_from_checkout "yes"
wp option update woocommerce_enable_myaccount_registration "yes"
wp option update woocommerce_registration_generate_username "yes"
wp option update woocommerce_registration_generate_password "yes"

# Privacy
wp option update woocommerce_erasure_request_removes_order_data "no"
wp option update woocommerce_erasure_request_removes_download_data "no"

# Data retention
wp option update woocommerce_trash_pending_orders ""
wp option update woocommerce_trash_failed_orders ""
wp option update woocommerce_trash_cancelled_orders ""
wp option update woocommerce_anonymize_completed_orders ""
```

---

## Advanced Settings

### Page Setup

```bash
# Set WooCommerce pages (use page IDs)
wp option update woocommerce_cart_page_id 10
wp option update woocommerce_checkout_page_id 11
wp option update woocommerce_myaccount_page_id 12
wp option update woocommerce_terms_page_id 13
wp option update woocommerce_shop_page_id 14

# Or install all default pages at once
wp wc tool run install_pages --user=1
```

### Checkout Endpoints

```bash
wp option update woocommerce_checkout_pay_endpoint "order-pay"
wp option update woocommerce_checkout_order_received_endpoint "order-received"
wp option update woocommerce_myaccount_add_payment_method_endpoint "add-payment-method"
wp option update woocommerce_myaccount_delete_payment_method_endpoint "delete-payment-method"
wp option update woocommerce_myaccount_set_default_payment_method_endpoint "set-default-payment-method"
```

### My Account Endpoints

```bash
wp option update woocommerce_myaccount_orders_endpoint "orders"
wp option update woocommerce_myaccount_view_order_endpoint "view-order"
wp option update woocommerce_myaccount_downloads_endpoint "downloads"
wp option update woocommerce_myaccount_edit_account_endpoint "edit-account"
wp option update woocommerce_myaccount_edit_address_endpoint "edit-address"
wp option update woocommerce_myaccount_payment_methods_endpoint "payment-methods"
wp option update woocommerce_myaccount_lost_password_endpoint "lost-password"
wp option update woocommerce_logout_endpoint "customer-logout"
```

---

## Payment Gateways -- `wp wc payment_gateway`

### List Gateways

```bash
wp wc payment_gateway list --user=1
wp wc payment_gateway list --user=1 --format=json
wp wc payment_gateway list --user=1 --fields=id,title,enabled,method_title
```

### Get Gateway

```bash
wp wc payment_gateway get bacs --user=1
wp wc payment_gateway get stripe --user=1 --format=json
```

### Update Gateway

```bash
# Enable/disable
wp wc payment_gateway update bacs --enabled=true --user=1
wp wc payment_gateway update cod --enabled=true --user=1
wp wc payment_gateway update cheque --enabled=false --user=1

# Update gateway title and description
wp wc payment_gateway update bacs \
  --title="Direct Bank Transfer" \
  --description="Make payment directly to our bank account." \
  --user=1

# Reorder gateways
wp wc payment_gateway update bacs --order=0 --user=1
wp wc payment_gateway update cod --order=1 --user=1
wp wc payment_gateway update stripe --order=2 --user=1

# Update gateway settings
wp wc payment_gateway update bacs \
  --settings='{"title":"Wire Transfer","instructions":"Please transfer to Account #12345"}' \
  --user=1
```

**Default Gateway IDs:**

| ID | Name | Description |
|----|------|-------------|
| `bacs` | Direct bank transfer | Manual bank transfer |
| `cheque` | Check payments | Manual check payment |
| `cod` | Cash on delivery | Pay upon delivery |
| `paypal` | PayPal Standard | PayPal redirect |

Third-party plugins add more (e.g., `stripe`, `ppcp-gateway`, `square`).

### Configure Gateway Credentials (via `wp option update`)

The `wp wc payment_gateway update --settings` approach can be unreliable for credentials.
Use `wp option update` for reliable gateway configuration:

```bash
# Stripe
wp option update woocommerce_stripe_settings --format=json '{
  "enabled": "yes",
  "title": "Credit Card (Stripe)",
  "description": "Pay with your credit card via Stripe",
  "testmode": "yes",
  "test_publishable_key": "pk_test_xxx",
  "test_secret_key": "sk_test_xxx",
  "publishable_key": "",
  "secret_key": "",
  "payment_request": "yes",
  "saved_cards": "yes"
}'

# PayPal Standard
wp option update woocommerce_paypal_settings --format=json '{
  "enabled": "yes",
  "title": "PayPal",
  "description": "Pay via PayPal",
  "email": "paypal@mystore.com",
  "testmode": "yes",
  "sandbox_api_username": "xxx",
  "sandbox_api_password": "xxx",
  "sandbox_api_signature": "xxx"
}'

# Bank transfer (BACS)
wp option update woocommerce_bacs_settings --format=json '{
  "enabled": "yes",
  "title": "Direct Bank Transfer",
  "description": "Make your payment directly into our bank account.",
  "instructions": "Please use your Order ID as the payment reference."
}'

# BACS account details
wp option update woocommerce_bacs_accounts --format=json '[{
  "account_name": "My Store Inc",
  "account_number": "1234567890",
  "bank_name": "First National Bank",
  "sort_code": "12-34-56",
  "iban": "",
  "bic": ""
}]'

# Cash on delivery
wp option update woocommerce_cod_settings --format=json '{
  "enabled": "yes",
  "title": "Cash on Delivery",
  "description": "Pay with cash upon delivery.",
  "instructions": "Pay with cash to our delivery driver.",
  "enable_for_methods": ["flat_rate"],
  "enable_for_virtual": "no"
}'
```

---

## Complete Checkout Flow Setup

### Step 1: Create Required Pages

```bash
# Auto-install all WooCommerce pages
wp wc tool run install_pages --user=1

# Or set manually
wp option update woocommerce_cart_page_id 10
wp option update woocommerce_checkout_page_id 11
wp option update woocommerce_myaccount_page_id 12
wp option update woocommerce_shop_page_id 14
wp option update woocommerce_terms_page_id 13
```

### Step 2: Configure Checkout Behavior

```bash
# Guest checkout
wp option update woocommerce_enable_guest_checkout "yes"

# Account creation during checkout
wp option update woocommerce_enable_signup_and_login_from_checkout "yes"

# Show login reminder
wp option update woocommerce_enable_checkout_login_reminder "yes"
```

### Step 3: Set Payment Gateway Order

```bash
wp wc payment_gateway update bacs --order=0 --user=1
wp wc payment_gateway update cod --order=1 --user=1
wp wc payment_gateway update stripe --order=2 --user=1
```

### Step 4: Configure Checkout Endpoints

```bash
wp option update woocommerce_checkout_pay_endpoint "order-pay"
wp option update woocommerce_checkout_order_received_endpoint "order-received"
```

### Step 5: Test with Order Creation

```bash
wp wc shop_order create \
  --status=pending \
  --customer_id=1 \
  --line_items='[{"product_id":123,"quantity":1}]' \
  --payment_method="cod" \
  --set_paid=true \
  --user=1
```

---

## All WooCommerce wp_options Keys Reference

### Core Settings

| Option Key | Description |
|-----------|-------------|
| `woocommerce_store_address` | Street address |
| `woocommerce_store_address_2` | Address line 2 |
| `woocommerce_store_city` | City |
| `woocommerce_default_country` | Country:State (e.g., US:CA) |
| `woocommerce_store_postcode` | ZIP/postal code |
| `woocommerce_currency` | Currency code |
| `woocommerce_currency_pos` | Position: left, right, left_space, right_space |
| `woocommerce_price_thousand_sep` | Thousands separator |
| `woocommerce_price_decimal_sep` | Decimal separator |
| `woocommerce_price_num_decimals` | Number of decimals |
| `woocommerce_allowed_countries` | all, specific, all_except |
| `woocommerce_specific_allowed_countries` | Array of country codes |
| `woocommerce_default_customer_address` | base, geolocation, etc. |
| `woocommerce_calc_taxes` | yes/no |
| `woocommerce_enable_coupons` | yes/no |

### Product Settings

| Option Key | Description |
|-----------|-------------|
| `woocommerce_shop_page_id` | Shop page ID |
| `woocommerce_weight_unit` | kg, g, lbs, oz |
| `woocommerce_dimension_unit` | m, cm, mm, in, yd |
| `woocommerce_manage_stock` | yes/no |
| `woocommerce_hold_stock_minutes` | Minutes to hold stock |
| `woocommerce_notify_low_stock` | yes/no |
| `woocommerce_notify_no_stock` | yes/no |
| `woocommerce_stock_email_recipient` | Email address |
| `woocommerce_notify_low_stock_amount` | Threshold |
| `woocommerce_notify_no_stock_amount` | Threshold |
| `woocommerce_enable_reviews` | yes/no |

### Page IDs

| Option Key | Description |
|-----------|-------------|
| `woocommerce_cart_page_id` | Cart page |
| `woocommerce_checkout_page_id` | Checkout page |
| `woocommerce_myaccount_page_id` | My Account page |
| `woocommerce_terms_page_id` | Terms page |
| `woocommerce_shop_page_id` | Shop page |

### Onboarding/Setup

| Option Key | Description |
|-----------|-------------|
| `woocommerce_onboarding_profile` | JSON - onboarding state |
| `woocommerce_onboarding_dismissed` | yes - skip wizard |
| `woocommerce_task_list_hidden` | yes - hide setup tasks |
| `woocommerce_db_version` | Database version |
| `woocommerce_version` | Plugin version |
