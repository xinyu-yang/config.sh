# Storage and multi-server policy

- Treat `/ssd/xinyu/` as the authoritative development workspace. Keep source,
  scripts, configurations, manifests, final results, and irreplaceable data there.
- Use `/mnt/gluster_dcpu/xinyu/shared_tmp/` only for temporary cross-server
  staging. It is not a backup or source of truth.
- Use a separate, explicitly configured location for backups. If its path is
  unknown, ask; never infer that `shared_tmp` is the backup location.
- Large downloadable or reproducible artifacts may live only in `shared_tmp`
  when the SSD project retains exact reproduction scripts, versions, checksums,
  and instructions.
- Never place credentials or secrets in shared storage.
- Do not initiate remote or costly multi-server execution unless requested.
- When remote execution is requested, use the `cross-server-experiment` skill.
- Use unique run directories and per-host output paths. Treat staged inputs and
  code as immutable after a run starts.
- After a run, verify and copy necessary results, logs, and metadata back into a
  new run-specific directory in the SSD project. Never overwrite silently.
- Ask before deleting shared or remote data or using destructive synchronization
  options such as `rsync --delete`.

