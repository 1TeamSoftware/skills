---
name: ai-gateway-woocommerce-mcp
description: "Connect an AI agent to a WooCommerce or WordPress store through the AI Gateway MCP server plugin, then read and change store data safely. Use when the user wants Claude, Claude Code, ChatGPT, Cursor, Gemini CLI or another MCP client to manage a WooCommerce store through MCP (products, orders, coupons, prices, stock, posts, pages, SEO fields); when they mention AI Gateway, a WooCommerce MCP server, /wp-json/ai-gateway/mcp, or an ai-gateway MCP server; or when an AI Gateway connection fails (no tools, not allowed, sign-in problems). Not for plain WooCommerce REST API or WP-CLI work."
---

# AI Gateway: WooCommerce MCP server

AI Gateway is a WordPress plugin by 1TeamSoftware. It exposes a store as an MCP server at:

```
https://<store>/wp-json/ai-gateway/mcp
```

Clients sign in with OAuth on the store, as a WordPress user. Every tool call is then checked against that user's role permissions. The tool list is discovered at runtime; never assume a tool exists until it appears in the client's tool list.

## 1. Connect

If the `ai-gateway` server is not connected yet, register it with the user's client and let them sign in. Commands and per-client notes: [references/connect.md](references/connect.md).

The store owner must first have done these in wp-admin, under **1TeamSoftware → AI Gateway**. If a step is missing, tell the user which tab to open; you cannot do it for them:

1. **Connection → Status**: *MCP Adapter* is Active.
2. **Access & Roles**: their role is switched on, then **Save Changes**.
3. **Permissions**: the role has Read (and Write where needed) on the areas you will use, then **Save access policy**.
4. **Integrations**: the WordPress / WooCommerce (or other) integration is on, then **Save integrations**.

After any change to steps 2–4 the client must reconnect to see new tools.

## 2. Work safely

- **Read before you write.** Fetch the current values and show them before changing anything.
- **Confirm every change.** Before any write or delete, list the exact items (IDs/names), the field and old → new value (for prices: regular or sale), and get the user's go-ahead. For deletes, say whether it is trash or permanent.
- **Bulk changes (PRO, up to 500 products per request): count first.** Run the dry run, report how many products match, and apply only after the user agrees with that number. Afterwards report changed / skipped / failed counts and read back a few products. If some failed, never re-run the same percentage change; it would apply twice to the ones that succeeded. Retry only the failed IDs. Bulk changes have no Undo, so suggest one-at-a-time edits when the user wants that.
- **Respect refusals.** A "not allowed" error is the store's permission policy, not a bug. Do not try to reach the same result through another tool; stop and tell the user which row and switch in the Permissions tab controls it (e.g. *products → Delete*).
- **Prefer narrow scopes.** Filter by category, tag or IDs instead of "all products".

## 3. Check and recover

- Every call is recorded in **AI Gateway → Audit Log** (when logging is on), with the user, app, tool and the item changed. Point the user there to review what you did.
- **Undo (PRO)** reverses single edits to existing items from the Audit Log, or when asked through the AI. It does not cover creations, permanent deletes, bulk edits, payments, refunds, sent emails, or the orders, customers, users, categories/tags, shipping, settings and plugins areas. Before such a change, warn that AI Gateway cannot undo it automatically. Store data may be corrected by hand, but payments, refunds and sent emails can have effects outside the store that cannot be reversed. Call it permanent only for those and for permanent deletes.

## 4. When something fails

Use [references/troubleshooting.md](references/troubleshooting.md) to map the symptom to its fix.

## Free vs PRO

Free: WordPress content, WooCommerce products, orders, coupons, shipping, payments and reports, ACF, Google Site Kit, the Audit Log. PRO adds users and site settings, store settings, customers and taxes, bulk edits, Undo, WooCommerce Subscriptions and AutomateWoo. If a needed tool is missing and it is a PRO feature, say so instead of working around it.

Documentation: https://1teamsoftware.com/documentation/ai-gateway/ · Reference: https://github.com/1TeamSoftware/docs/tree/main/plugins/ai-gateway
