# 1TeamSoftware Skills for WordPress and WooCommerce

[![skills.sh](https://skills.sh/b/1TeamSoftware/skills)](https://skills.sh/1TeamSoftware/skills)

This is the official skills repository for [1TeamSoftware](https://1teamsoftware.com/), a software company that develops WordPress plugins and WooCommerce extensions for growing eCommerce businesses.

We build tools for merchants, agencies, and developers who need reliable WordPress and WooCommerce automation, integrations, performance improvements, and scalable store operations.

This repository contains reusable skills that help AI agents apply proven 1TeamSoftware workflows across development, operations, and support tasks.

## About 1TeamSoftware

1TeamSoftware focuses on practical plugin development for WordPress and WooCommerce stores, with products designed to improve store speed, reliability, and daily workflow efficiency.

If you are searching for WordPress plugin solutions, WooCommerce extension workflows, or eCommerce automation support, this repository is built for that use case.

Explore our products: [https://1teamsoftware.com/](https://1teamsoftware.com/)

## Available Skills

- `1teamsoftware/ai-gateway-woocommerce-mcp`: Connect Claude, ChatGPT, Cursor, Claude Code or Gemini CLI to a WooCommerce store through the AI Gateway MCP server, and change store data safely.
- `1teamsoftware/wp-cloudsync-master`: Guide and reference for 1TeamSoftware's WP CloudSync Master plugin.
- `woocommerce/woocommerce-rest-api`: Comprehensive WooCommerce REST API v3 reference and operational guide.
- `woocommerce/woocommerce-wp-cli`: Comprehensive WooCommerce WP-CLI command reference and operational guide.
- `wordpress/wordpress-wp-cli`: Comprehensive WordPress WP-CLI command reference covering all 350+ commands.
- `wordpress/gutenberg-previewer`: Quickly spin up a local WordPress Playground instance to preview Gutenberg HTML.

## Install Skills

Install skills from this repository with `npx`. The skill name is the last part of the paths above:

```bash
npx skills add https://github.com/1TeamSoftware/skills --skill <skill-name>
```

Example:

```bash
npx skills add https://github.com/1TeamSoftware/skills --skill wp-cloudsync-master
```

We will also publish these skills to [skills.sh](https://skills.sh/).

For repository-based installs and skills directory discovery, each skill must include a `SKILL.md` file with valid frontmatter (`name` and `description`).
