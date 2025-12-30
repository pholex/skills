# User Defined Skills

User defined skills collection for Claude Code.

## Installation

```bash
# 1. Add local marketplace
/plugin marketplace add /path/to/skills

# 2. Install plugin
/plugin install nexusdeep-agent-skills
```

## Skills

| Skill | Description |
|-------|-------------|
| hello-world | 简单问候演示 skill |
| shell-proxy | Shell 代理环境变量管理工具 (macOS) |
| speedtest | 网络测速工具 |

## Structure

```
.
├── .claude-plugin/
│   └── marketplace.json
├── README.md
└── skills/
    ├── hello-world/
    │   └── SKILL.md
    ├── shell-proxy/
    │   ├── SKILL.md
    │   └── scripts/
    │       └── shell-proxy.sh
    └── speedtest/
        ├── SKILL.md
        └── scripts/
            └── speedtest.sh
```
