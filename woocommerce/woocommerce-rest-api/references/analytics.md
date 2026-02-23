# WooCommerce REST API: Analytics (wc-analytics) Reference

The `wc-analytics` namespace provides extended analytics endpoints used by the WooCommerce Admin dashboard.
These endpoints offer richer filtering, stats aggregation, and report data compared to the basic `/wc/v3/reports` endpoints.

**Base URL:** `/wp-json/wc-analytics`

**Authentication:** Same as `/wc/v3` — use WooCommerce API keys or application passwords.

---

## Reports

### Available Report Endpoints

```
GET    /wc-analytics/reports                              - List available reports
POST   /wc-analytics/reports/{type}/export                - Export report data
GET    /wc-analytics/reports/{type}/export/{id}/status     - Check export status
```

### Revenue Stats

```
GET    /wc-analytics/reports/revenue/stats    - Revenue statistics
```

Returns aggregated revenue data with totals and intervals. Supports date range filtering.

### Orders Reports

```
GET    /wc-analytics/reports/orders           - Order-level report data
GET    /wc-analytics/reports/orders/stats     - Aggregated order statistics
```

### Products Reports

```
GET    /wc-analytics/reports/products         - Product-level report data
GET    /wc-analytics/reports/products/stats   - Aggregated product statistics
```

### Variations Reports

```
GET    /wc-analytics/reports/variations       - Variation-level report data
GET    /wc-analytics/reports/variations/stats - Aggregated variation statistics
```

### Categories Reports

```
GET    /wc-analytics/reports/categories       - Category-level report data
```

### Coupons Reports

```
GET    /wc-analytics/reports/coupons          - Coupon-level report data
GET    /wc-analytics/reports/coupons/stats    - Aggregated coupon statistics
```

### Customers Reports

```
GET    /wc-analytics/reports/customers        - Customer-level report data
GET    /wc-analytics/reports/customers/stats  - Aggregated customer statistics
```

### Taxes Reports

```
GET    /wc-analytics/reports/taxes            - Tax-level report data
GET    /wc-analytics/reports/taxes/stats      - Aggregated tax statistics
```

### Downloads Reports

```
GET    /wc-analytics/reports/downloads        - Download-level report data
GET    /wc-analytics/reports/downloads/stats  - Aggregated download statistics
```

### Stock Reports

```
GET    /wc-analytics/reports/stock            - Stock status report
GET    /wc-analytics/reports/stock/stats      - Aggregated stock statistics
```

### Performance Indicators

```
GET    /wc-analytics/reports/performance-indicators          - Get KPI data
GET    /wc-analytics/reports/performance-indicators/allowed  - List allowed indicators
```

### Report Import (Historical Data)

```
POST   /wc-analytics/reports/import           - Start historical data import
POST   /wc-analytics/reports/import/cancel     - Cancel import
POST   /wc-analytics/reports/import/delete     - Delete imported data
GET    /wc-analytics/reports/import/status     - Check import status
GET    /wc-analytics/reports/import/totals     - Get import totals
```

---

## Leaderboards

```
GET    /wc-analytics/leaderboards              - Get all leaderboards
GET    /wc-analytics/leaderboards/{type}       - Get specific leaderboard
GET    /wc-analytics/leaderboards/allowed      - List allowed leaderboards
```

Available leaderboard types: customers, coupons, categories, products.

---

## Analytics Data Endpoints

### CRUD Resources (Analytics-Enhanced)

The analytics namespace mirrors several `/wc/v3` CRUD endpoints with additional analytics-specific fields:

```
GET/POST      /wc-analytics/products                    - List/Create products
GET/PUT/DEL   /wc-analytics/products/{id}               - Get/Update/Delete product
POST          /wc-analytics/products/{id}/duplicate      - Duplicate product
POST          /wc-analytics/products/batch               - Batch operations

GET/POST      /wc-analytics/orders                      - List/Create orders
GET/PUT/DEL   /wc-analytics/orders/{id}                 - Get/Update/Delete order
POST          /wc-analytics/orders/batch                 - Batch operations

GET/POST      /wc-analytics/coupons                     - List/Create coupons
GET/PUT/DEL   /wc-analytics/coupons/{id}                - Get/Update/Delete coupon
POST          /wc-analytics/coupons/batch                - Batch operations

GET/POST      /wc-analytics/taxes                       - List/Create taxes
GET/PUT/DEL   /wc-analytics/taxes/{id}                  - Get/Update/Delete tax
POST          /wc-analytics/taxes/batch                  - Batch operations
```

### Product Sub-Resources (Analytics)

