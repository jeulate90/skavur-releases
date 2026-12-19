# 📚 Skavur examples

> ⚠️ Under security review. Do not run these scripts until this notice is removed.

- `rootread_home_access_check.sh` — who would lose access if a home folder becomes 750
- `rootread_stale_secret_copies.sh` — finds stale .env copies, checks nothing uses them, compares with live (counts only)
- `rootread_backup_restore_test.sh` — proves the newest gpg backup decrypts and lists, through a pipe, nothing on disk
- `rootread_receipt_secret_scan.sh` — scans stored runs for leaked secrets (masked)
- `build_archive_files_reversible.sh` — moves files into a root-only archive, with automatic rollback

Fill in CONFIGURE, have it audited, then run.
