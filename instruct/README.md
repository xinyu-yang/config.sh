# Agent workflow configuration

This directory is the reproducible source for the storage and cross-server
experiment workflow.

## Contents

- `system/storage-policy.md`: short, always-loaded storage rules.
- `skills/cross-server-experiment/`: detailed staging, execution, collection,
  and verification workflow with deterministic helper scripts.
- `INSTALL.md`: safe installation requirements for an agent to follow.

## Install

Ask your agent:

```text
Read /ssd/xinyu/config.sh/instruct/INSTALL.md and install this workflow for
Codex and Claude Code. Inspect the existing configuration first and preserve it.
```

The agent must discover the active configuration, create backups, preserve
unrelated instructions, install the skill, and verify discovery.

The backup root is intentionally not defined here. Configure it separately;
`shared_tmp` must never be used as backup storage.
