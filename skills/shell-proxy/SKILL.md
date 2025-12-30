---
name: shell-proxy
description: "Shell proxy environment variable management tool for macOS. Use this skill when user asks to: enable/disable shell proxy, sync system proxy to shell, check proxy status, manage HTTP_PROXY/HTTPS_PROXY/ALL_PROXY environment variables, or fix CLI tools (git, curl, npm, brew) not using system proxy."
---

# Shell Proxy Skill

Manage shell proxy environment variables on macOS. Syncs system network proxy settings to shell config (.zshrc/.bashrc).

## Quick Reference

| Command | Description |
|---------|-------------|
| `enable` | Enable proxy in shell config |
| `disable` | Disable proxy in shell config |
| `status` | Show current proxy settings |
| `sync` | Sync from system network settings |

## Usage

```bash
# Run the script
./scripts/shell-proxy.sh <command>

# Or with bash
bash scripts/shell-proxy.sh <command>
```

## Commands

### Enable Proxy
Uncomment proxy exports in shell config:
```bash
bash scripts/shell-proxy.sh enable
```

### Disable Proxy
Comment out proxy exports:
```bash
bash scripts/shell-proxy.sh disable
```

### Check Status
View current proxy configuration:
```bash
bash scripts/shell-proxy.sh status
```

### Sync from System
Read system proxy settings and update shell config:
```bash
bash scripts/shell-proxy.sh sync
```

This command:
- If system proxy enabled: updates and enables shell proxy with system values
- If system proxy disabled: disables shell proxy variables

## Managed Variables

- `HTTP_PROXY` / `http_proxy`
- `HTTPS_PROXY` / `https_proxy`
- `ALL_PROXY` / `all_proxy`
- `NO_PROXY` / `no_proxy`

## Common Scenarios

### User says: "Enable proxy" / "启用代理"
```bash
bash scripts/shell-proxy.sh enable
source ~/.zshrc  # Apply changes
```

### User says: "Sync proxy" / "同步代理"
```bash
bash scripts/shell-proxy.sh sync
source ~/.zshrc  # Apply changes
```

### User says: "Check proxy status" / "查看代理状态"
```bash
bash scripts/shell-proxy.sh status
```
