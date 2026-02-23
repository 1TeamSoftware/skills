# WooCommerce WP-CLI: Complete Store Setup Guide

## Full Store Setup from Scratch

Step-by-step workflow to configure a complete WooCommerce store entirely via WP-CLI.

### Prerequisites

```bash
# Verify WP-CLI is available
wp --info

# Verify WordPress is installed
wp core is-installed

# Set admin user ID (used for all wp wc commands)
USER=1
```

---

## Step 1: Install & Activate WooCommerce

```bash
wp plugin install woocommerce --activate

# Skip the onboarding wizard
wp option update woocommerce_onboarding_profile --format=json '{"completed":true}'
wp option update woocommerce_onboarding_dismissed 'yes'
wp option update woocommerce_task_list_hidden 'yes'

# Run database setup
wp wc update
```

---

## Step 2: General Store Settings

```bash
# Store address
wp option update woocommerce_store_address "123 Main Street"
wp option update woocommerce_store_address_2 "Suite 100"
wp option update woocommerce_store_city "San Francisco"
wp option update woocommerce_default_country "US:CA"
wp option update woocommerce_store_postcode "94105"

# Currency
wp option update woocommerce_currency "USD"
wp option update woocommerce_currency_pos "left"
wp option update woocommerce_price_thousand_sep ","
wp option update woocommerce_price_decimal_sep "."
wp option update woocommerce_price_num_decimals "2"

# Selling locations
wp option update woocommerce_allowed_countries "all"

# Enable features
wp option update woocommerce_calc_taxes "yes"
wp option update woocommerce_enable_coupons "yes"

# Customer location default
wp option update woocommerce_default_customer_address "base"
```

---

## Step 3: Install Default Pages

```bash
# Auto-create cart, checkout, my account pages
wp wc tool run install_pages --user=$USER

# Or manually create pages
SHOP_ID=$(wp post create --post_type=page --post_title="Shop" --post_status=publish --porcelain)
CART_ID=$(wp post create --post_type=page --post_title="Cart" --post_status=publish --post_content="<!-- wp:woocommerce/cart -->" --porcelain)
CHECKOUT_ID=$(wp post create --post_type=page --post_title="Checkout" --post_status=publish --post_content="<!-- wp:woocommerce/checkout -->" --porcelain)
ACCOUNT_ID=$(wp post create --post_type=page --post_title="My Account" --post_status=publish --post_content="[woocommerce_my_account]" --porcelain)

wp option update woocommerce_shop_page_id $SHOP_ID
wp option update woocommerce_cart_page_id $CART_ID
wp option update woocommerce_checkout_page_id $CHECKOUT_ID
wp option update woocommerce_myaccount_page_id $ACCOUNT_ID
```

---

## Step 4: Product Settings

```bash
# Measurement units
wp option update woocommerce_weight_unit "lbs"
wp option update woocommerce_dimension_unit "in"

# Stock management
wp option update woocommerce_manage_stock "yes"
wp option update woocommerce_hold_stock_minutes "60"
wp option update woocommerce_notify_low_stock "yes"
wp option update woocommerce_notify_no_stock "yes"
wp option update woocommerce_stock_email_recipient "admin@mystore.com"
wp option update woocommerce_notify_low_stock_amount "5"
wp option update woocommerce_notify_no_stock_amount "0"
wp option update woocommerce_hide_out_of_stock_items "no"

# Reviews
wp option update woocommerce_enable_reviews "yes"
wp option update woocommerce_review_rating_verification_required "yes"
```

---

## Step 5: Tax Configuration

```bash
# Tax settings
wp option update woocommerce_prices_include_tax "no"
wp option update woocommerce_tax_based_on "shipping"
wp option update woocommerce_tax_round_at_subtotal "no"
wp option update woocommerce_tax_display_shop "excl"
wp option update woocommerce_tax_display_cart "excl"
wp option update woocommerce_tax_total_display "itemized"

# Create tax rates
wp wc tax create --country="US" --state="CA" --rate="7.25" --name="CA Tax" --shipping=true --user=$USER
wp wc tax create --country="US" --state="NY" --rate="8.00" --name="NY Tax" --shipping=true --user=$USER
wp wc tax create --country="US" --state="TX" --rate="6.25" --name="TX Tax" --shipping=true --user=$USER
wp wc tax create --country="US" --state="FL" --rate="6.00" --name="FL Tax" --shipping=true --user=$USER
wp wc tax create --country="US" --state="WA" --rate="6.50" --name="WA Tax" --shipping=true --user=$USER
```

