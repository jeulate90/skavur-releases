# 📚 Skavur examples

- `rootread_home_access_check.sh` — who would lose access if a home folder becomes 750, in a stated checked scope (journal counted, never printed)
- `rootread_stale_secret_copies.sh` — finds stale .env copies, checks references in a stated scope, compares with live (counts only); no reference found is not proof a copy is safe to delete
- `rootread_backup_restore_test.sh` — decrypt-and-list test of the newest gpg backup through a pipe, nothing on disk; extraction is not proven
- `rootread_receipt_secret_scan.sh` — scans stored runs for leaked secrets (masked, including quoted and multiline values)
- `build_archive_files_reversible.sh` — moves files into a root-only archive, manifest first, rollback never overwrites

Fill in CONFIGURE, have it audited, then run. The `rootread_` examples are read-only but run in the build lane as root; the archive example changes files as root. Preview is optional and never required. A completed run should end with a verified receipt; without one, the outcome is not proven.

Fixture tests (synthetic canaries only): `bash examples/tests/fixture_tests.sh`