```
GET/POST      /wc-analytics/products/attributes              - Attributes
GET/PUT/DEL   /wc-analytics/products/attributes/{id}
GET           /wc-analytics/products/attributes/{slug}       - Get by slug
GET           /wc-analytics/products/attributes/{slug}/terms - Terms by slug
POST          /wc-analytics/products/attributes/batch

GET/POST      /wc-analytics/products/attributes/{id}/terms        - Attribute terms
GET/PUT/DEL   /wc-analytics/products/attributes/{id}/terms/{id}
POST          /wc-analytics/products/attributes/{id}/terms/batch

GET/POST      /wc-analytics/products/categories              - Categories
GET/PUT/DEL   /wc-analytics/products/categories/{id}
POST          /wc-analytics/products/categories/batch

GET/POST      /wc-analytics/products/reviews                 - Reviews
GET/PUT/DEL   /wc-analytics/products/reviews/{id}
POST          /wc-analytics/products/reviews/batch

GET/POST      /wc-analytics/products/{id}/variations         - Variations
GET/PUT/DEL   /wc-analytics/products/{id}/variations/{id}
POST          /wc-analytics/products/{id}/variations/batch
POST          /wc-analytics/products/{id}/variations/generate
```

### Analytics-Only Endpoints

```
GET    /wc-analytics/products/count-low-in-stock     - Count low-stock products
GET    /wc-analytics/products/low-in-stock           - List low-stock products
GET    /wc-analytics/products/suggested-products     - Get suggested products
GET    /wc-analytics/variations                       - List all variations (cross-product)
```

### Customers (Analytics)

```
GET    /wc-analytics/customers              - List customers (analytics view)
GET    /wc-analytics/customers/{id}         - Get customer
```

### Data Endpoints

```
GET    /wc-analytics/data                            - List data resources
GET    /wc-analytics/data/countries                  - List countries
GET    /wc-analytics/data/countries/{code}           - Get country
GET    /wc-analytics/data/countries/locales          - Get country locales
GET    /wc-analytics/data/download-ips               - List download IP addresses
```

### Settings (Analytics)

```
GET    /wc-analytics/settings/{group_id}                    - List group settings
GET    /wc-analytics/settings/{group_id}/{id}               - Get setting
PUT    /wc-analytics/settings/{group_id}/{id}               - Update setting
POST   /wc-analytics/settings/{group_id}/batch              - Batch update
```

### Admin Notes

```
GET    /wc-analytics/admin/notes                                              - List notes
GET    /wc-analytics/admin/notes/{id}                                         - Get note
PUT    /wc-analytics/admin/notes/{id}                                         - Update note
DEL    /wc-analytics/admin/notes/delete/{id}                                  - Delete note
DEL    /wc-analytics/admin/notes/delete/all                                   - Delete all notes
PUT    /wc-analytics/admin/notes/update                                       - Batch update notes
PUT    /wc-analytics/admin/notes/{note_id}/action/{action_id}                 - Trigger note action
PUT    /wc-analytics/admin/notes/experimental-activate-promo/{promo_note_name} - Activate promo
GET    /wc-analytics/admin/notes/tracker/{note_id}/user/{user_id}             - Get note tracker
```

---

## Common Report Query Parameters

Most report endpoints support these filters:

| Parameter | Type | Description |
|-----------|------|-------------|
| `before` | string | Limit to data before ISO8601 date |
| `after` | string | Limit to data after ISO8601 date |
| `interval` | string | Time grouping: hour, day, week, month, quarter, year |
| `per_page` | integer | Results per page (default: 10) |
| `page` | integer | Current page (default: 1) |
| `order` | string | asc or desc |
| `orderby` | string | Field to sort by |

### Example: Get Revenue Stats

```bash
curl -X GET "https://example.com/wp-json/wc-analytics/reports/revenue/stats?after=2024-01-01T00:00:00&before=2024-12-31T23:59:59&interval=month" \
  -u consumer_key:consumer_secret
```

### Example: Get Top Products

```bash
curl -X GET "https://example.com/wp-json/wc-analytics/reports/products?orderby=items_sold&order=desc&per_page=10&after=2024-01-01T00:00:00" \
  -u consumer_key:consumer_secret
```

### Example: Get Customer Stats

```bash
curl -X GET "https://example.com/wp-json/wc-analytics/reports/customers/stats?after=2024-01-01T00:00:00" \
  -u consumer_key:consumer_secret
```

### Example: Export Orders Report

```bash
# Start export
curl -X POST "https://example.com/wp-json/wc-analytics/reports/orders/export" \
  -u consumer_key:consumer_secret \
  -H "Content-Type: application/json" \
  -d '{"after": "2024-01-01T00:00:00", "before": "2024-12-31T23:59:59"}'

# Check status
curl -X GET "https://example.com/wp-json/wc-analytics/reports/orders/export/{export_id}/status" \
  -u consumer_key:consumer_secret
```

---

## Key Differences: wc/v3 vs wc-analytics

| Feature | `/wc/v3` | `/wc-analytics` |
|---------|----------|-----------------|
| Purpose | CRUD operations | Analytics + enhanced CRUD |
| Reports | Basic (sales, top sellers, totals) | Comprehensive (stats, intervals, exports) |
| Products | Standard fields | + low-in-stock, suggested |
| Customers | Standard fields | + analytics view, download IPs |
| Attributes | By ID only | + by slug lookup |
| Variations | Per-product only | + cross-product listing |
| Admin Notes | Not available | Full CRUD + actions |
| Leaderboards | Not available | Customers, products, categories, coupons |
| Data Import | Not available | Historical data import/export |

**Recommendation:** Use `/wc/v3` for standard CRUD operations and third-party integrations. Use `/wc-analytics` for dashboard-style analytics, reporting, and admin features.
