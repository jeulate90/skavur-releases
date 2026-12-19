#!/usr/bin/env bash
# lane: build
# EXAMPLE: find stale .env backup copies, check references in a stated scope, compare secrets with live (counts only)
# Generic pattern from real use. Fill in the CONFIGURE block, have it audited, then run.
# ---- CONFIGURE ----
ROOTS="CHANGE_ME"            # folders to search, e.g. "/opt/myapp /home/alice /etc"
export NOT_APP_FOLDERS="/etc"  # folders that are not app code (skip code scan), space separated
CRON_PATHS="/etc/crontab /etc/anacrontab /etc/cron.d /var/spool/cron/crontabs"
PROC_ROOT="/proc"
# ---- refuse to run until configured ----
for v in ROOTS CRON_PATHS PROC_ROOT; do case "${!v}" in ""|*CHANGE_ME*) echo "SCRIPT FAILED - set $v in the CONFIGURE block first"; echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; exit 1;; esac; done
# rootread_ recon: stale .env backup copies.
# For each backup copy: metadata, age, open by a running process?,
# referenced by any systemd unit / cron file / app code in the checked
# scope?, and how its secret-like fields compare with the live .env in
# the same folder (counts only). Read-only. NEVER prints values or hashes.
# "No reference found" means none in the checked scope only; it is not
# proof a copy is safe to delete. Any failed inspection is INCOMPLETE.
set -uo pipefail
trap 'echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; echo "SCRIPT FAILED - time limit"; exit 1' TERM
if /usr/bin/python3 -I -B - "$ROOTS" "$CRON_PATHS" "$PROC_ROOT" <<'PY'
import os, re, stat, sys, time, subprocess, pathlib
roots = sys.argv[1].split()
cron_paths = sys.argv[2].split()
proc_root = sys.argv[3]
incomplete = False
def fact(s): print("FACT " + s, flush=True)
def gap(s):
    global incomplete; incomplete = True; fact(s + " INCOMPLETE")

CAND = re.compile(r"(?:^|_)(?:password|passwd|passphrase|secret|token|key|apikey|api_key|credential|"
                  r"credentials|auth|authorization|accesskey|access_key|clientsecret|privatekey|bearer|dsn|url|uri)(?:_|$)", re.I)
ASSIGN = re.compile(r"^[ \t]*(?:export[ \t]+)?([A-Za-z_][A-Za-z0-9_]*)[ \t]*=[ \t]*(.*)$")
LIMIT = 2*1024*1024
BACKUP_DIR = re.compile(r"^(backups?|archive|old|\.bak)$|backup", re.I)

def backup_root(p):
    # .env inside a generic backup/archive folder: app root is above it.
    if p.name != ".env": return None
    for i, part in enumerate(p.parts[:-1]):
        if BACKUP_DIR.search(part):
            return pathlib.Path(*p.parts[:i]) if i else pathlib.Path("/")
    return None

def is_backup(p):
    n = p.name
    if n in (".env.example",) or n.endswith(".example"): return False
    if backup_root(p) is not None: return True
    if n == ".env": return False
    if re.search(r"\.env\.(bak|backup|before|pre|old|orig|save|swp)$", n): return True
    if re.search(r"\.env[._-]?bak", n): return True
    if re.search(r"\.env[._-]\d{8}", n): return True
    if n.endswith(".env~"): return True
    return False

def read(p):
    fd = os.open(p, os.O_RDONLY|os.O_NOFOLLOW|os.O_NONBLOCK)
    try:
        s = os.fstat(fd)
        if not stat.S_ISREG(s.st_mode) or s.st_size > LIMIT: raise ValueError("not regular or too large")
        with os.fdopen(fd, "rb", closefd=False) as h: return h.read(LIMIT+1)
    finally: os.close(fd)

