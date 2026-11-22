# Connecting clients

Endpoint: `https://<store>/wp-json/ai-gateway/mcp`. The owner can copy it from **Connection → Connect an AI client → MCP Server URL**.

After the client is registered, a store page opens. The user signs in as the WordPress user whose role is enabled, reviews the request, and clicks **Authorize**. Test with: "How many products do I have?"

| Client | Store must be publicly reachable on https? |
|---|---|
| Claude (claude.ai / Desktop) | Yes (or a Cloudflare Tunnel, see Connection tab) |
| ChatGPT | Yes (or OpenAI Secure MCP Tunnel) |
| Claude Code, Cursor, Gemini CLI | No; they run on the user's computer |

## Claude Code

```bash
claude mcp add --transport http --scope user ai-gateway 'https://<store>/wp-json/ai-gateway/mcp'
```

Restart Claude Code, run `/mcp`, select `ai-gateway`, then **Authenticate**. A sign-in page note that the client is "not verified" is expected for self-registered clients.

## Gemini CLI

Sign-in needs a browser on the same machine as Gemini CLI. If you are in an SSH session or a container, do not set it up there: tell the user to run these commands on their own computer (which must reach the store).

```bash
gemini mcp add --scope user --transport http ai-gateway https://<store>/wp-json/ai-gateway/mcp
```

Then inside `gemini`: `/mcp auth ai-gateway`.

## Cursor

On the Connection tab, the owner clicks **Copy Cursor config**. If `~/.cursor/mcp.json` doesn't exist, the whole copied text becomes that file; otherwise add only the new server entry under the existing `mcpServers`. Save; Cursor opens the sign-in page.

## Claude (web / Desktop)

claude.ai → Plugins → Your plugins → Add → **Add custom connector**, paste the URL. (Older accounts: Customize → Connectors; Desktop: Settings → Connectors.)

## ChatGPT

Needs a plan that allows custom MCP servers (Business, Enterprise, Edu get every tool; Pro can add and read). Workspace admins must allow *Create plugins with MCPs*. chatgpt.com → Plugins → Add → **Add custom MCP server**, paste the URL, confirm, **Create as a plugin**, authorize, install, then use `@` in a new chat.
