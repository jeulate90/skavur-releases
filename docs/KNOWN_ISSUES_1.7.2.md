# Known issues in Skavur 1.7.2: deployed-state record

This document records the actual deployed Skavur 1.7.2 state proved on a
reference server on 2026-12-21. It is documentation alignment only. It does
not publish executable mitigation scripts, certify containment, or claim
baseline certification. Permanent code fixes are separate, later work.

## Verified deployed state

- Binary: `skavur 1.7.2 linux/amd64`, SHA-256 prefix `04329391`, as
  recorded in the server audit evidence.
- Baseline report receipt `20261221-184949`: 37 passes, zero failures, and
  one warning that was subsequently resolved.
- Secret-scan disposition: both flagged matches were classified as false
  positives. The 2026-12-17 hit was Skavur's own redaction mask; the
  2026-12-19 hit was the public gpg option `--symmetric`, proven by receipt
  `20261221-190858.625472100-rootread_tokens_line_prove_01.sh`
  (`false_positive_proven`). No credential leaks were detected by the
  performed scan.
- Installed service configuration proved by receipt
  `20261221-192121.317160900-rootread_d02_unit_prove_01.sh`: the installed
  unit contains `Delegate=yes`, `ProtectKernelTunables=true`, and
  `ProtectControlGroups=true`. The `ProtectControlGroups=true` line is not
  in the unit the 1.7.2 source writes, so this is a declared deviation
  between the installed unit and the stock installer, not a proven stock
  installer defect.

- Legacy evidence log permission correction proved by receipt
  `20261221-195324.837609000`: `upgrade-171.log` mode changed from `0644`
  to `0600`, with content and owner unchanged and the same file verified.
- Latest independent baseline comparison proved by receipt
  `20261221-200006.104209500`: 35 of 35 checks passed, protected state and
  evidence metadata issues were zero, and the single unmatched done marker
  was identified as the active job itself. This comparison covers the
  observed checks only; it does not establish baseline certification or
  containment guarantees.

## D-01: audit lane and host system sockets

What 1.7.2 promises: the audit lane is read-only, runs as `nobody`, with no
network and no writes. What was proved: the sandbox blocks the network and
makes the file system read-only, but Unix sockets in the file system were
still reachable, and an audit-lane proof wrote a line into the host system
log.

Existing server-side mitigation in place on the reference server: a systemd
drop-in for transient services,
`/etc/systemd/system/run-.service.d/50-skavur-audit-no-sockets.conf`,
containing:

```ini
[Service]
RestrictAddressFamilies=none
```

Declared side effect: `systemctl`, `busctl`, `logger`, `ss`, and `ip` do
not work inside audit scripts on that server. This record describes the
deployed configuration; it is not a published procedure for other servers.

## D-02: cgroup job placement under the installed unit

What 1.7.2 promises: a build that runs past the time limit is stopped, with
cgroup containment verified where the server allows it and honest `CHECK`
evidence otherwise. What was proved: under the installed unit above, job
placement into the runner's cgroup subtree could not take effect, and
Skavur fell back to tracking processes; the fallback reporting
observed in that proof did not misreport results, but actual timeout
behaviour remains unproven.

Existing server-side mitigation in place on the reference server: a systemd
drop-in for the runner,
`/etc/systemd/system/skavur.service.d/50-skavur-cgroup-rw.conf`, containing:

```ini
[Service]
ProtectControlGroups=no
ReadWritePaths=/sys/fs/cgroup/system.slice/skavur.service
```

Receipt `20261221-192121.317160900-rootread_d02_unit_prove_01.sh` proved
the effective `ProtectControlGroups=no`, the runner subtree bind-mounted
read-write, and the parent cgroup mount (`/sys/fs/cgroup`) also reported
read-write in the runner's mount information.

## Delegate upgrade gap

`Delegate=yes` was added to the service unit in 1.7.1, and upgrading the
binary alone does not update an older installed unit. On the reference
server, `Delegate=yes` was restored on 2026-12-21, as stated in the
baseline evidence, and is present in the installed unit, as proved by the
receipt above. No separate mitigation is recorded as needed there.

## Proven and unproven

Proven, in the scopes above: the deployed binary identity, the baseline
report result, the secret-scan false-positive disposition, the installed
unit contents and declared deviation, the two existing drop-ins, the
effective cgroup mount state, the legacy log permission correction, and
the latest 35-of-35 baseline comparison in its observed-checks scope.

Unproven: exclusive runner-subtree writability, complete cgroup isolation
or containment guarantees, actual mitigation failure and rollback paths on
a real server, live CI, and overall baseline certification, which remains
pending. Nothing in this document is a security certification.
