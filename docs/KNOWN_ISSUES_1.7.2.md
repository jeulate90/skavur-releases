# Known issues in Skavur 1.7.2

Two defects in the 1.7.2 release, and one upgrade gap, were found and proven on a reference server with signed receipts. Each one has a proven server-side mitigation below. The permanent fixes in the code are planned for the next release; until then, these mitigations restore what 1.7.2 promises.

Each mitigation is a normal Skavur build-lane script: backup first and enforced before any change (a failed or unverified backup stops the script with nothing changed), one bounded change, a self-check, and an automatic rollback if the check fails. Rollback is reported as verified only after restoration and daemon-reload are checked; otherwise the script reports rollback FAILED and manual recovery is required. Where a restart is scheduled after the script ends, scheduling is not verified completion: completion is proven only by the restart helper's log and the verification step for that mitigation. Read each script before approving it, like any other script.

---

## D-01: the audit lane can write to the host through system sockets

**What 1.7.2 promises:** the audit lane is read-only: it runs as `nobody`, with no network and no writes.

**What happens:** the sandbox blocks the network (`PrivateNetwork`) and makes the file system read-only, but it does not block Unix sockets that live in the file system. An audit script can still connect to sockets such as the system log, D-Bus, the DNS resolver, or other local services that accept connections from any user. A proof script running in the audit lane wrote a line into the host system log.

**Impact:** an approved audit script, through a bug or bad intent, can write to the host log and ask local services questions. It cannot write files or reach the network.

**Mitigation:** [`examples/mitigations/build_audit_lane_no_sockets.sh`](../examples/mitigations/build_audit_lane_no_sockets.sh)

It adds one systemd drop-in for transient services, `/etc/systemd/system/run-.service.d/50-skavur-audit-no-sockets.conf`:

```ini
[Service]
RestrictAddressFamilies=none
```

The 1.7.2 audit lane runs as a transient `run-*.service` started by `systemd-run`, so after this an audit script cannot open any socket at all. Build scripts are not affected: they do not run through `systemd-run`. The drop-in also applies to any other `systemd-run` services on the same machine; the script lists which programs have used them before making the change. It needs systemd 249 or newer for `none` (older versions get a safe fallback).

**Side effect:** `systemctl`, `busctl`, `logger`, `ss` and `ip` no longer work inside audit scripts. Check services from a `rootread_` build-lane script instead.

**How to verify:** run an audit-lane script that tries to create a socket and to send a tagged line with `logger`. Socket creation must fail (`EAFNOSUPPORT`), and a root read of the journal must not find the tagged line.

**Rollback:** remove the drop-in and run `systemctl daemon-reload`, through a Skavur script.

---

## D-02: timeout containment cannot work under the installed service unit

**What 1.7.2 promises:** a build that runs past the time limit is stopped. Containment is verified by cgroup where the server allows it; otherwise the evidence says `CHECK`.

**What happens:** 1.7.2 places each build job in its own cgroup under the runner's cgroup, so that everything the job started can be stopped and proven stopped. On the reference server, the installed service unit contains `ProtectControlGroups=true` alongside `Delegate=yes`, which mounts the cgroup tree read-only inside the runner. That line is not in the unit the 1.7.2 source writes (`skavur init --apply` writes `Delegate=yes` and `ProtectKernelTunables=true`, with no `ProtectControlGroups` line), so this is a discrepancy between the installed unit and the stock installer, proven on the reference server. Under that installed unit, job placement fails silently and Skavur falls back to tracking processes. The fallback is honest (it reports `CHECK`, never a false success), but cgroup containment does not take effect.

**Impact:** when a build hits the time limit, processes it started that escaped tracking may survive. Results are never misreported.

**Mitigation:** [`examples/mitigations/build_skavur_cgroup_rw.sh`](../examples/mitigations/build_skavur_cgroup_rw.sh)

It adds one drop-in for the runner, `/etc/systemd/system/skavur.service.d/50-skavur-cgroup-rw.conf`, that makes the runner's own cgroup subtree writable:

```ini
[Service]
ProtectControlGroups=no
ReadWritePaths=/sys/fs/cgroup/system.slice/skavur.service
```

`ProtectKernelTunables=yes` stays on. The service restart is scheduled after the script ends; that scheduling alone proves nothing. A helper then proves the subtree is writable inside the runner's own mount namespace, and rolls the change back automatically if it is not, reporting rollback verified or FAILED. Limitation, explicitly unresolved: on the reference server the parent cgroup mount (`/sys/fs/cgroup`) was also reported read-write in the runner's mount information, alongside the writable runner subtree. Exclusive subtree writability and complete cgroup isolation are therefore unproven; this mitigation restores job placement, it does not certify isolation.

**How to verify:** wait one minute, then in any build script check that `/proc/self/cgroup` ends in `/skavur.service/skavur-job-…`.

**Rollback:** remove the drop-in, run `systemctl daemon-reload`, and restart `skavur`, through a Skavur script.

---

## Upgrade gap: upgrading the binary does not update the service unit

**What happens:** `Delegate=yes` was added to the service unit in 1.7.1. A server first installed with an earlier version keeps its old unit after the binary is upgraded, because upgrading replaces the binary only.

**Check:** `grep -x 'Delegate=yes' /etc/systemd/system/skavur.service`

**Mitigation, if it is missing:** [`examples/mitigations/build_skavur_unit_delegate.sh`](../examples/mitigations/build_skavur_unit_delegate.sh) adds the one missing line exactly as `skavur init` writes it, with a verified backup and a scheduled restart. Scheduling is not verified completion: the helper must log the service active with `Delegate=yes` live, or it rolls back and reports rollback verified or FAILED. Apply it **before** the D-02 mitigation: `Delegate=yes` alone does not enable containment, but D-02 needs it.

---

## Order for a 1.7.2 server

1. Upgrade gap (only if `Delegate=yes` is missing). Wait one minute.
2. D-02. Wait one minute.
3. D-01.

## When the fixed release is installed

The next release will contain these fixes in the code. Remove the mitigation drop-ins when you install it, in the same step, so the server does not keep a manual workaround on top of the real fix.