def fields(data):
    out = {}
    for line in data.decode("utf-8", "replace").splitlines():
        if not line.strip() or line.lstrip().startswith("#"): continue
        m = ASSIGN.fullmatch(line)
        if m and CAND.search(m[1]):
            v = m[2].strip()
            if len(v) >= 2 and v[0] == v[-1] and v[0] in "'\"": v = v[1:-1]
            if v: out[m[1]] = v
    return out

# 1. find backup copies. A missing root or an unreadable folder is
# incomplete, never "none found".
found = []
for r in roots:
    base = pathlib.Path(r)
    if not base.is_dir():
        gap(f"root_absent={r}"); continue
    def onerr(e, r=r): gap(f"walk_error root={r} path={e.filename}")
    for dirpath, dirs, files in os.walk(base, onerror=onerr):
        depth = len(pathlib.Path(dirpath).relative_to(base).parts)
        if depth >= 4 and dirs:
            fact(f"depth_limit=4 at={dirpath} (deeper folders not searched)")
            dirs[:] = []
        dirs[:] = [d for d in dirs if d not in ("node_modules", ".git", "proc", "skavur-inbox")]
        for f in files:
            p = pathlib.Path(dirpath, f)
            if is_backup(p): found.append(p)
found = sorted(set(found))
fact(f"backup_copies_found={len(found)} scope=max_depth_4 excluded_dirs=node_modules,.git,proc,skavur-inbox")

# 2. references: open fds, systemd units, cron files, app code.
opened = set()
try:
    pids = [p for p in os.listdir(proc_root) if p.isdigit()]
except OSError:
    pids = []; gap(f"proc_unreadable={proc_root}")
for pid in pids:
    fd_dir = os.path.join(proc_root, pid, "fd")
    try:
        fds = os.listdir(fd_dir)
    except OSError:
        if os.path.isdir(os.path.join(proc_root, pid)): gap(f"proc_fd_unreadable pid={pid}")
        continue
    for fd in fds:
        try: opened.add(os.readlink(os.path.join(fd_dir, fd)))
        except FileNotFoundError: pass  # fd closed during scan; snapshot
        except OSError:
            # Permission-denied or otherwise failed inspection is
            # incomplete, never silently ignored: an open copy could
            # be missed and reported as unreferenced.
            gap(f"proc_fd_inspection_failed pid={pid}"); break
units_text = b""
try:
    lu = subprocess.run(["systemctl","list-unit-files","--no-legend","--no-pager","--type=service,timer"],
                        capture_output=True, timeout=20)
    if lu.returncode != 0:
        gap("systemd_list_failed")
        names = []
    else:
        names = [l.split()[0] for l in lu.stdout.decode("utf-8","replace").splitlines() if l.strip()]
    for i in range(0, len(names), 40):
        c = subprocess.run(["systemctl","cat","--no-pager","--"]+names[i:i+40], capture_output=True, timeout=30)
        if c.returncode != 0: gap(f"systemd_cat_failed batch={i//40}")
        units_text += c.stdout
    fact(f"systemd_unit_files_scanned={len(names)}")
except Exception:
    gap("systemd_scan")
cron_text = b""
for c in cron_paths:
    p = pathlib.Path(c)
    if p.is_dir():
        try: entries = sorted(p.iterdir())
        except OSError: gap(f"cron_dir_unreadable={c}"); continue
        for e in entries:
            if e.is_dir(): continue
            try: cron_text += read(e)
            except Exception: gap(f"cron_file_unreadable={e}")
    elif p.exists():
        try: cron_text += read(p)
        except Exception: gap(f"cron_file_unreadable={c}")
    # absent cron path is normal, not a gap