---

## Step 6: Shipping Configuration

```bash
# Shipping classes
wp wc product_shipping_class create --name="Standard" --slug="standard" --user=$USER
wp wc product_shipping_class create --name="Heavy" --slug="heavy" --user=$USER
wp wc product_shipping_class create --name="Oversized" --slug="oversized" --user=$USER

# Zone 1: US Domestic
US_ZONE=$(wp wc shipping_zone create --name="United States" --order=1 --user=$USER --porcelain)
wp eval 'wp_set_current_user(1); $r = new WP_REST_Request("PUT","/wc/v3/shipping/zones/'$US_ZONE'/locations"); $r->set_body(json_encode([["code"=>"US","type"=>"country"]])); $r->set_header("Content-Type","application/json"); rest_do_request($r);'

# US: Flat rate
US_FLAT=$(wp wc shipping_zone_method create $US_ZONE --method_id="flat_rate" --user=$USER --porcelain)
wp wc shipping_zone_method update $US_ZONE $US_FLAT \
  --settings='{"title":"Standard Shipping","cost":"7.99","class_cost_heavy":"15.00","class_cost_oversized":"25.00","type":"class"}' --user=$USER

# US: Free shipping over $50
US_FREE=$(wp wc shipping_zone_method create $US_ZONE --method_id="free_shipping" --user=$USER --porcelain)
wp wc shipping_zone_method update $US_ZONE $US_FREE \
  --settings='{"title":"Free Shipping","requires":"min_amount","min_amount":"50.00"}' --user=$USER

# US: Local pickup
US_PICKUP=$(wp wc shipping_zone_method create $US_ZONE --method_id="local_pickup" --user=$USER --porcelain)
wp wc shipping_zone_method update $US_ZONE $US_PICKUP \
  --settings='{"title":"Store Pickup","cost":"0"}' --user=$USER

# Zone 2: Canada
CA_ZONE=$(wp wc shipping_zone create --name="Canada" --order=2 --user=$USER --porcelain)
wp eval 'wp_set_current_user(1); $r = new WP_REST_Request("PUT","/wc/v3/shipping/zones/'$CA_ZONE'/locations"); $r->set_body(json_encode([["code"=>"CA","type"=>"country"]])); $r->set_header("Content-Type","application/json"); rest_do_request($r);'
CA_FLAT=$(wp wc shipping_zone_method create $CA_ZONE --method_id="flat_rate" --user=$USER --porcelain)
wp wc shipping_zone_method update $CA_ZONE $CA_FLAT \
  --settings='{"title":"Standard International","cost":"14.99"}' --user=$USER

# Zone 3: Europe
EU_ZONE=$(wp wc shipping_zone create --name="Europe" --order=3 --user=$USER --porcelain)
wp eval 'wp_set_current_user(1); $r = new WP_REST_Request("PUT","/wc/v3/shipping/zones/'$EU_ZONE'/locations"); $r->set_body(json_encode([["code"=>"EU","type"=>"continent"]])); $r->set_header("Content-Type","application/json"); rest_do_request($r);'
EU_FLAT=$(wp wc shipping_zone_method create $EU_ZONE --method_id="flat_rate" --user=$USER --porcelain)
wp wc shipping_zone_method update $EU_ZONE $EU_FLAT \
  --settings='{"title":"International Shipping","cost":"24.99"}' --user=$USER

# Zone 0: Rest of World (already exists)
ROW_FLAT=$(wp wc shipping_zone_method create 0 --method_id="flat_rate" --user=$USER --porcelain)
wp wc shipping_zone_method update 0 $ROW_FLAT \
  --settings='{"title":"Worldwide Shipping","cost":"39.99"}' --user=$USER
```

---

## Step 7: Payment Gateways

```bash
# Enable basic gateways
wp wc payment_gateway update bacs --enabled=true --user=$USER
wp wc payment_gateway update cod --enabled=true --user=$USER

# Configure bank transfer
wp option update woocommerce_bacs_settings --format=json '{
  "enabled": "yes",
  "title": "Direct Bank Transfer",
  "description": "Make your payment directly into our bank account.",
  "instructions": "Please use your Order ID as the payment reference."
}'

# Configure Stripe (if installed)
# wp plugin install woocommerce-gateway-stripe --activate
# wp option update woocommerce_stripe_settings --format=json '{
#   "enabled": "yes",
#   "testmode": "yes",
#   "test_publishable_key": "pk_test_xxx",
#   "test_secret_key": "sk_test_xxx"
# }'
```

