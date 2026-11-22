# Troubleshooting

First ask the owner to open **AI Gateway → Connection → Status** and fix any line that is not green (HTTPS, Publicly reachable for Claude/ChatGPT only, MCP Adapter, Abilities API, Abilities discovered > 0).

| Symptom | Likely cause | Fix |
|---|---|---|
| "MCP access not granted" on Authorize | Role not enabled | Access & Roles → switch role on → Save Changes |
| Connected, but no tools | Role has no permissions | Permissions → Read on an area → Save access policy → reconnect |
| Expected tool missing | Integration off, a single tool switched off on its card, PRO-only, or stale tool list | Check Integrations and licence; reconnect (or Revoke on OAuth Clients and connect again) |
| Tool says not allowed | Write/Delete off for that area | Permissions tab for the user's role |
| Bulk tool absent, AI edits one by one | No active PRO licence | AI Gateway → License |
| "Too many products match" | Over 500 products | Narrow by category or tag |
| Undo refuses | Change type is not reversible | Fix by hand using the Audit Log row |
| App still works after Revoke | Token not cleared | Reload OAuth Clients; Tokens must be 0, else Revoke again |
| Claude Code says it needs sign-in | Stale start-up warning | `/mcp`: if Connected, ignore; else Authenticate |

Rarer host issues (settings not saving, connections failing after an update, WP-CLI TypeError on activation): https://1teamsoftware.com/documentation/ai-gateway/troubleshooting/ai-gateway-troubleshooting/ — or the owner contacts https://1teamsoftware.com/contact-us/.
