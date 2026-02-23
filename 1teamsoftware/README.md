# 1TeamSoftware Plugins Skills

This directory contains specialized AI agent skills for managing, configuring, and interacting with custom WordPress and WooCommerce plugins developed by [1TeamSoftware](https://1teamsoftware.com/).

## Purpose

These skills are designed to empower AI agents to precisely hook into the advanced architectures of 1TeamSoftware's products, utilizing specialized WP-CLI commands, custom REST API endpoints, and plugin-specific workflows. 

## Included Skills

- **`wp-cloudsync-master`**: Comprehensive operational guide and WP-CLI command reference for configuring and managing the WP CloudSync Master plugin. Includes workflows for seamless offloading to S3-compatible cloud storage providers.

## Usage

To use ad-hoc skills from this directory with supported AI agents, you can load them directly via `npx`:

```bash
npx skills add https://github.com/1TeamSoftware/skills --skill 1teamsoftware/<skill-name>
```

*Example:*
```bash
npx skills add https://github.com/1TeamSoftware/skills --skill 1teamsoftware/wp-cloudsync-master
```