---

## Step 8: Email Settings

```bash
# Sender info
wp option update woocommerce_email_from_name "My Store"
wp option update woocommerce_email_from_address "orders@mystore.com"

# Email styling
wp option update woocommerce_email_base_color "#96588a"
wp option update woocommerce_email_background_color "#f7f7f7"
wp option update woocommerce_email_body_background_color "#ffffff"
wp option update woocommerce_email_text_color "#3c3c3c"

# Footer text
wp option update woocommerce_email_footer_text "{site_title} - Thank you for shopping with us"

# New order notification recipient
wp option update woocommerce_new_order_settings --format=json '{"recipient":"admin@mystore.com","enabled":"yes"}'
```

---

## Step 9: Account & Privacy

```bash
# Guest checkout
wp option update woocommerce_enable_guest_checkout "yes"

# Account creation
wp option update woocommerce_enable_signup_and_login_from_checkout "yes"
wp option update woocommerce_enable_myaccount_registration "yes"
wp option update woocommerce_registration_generate_username "yes"
wp option update woocommerce_registration_generate_password "yes"
```

---

## Step 10: Create Product Attributes

```bash
# Global attributes (used across products)
COLOR_ID=$(wp wc product_attribute create --name="Color" --slug="color" --type="select" --user=$USER --porcelain)
SIZE_ID=$(wp wc product_attribute create --name="Size" --slug="size" --type="select" --user=$USER --porcelain)
MATERIAL_ID=$(wp wc product_attribute create --name="Material" --slug="material" --type="select" --user=$USER --porcelain)

# Attribute terms
wp wc product_attribute_term create $COLOR_ID --name="Red" --slug="red" --user=$USER
wp wc product_attribute_term create $COLOR_ID --name="Blue" --slug="blue" --user=$USER
wp wc product_attribute_term create $COLOR_ID --name="Green" --slug="green" --user=$USER
wp wc product_attribute_term create $COLOR_ID --name="Black" --slug="black" --user=$USER
wp wc product_attribute_term create $COLOR_ID --name="White" --slug="white" --user=$USER

wp wc product_attribute_term create $SIZE_ID --name="S" --slug="s" --user=$USER
wp wc product_attribute_term create $SIZE_ID --name="M" --slug="m" --user=$USER
wp wc product_attribute_term create $SIZE_ID --name="L" --slug="l" --user=$USER
wp wc product_attribute_term create $SIZE_ID --name="XL" --slug="xl" --user=$USER

wp wc product_attribute_term create $MATERIAL_ID --name="Cotton" --slug="cotton" --user=$USER
wp wc product_attribute_term create $MATERIAL_ID --name="Polyester" --slug="polyester" --user=$USER
wp wc product_attribute_term create $MATERIAL_ID --name="Leather" --slug="leather" --user=$USER
```

---

## Step 11: Create Product Categories

```bash
CLOTHING_ID=$(wp wc product_cat create --name="Clothing" --user=$USER --porcelain)
wp wc product_cat create --name="T-Shirts" --parent=$CLOTHING_ID --user=$USER
wp wc product_cat create --name="Pants" --parent=$CLOTHING_ID --user=$USER
wp wc product_cat create --name="Jackets" --parent=$CLOTHING_ID --user=$USER

ELECTRONICS_ID=$(wp wc product_cat create --name="Electronics" --user=$USER --porcelain)
wp wc product_cat create --name="Phones" --parent=$ELECTRONICS_ID --user=$USER
wp wc product_cat create --name="Laptops" --parent=$ELECTRONICS_ID --user=$USER

wp wc product_cat create --name="Accessories" --user=$USER
```

---

## Step 12: Create Sample Products

