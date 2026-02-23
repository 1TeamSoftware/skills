# WooCommerce Skills

This directory contains specialized AI agent skills for managing, configuring, and integrating with WooCommerce stores.

## Purpose

These skills are designed to empower AI agents to perform complex eCommerce operations, acting as a deep reference for WooCommerce’s core functionalities. They provide structured workflows for both REST API interactions (server-to-server) and WP-CLI administration.

## Included Skills

- **`woocommerce-rest-api`**: A definitive reference for WooCommerce REST API v3. Allows agents to perform full CRUD operations on products, handle order fulfillment, configure complex shipping/tax rules, and extract advanced reporting via the `wc-analytics` namespace.
- **`woocommerce-wp-cli`**: A complete operational guide for WooCommerce WP-CLI commands. Enables agents to manage store operations natively via the terminal, handle HPOS migrations, manage product attributes, and execute automated deployment blueprints.

## Usage

To use ad-hoc skills from this directory with supported AI agents, load them directly via `npx`:

```bash
npx skills add https://github.com/1TeamSoftware/skills --skill woocommerce/<skill-name>
```

*Example:*
```bash
npx skills add https://github.com/1TeamSoftware/skills --skill woocommerce/woocommerce-rest-api
```