DEADLINE = time.monotonic() + 150
def late(): return time.monotonic() > DEADLINE
scan_cache = {}
def code_mentions(folder, keys):
    # Returns (hit, unknown). hit: a key appears. unknown: part of the
    # folder could not be checked (deadline, unreadable or oversized
    # file, walk error) -> incomplete even when a hit was found.
    if folder not in scan_cache:
        files = []; unknown = False
        def onerr(e): 
            nonlocal unknown; unknown = True
        for dirpath, dirs, fs in os.walk(folder, onerror=onerr):
            dirs[:] = [d for d in dirs if d not in ("node_modules",".git",".venv","venv","__pycache__","logs","data")
                       and not BACKUP_DIR.search(d)]
            for f in fs:
                if ".env" in f: continue
                files.append(os.path.join(dirpath, f))
            if late(): unknown = True; break
        scan_cache[folder] = (files, unknown)
    files, unknown = scan_cache[folder]
    hit = False
    for path in files:
        if late(): return hit, True
        try:
            if os.path.getsize(path) >= 512*1024:
                unknown = True; continue
            data = read(path)
        except Exception:
            unknown = True; continue
        if any(k in data for k in keys): hit = True
    return hit, unknown
NO_CODE_SCAN = tuple(os.environ.get("NOT_APP_FOLDERS","/etc").split())

# 3. per copy: metadata, refs, comparison with live .env (counts only)
no_refs = referenced = unknown_refs = 0
now = time.time()
for p in found:
    try: s = p.lstat()
    except OSError: gap(f"stat {p}"); unknown_refs += 1; continue
    age = int((now - s.st_mtime) // 86400)
    meta = f"file={p} owner={s.st_uid}:{s.st_gid} mode={stat.S_IMODE(s.st_mode):04o} size={s.st_size} age_days={age}"
    refs = []; unknown = False
    if str(p) in opened: refs.append("open_by_process")
    pb = str(p).encode()
    if pb in units_text: refs.append("systemd_unit")
    if pb in cron_text: refs.append("cron")
    broot = backup_root(p)
    app_root = broot if broot is not None else p.parent
    rel = str(p.relative_to(app_root)) if broot is not None else p.name
    keys = [pb, rel.encode(), p.name.encode()] if p.name != ".env" else [pb, rel.encode()]
    if any(str(app_root) == d or str(app_root).startswith(d.rstrip("/") + "/") for d in NO_CODE_SCAN if d):
        code = "app_code=not_scanned_configured"
        unknown = True
    else:
        hit, scan_unknown = code_mentions(str(app_root), keys)
        if scan_unknown:
            unknown = True; gap(f"app_code_scan_incomplete {p}")
        code = f"app_code_mentions={'yes' if hit else 'no'}" + ("_partial" if scan_unknown else "")
        if hit: refs.append("app_code_name")
    live = app_root / ".env" if broot is not None else None
    if live is None:
        m = re.match(r"(.*?\.env)(?=[._-])", p.name)
        live = p.parent / (m.group(1) if m else ".env")
    cmp = "live_env=none"
    try:
        if stat.S_ISLNK(s.st_mode): raise ValueError("symlink")
        b = fields(read(p))
        if live.exists():
            l = fields(read(live))
            same = sum(1 for k,v in b.items() if l.get(k) == v)
            diff = sum(1 for k,v in b.items() if k in l and l[k] != v)
            gone = sum(1 for k in b if k not in l)
            cmp = f"secret_fields={len(b)} same_as_live={same} different_from_live={diff} not_in_live={gone}"
        else: cmp = f"secret_fields={len(b)} live_env=absent"
    except Exception: cmp = "compare=UNREADABLE"; gap(f"compare {p}")
    if refs: referenced += 1
    elif unknown: unknown_refs += 1
    else: no_refs += 1
    fact(f"{meta} refs={','.join(refs) or 'none_in_checked_scope'} {code} {cmp}")

fact(f"summary copies={len(found)} referenced={referenced} no_reference_found_in_checked_scope={no_refs} unknown={unknown_refs}")
fact("note: no_reference_found_in_checked_scope is not proof a copy is safe to delete")
fact("note: different_from_live / not_in_live = old secrets that may still be valid at the provider")
sys.exit(1 if incomplete else 0)
PY
then echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false
     echo "SCRIPT RAN CORRECTLY - stale env backups recon, counts only, nothing printed from contents"
else echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false
     echo "SCRIPT FAILED - incomplete: see FACT lines"; exit 1; fi
