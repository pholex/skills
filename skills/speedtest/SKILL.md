---
name: speedtest
description: "Network speed testing tool using speedtest-cli. Use this skill when the user asks to test internet speed, check network bandwidth, measure download/upload speed, or diagnose network performance. Auto-installs if not present."
---

# Speedtest Skill

## Overview

Test internet connection speed using speedtest.net infrastructure. Measures download speed, upload speed, and ping latency.

## Auto-Installation

If `speedtest` is not installed, the skill will automatically install it using:
1. **Homebrew** (macOS): `brew install speedtest-cli`
2. **pip**: `pip install speedtest-cli`
3. **apt** (Ubuntu/Debian): `sudo apt install speedtest-cli`

To check if installed: `which speedtest`

## Quick Commands

```bash
# Basic speed test
speedtest

# Simple output (just the results)
speedtest --simple

# JSON output for parsing
speedtest --json

# List nearby servers
speedtest --list

# Test against specific server
speedtest --server <SERVER_ID>
```

## Usage Scenarios

### Basic Speed Test
When user asks: "测试网速" / "check my internet speed"
```bash
speedtest --simple
```

### Detailed Test with Share Link
When user wants to share results:
```bash
speedtest --share
```

### Download Only Test
```bash
speedtest --no-upload --simple
```

### Upload Only Test
```bash
speedtest --no-download --simple
```

### JSON Output for Analysis
```bash
speedtest --json
```

## Output Interpretation

| Metric | Good | Average | Poor |
|--------|------|---------|------|
| Ping | < 20ms | 20-50ms | > 50ms |
| Download | > 100 Mbps | 25-100 Mbps | < 25 Mbps |
| Upload | > 50 Mbps | 10-50 Mbps | < 10 Mbps |

## Troubleshooting

- **Slow results**: Try a different server with `--list` then `--server <ID>`
- **Timeout errors**: Use `--timeout 30` for slower connections
- **Inconsistent results**: Run multiple tests and average the results
