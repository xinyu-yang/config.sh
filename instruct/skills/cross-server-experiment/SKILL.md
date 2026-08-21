---
name: cross-server-experiment
description: Stage, execute, and collect reproducible experiments across SSH-accessible servers sharing /mnt/gluster_dcpu/xinyu/shared_tmp. Use when the user asks to run, distribute, benchmark, scale, or resume code on gpu08, gpu11, gpu12, gpu13, or other servers, or to transfer experiment inputs and results through shared_tmp. Do not use for single-host local runs or durable backups.
---

# Cross-server experiment

Use `/ssd/xinyu/` as the authoritative workspace and
`/mnt/gluster_dcpu/xinyu/shared_tmp/` only as temporary cross-server staging.

## Prepare

1. Confirm that remote execution was requested and identify the project, hosts,
   command, inputs, expected outputs, and completion criteria.
2. Verify SSH access, the shared mount, available disk space, and required
   accelerators before transferring data.
3. Inspect the project state. Record the Git commit, dirty status, dependency
   lockfiles, configuration, and exact command. Do not require a commit, but
   preserve any necessary uncommitted or untracked files.
4. Resolve scripts relative to this `SKILL.md`. Run `scripts/init_run.sh` with
   the authoritative project path to create an isolated run directory.

## Stage and run

1. Use the generated layout:

   ```text
   <shared_tmp>/<project>/<run_id>/
   ├── code/
   ├── inputs/
   ├── outputs/<host>/
   ├── logs/<host>/
   └── metadata/
   ```

2. Copy only required code and inputs. Prefer a Git archive or an explicit
   `rsync -a` file list. Never use `--delete` and never stage secrets.
3. Keep staged code and inputs immutable after workers start.
4. For I/O-heavy work, copy hot files from shared staging to a run-specific
   directory on each server's local SSD and execute there.
5. Make each host write to its own output and log directories. Never let
   multiple hosts write the same file.
6. Store large downloadable or reproducible artifacts only in shared staging
   when the SSD project contains the exact download or generation script,
   version, checksum, and instructions.

## Collect and verify

1. Check exit status and expected outputs on every host. Preserve failure logs
   and partial results.
2. Run `scripts/collect_run.sh` to copy outputs, logs, and metadata into a new
   run-specific directory in the authoritative SSD project. The script refuses
   overwrites and records checksums.
3. Copy only necessary results. Leave reproducible caches or weights in shared
   staging unless the user requests otherwise.
4. Report the run ID, hosts, shared path, SSD result path, failures, and omitted
   large artifacts.
5. Remove remote scratch or shared staging only after successful collection
   and explicit approval. Never treat `shared_tmp` as backup storage.

