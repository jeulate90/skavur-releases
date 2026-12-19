> Target specification for v1.8. Licensing enforcement and commands described here are not available in v1.7.2.

# 📜 Skavur licence format 1.8

Envelope: {"payload":"<base64 JSON>","key_id":"...","sig":"<base64>"}
Ed25519 over raw payload bytes. Binary holds list of public keys for rotation. Private signing key offline, never repo/CI.

Payload: version, licence_id, team_id, tier team|fleet, approval_public_key, server_limit (0=unlimited), operator_count (Fleet only), features [], issued_at, expires_at, updates_until.

Free: no licence file. 1 operator, 2 servers, every feature, forever.
Team: €149/operator/year, unlimited servers, required when second approver signs same server. One licence per operator bound to own approval key, grouped by team_id.
Fleet: custom, later.

Lapse: binary built on/before updates_until keeps Team limits forever. Newer binaries fall back to free limits. Registered servers keep working; cannot add beyond limit. Emergency lane skips licence checks.

Enforcement: PC client checks own operator licence. Server runner enforces second-approver rule. `skavur license release` frees slot, logged in ledger. Offline honest-customer enforcement by design.

Implementation notes: release date compiled into binary via ldflags for updates_until comparison, never file timestamp or local clock. `version` means licence format version, start at 1.
