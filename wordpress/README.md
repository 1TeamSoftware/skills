# WordPress Skills

This directory contains specialized AI agent skills for managing, configuring, and interacting with core WordPress installations.

## Purpose

These skills are designed to empower AI agents to perform advanced site administration, content management, and local development operations. The included workflows focus on native WordPress capabilities, including WP-CLI command structures and Gutenberg environment setups.

## Included Skills

- **`wordpress-wp-cli`**: A comprehensive reference covering over 350+ WordPress WP-CLI commands. Enables agents to perform database migrations, plugin/theme lifecycle management, user audits, and configuration deployments directly via the command line.
- **`gutenberg-previewer`**: A rapid local development tool utilizing `@wp-playground/cli`. This allows agents to instantly spin up an ephemeral WordPress Playground instance to visually preview and verify raw Gutenberg block HTML content from a text file, creating a fast iteration loop without needing a live deployment.

## Usage

To use ad-hoc skills from this directory with supported AI agents, load them directly via `npx`:

```bash
npx skills add https://github.com/1TeamSoftware/skills --skill wordpress/<skill-name>
```

*Example:*
```bash
npx skills add https://github.com/1TeamSoftware/skills --skill wordpress/wordpress-wp-cli
```