```bash
# Simple product with full physical attributes
wp wc product create \
  --name="Classic T-Shirt" \
  --type=simple \
  --regular_price="24.99" \
  --sku="TSHIRT-001" \
  --weight="0.5" \
  --dimensions='{"length":"12","width":"10","height":"1"}' \
  --manage_stock=true \
  --stock_quantity=200 \
  --categories='[{"id":'$CLOTHING_ID'}]' \
  --shipping_class="standard" \
  --description="Premium cotton t-shirt for everyday wear." \
  --short_description="Classic fit cotton tee" \
  --user=$USER

# Heavy product
wp wc product create \
  --name="Industrial Widget" \
  --type=simple \
  --regular_price="149.99" \
  --sku="WIDGET-001" \
  --weight="25.0" \
  --dimensions='{"length":"24","width":"18","height":"12"}' \
  --manage_stock=true \
  --stock_quantity=50 \
  --shipping_class="heavy" \
  --tax_status="taxable" \
  --user=$USER

# Variable product
VARIABLE_ID=$(wp wc product create \
  --name="Premium Polo" \
  --type=variable \
  --description="Available in multiple sizes and colors" \
  --attributes='[{"name":"Size","options":["S","M","L","XL"],"visible":true,"variation":true},{"name":"Color","options":["Red","Blue","Black"],"visible":true,"variation":true}]' \
  --categories='[{"id":'$CLOTHING_ID'}]' \
  --user=$USER --porcelain)

# Add variations
wp wc product_variation create $VARIABLE_ID \
  --regular_price="34.99" --sku="POLO-S-RED" --weight="0.6" \
  --dimensions='{"length":"14","width":"12","height":"1"}' \
  --manage_stock=true --stock_quantity=30 \
  --attributes='[{"name":"Size","option":"S"},{"name":"Color","option":"Red"}]' \
  --user=$USER

wp wc product_variation create $VARIABLE_ID \
  --regular_price="34.99" --sku="POLO-M-BLUE" --weight="0.65" \
  --dimensions='{"length":"15","width":"13","height":"1"}' \
  --manage_stock=true --stock_quantity=25 \
  --attributes='[{"name":"Size","option":"M"},{"name":"Color","option":"Blue"}]' \
  --user=$USER

# Virtual product
wp wc product create \
  --name="Online Course: WordPress" \
  --type=simple \
  --regular_price="99.99" \
  --virtual=true \
  --user=$USER

# Downloadable product
wp wc product create \
  --name="Design Templates Pack" \
  --type=simple \
  --regular_price="19.99" \
  --virtual=true \
  --downloadable=true \
  --downloads='[{"name":"templates-v1.zip","file":"https://mystore.com/downloads/templates.zip"}]' \
  --download_limit=5 \
  --download_expiry=365 \
  --user=$USER
```

---

## Step 13: Create Coupons

```bash
# Percentage discount
wp wc shop_coupon create --code="WELCOME10" --discount_type="percent" --amount="10" \
  --description="Welcome discount" --usage_limit_per_user=1 --user=$USER

# Free shipping coupon
wp wc shop_coupon create --code="FREESHIP" --discount_type="percent" --amount="0" \
  --free_shipping=true --minimum_amount="25.00" --user=$USER

# Fixed amount coupon
wp wc shop_coupon create --code="SAVE5" --discount_type="fixed_cart" --amount="5" \
  --minimum_amount="30.00" --user=$USER
```

---

## Step 14: Set Up Webhooks (Optional)

```bash
wp wc webhook create --name="New Order" --topic="order.created" \
  --delivery_url="https://myapp.com/webhook/new-order" --secret="webhook-secret" --user=$USER

wp wc webhook create --name="Product Updated" --topic="product.updated" \
  --delivery_url="https://myapp.com/webhook/product-update" --secret="webhook-secret" --user=$USER
```

---

## Step 15: Clear Caches & Verify

```bash
# Clear all transients
wp wc tool run clear_transients --user=$USER

# Recount terms
wp wc tool run recount_terms --user=$USER

# Verify setup
wp wc product list --user=$USER --fields=id,name,type,price,stock_quantity
wp wc shipping_zone list --user=$USER
wp wc tax list --user=$USER
wp wc payment_gateway list --user=$USER --fields=id,title,enabled

echo "Store setup complete!"
```

---

## Export Configuration for Reuse

After setting up a store, export the configuration as a Blueprint:

```bash
wp wc blueprint export ./golden-store-config.json --steps="settings,plugins,theme"
```

Import into a new store:

```bash
wp wc blueprint import ./golden-store-config.json --show-messages=all
```
