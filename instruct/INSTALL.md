# Agent-assisted installation

Install this workflow for the agent products requested by the user.

1. Inspect the installed product version, active configuration root, existing
   global instructions, and supported personal-skill directory. Do not assume
   paths when they can be discovered locally.
2. Use `system/storage-policy.md` as the canonical always-loaded policy.
3. Preserve all unrelated instructions. Back up each file before modifying it,
   then add or update one clearly marked storage-policy block.
4. Install `skills/cross-server-experiment/` in each product's personal skill
   directory. Prefer a symlink to this canonical directory when its absolute
   path is stable; otherwise copy it.
5. Never replace an existing skill with the same name. Report the conflict and
   ask the user how to proceed.
6. Validate the resulting files, links, skill metadata, and product discovery.
   Restart the agent only when required.
7. Report every changed path and backup path. Do not run experiments, contact
   remote servers, or modify project data during installation.

