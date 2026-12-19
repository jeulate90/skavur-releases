#!/usr/bin/env bash
# lane: build
# EXAMPLE: find stale .env backup copies, check nothing uses them, compare secrets with live (counts only)
# Generic pattern from real use. Fill in the CONFIGURE block, have it audited, then run.
# ---- CONFIGURE ----
ROOTS="CHANGE_ME"            # folders to search, e.g. "/opt/myapp /home/alice /etc"
export NOT_APP_FOLDERS="/etc"  # folders that are not app code (skip code scan), e.g. "/etc /home/alice"
# ---- refuse to run until configured ----
for v in ROOTS; do case "${!v}" in ""|*CHANGE_ME*) echo "SCRIPT FAILED - set $v in the CONFIGURE block first"; echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; exit 1;; esac; done
# rootread_ recon: stale .env backup copies .
# For each backup copy: metadata, age, open by a running process?, referenced by any
# systemd unit / cron file / app code?, and how its secret-like fields compare with the
# live .env in the same folder (counts only). Read-only. NEVER prints names, values or hashes.
set -uo pipefail
trap 'echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false; echo "SCRIPT FAILED - time limit"; exit 1' TERM
ROOTS=${ROOTS:-}
if /usr/bin/python3 -I -B - "$ROOTS" <<'PY'
import os, re, stat, sys, time, subprocess, pathlib
roots = sys.argv[1].split()
incomplete = False
def fact(s): print("FACT " + s, flush=True)
def gap(s):
    global incomplete; incomplete = True; fact(s + " INCOMPLETE")

CAND = re.compile(r"(?:^|_)(?:password|passwd|passphrase|secret|token|key|apikey|api_key|credential|"
                  r"credentials|auth|authorization|accesskey|access_key|clientsecret|privatekey|bearer|dsn|url|uri)(?:_|$)", re.I)
ASSIGN = re.compile(r"^[ \t]*(?:export[ \t]+)?([A-Za-z_][A-Za-z0-9_]*)[ \t]*=[ \t]*(.*)$")
LIMIT = 2*1024*1024

def is_backup(p):
    n = p.name
    if n == ".env" and ".codex-backups" in p.parts: return True
    if n in (".env", ".env.example") or n.endswith(".example"): return False
    if re.search(r"\.env\.(bak|before|pre|old|orig|save)", n) or re.search(r"\.env[._-]?bak", n): return True
    if n == ".env" and ".codex-backups" in p.parts: return True
    return False

def read(p):
    fd = os.open(p, os.O_RDONLY|os.O_NOFOLLOW|os.O_NONBLOCK|os.O_NOATIME)
    try:
        s = os.fstat(fd)
        if not stat.S_ISREG(s.st_mode) or s.st_size > LIMIT: raise ValueError
        with os.fdopen(fd, "rb", closefd=False) as h: return h.read(LIMIT+1)
    finally: os.close(fd)

def fields(data):
    out = {}
    for line in data.decode("utf-8", "replace").splitlines():
        if not line.strip() or line.lstrip().startswith("#"): continue
        m = ASSIGN.fullmatch(line)
        if m and CAND.search(m[1]) and m[2].strip().strip("'\""): out[m[1]] = m[2].strip()
    return out

# 1. find backup copies
found = []
for r in roots:
    base = pathlib.Path(r)
    if not base.is_dir(): fact(f"root_absent={r}"); continue
    for dirpath, dirs, files in os.walk(base):
        depth = len(pathlib.Path(dirpath).relative_to(base).parts)
        if depth >= 4: dirs[:] = []
        dirs[:] = [d for d in dirs if d not in ("node_modules", ".git", "proc", "skavur-inbox")]
        for f in files:
            p = pathlib.Path(dirpath, f)
            if is_backup(p): found.append(p)
found = sorted(set(found))
fact(f"backup_copies_found={len(found)}")

# 2. references: open fds, systemd units, cron files, app code (literal path or file name)
opened = set()
for pid in os.listdir("/proc"):
    if not pid.isdigit(): continue
    try:
        for fd in os.listdir(f"/proc/{pid}/fd"):
            try: opened.add(os.readlink(f"/proc/{pid}/fd/{fd}"))
            except OSError: pass
    except OSError: pass
units_text = b""
try:
    lu = subprocess.run(["systemctl","list-unit-files","--no-legend","--no-pager","--type=service,timer"],
                        capture_output=True, timeout=20)
    names = [l.split()[0] for l in lu.stdout.decode().splitlines() if l.strip()]
    for i in range(0, len(names), 40):
        c = subprocess.run(["systemctl","cat","--no-pager","--"]+names[i:i+40], capture_output=True, timeout=30)
        units_text += c.stdout
    fact(f"systemd_unit_files_scanned={len(names)}")
except Exception: gap("systemd_scan")
cron_text = b""
for c in ["/etc/crontab","/etc/anacrontab"] + [str(p) for d in ("/etc/cron.d","/var/spool/cron/crontabs") if os.path.isdir(d) for p in pathlib.Path(d).iterdir()]:
    try: cron_text += read(c)
    except Exception: pass
DEADLINE = time.monotonic() + 150
def late(): return time.monotonic() > DEADLINE
scan_cache = {}
def code_mentions(folder, key):
    # Read each app file once per folder (no byte concatenation), stop at the deadline.
    if folder not in scan_cache:
        files = []
        for dirpath, dirs, fs in os.walk(folder):
            dirs[:] = [d for d in dirs if d not in ("node_modules",".git",".venv","venv","__pycache__",".codex-backups","logs","data")]
            for f in fs:
                if ".env" in f or os.path.splitext(f)[1] not in (".py",".js",".ts",".sh",".json",".yml",".yaml",".toml",".service",""): continue
                files.append(os.path.join(dirpath, f))
            if late(): break
        scan_cache[folder] = files
    for path in scan_cache[folder]:
        if late(): return None
        try:
            if os.path.getsize(path) < 512*1024 and key in read(path): return True
        except Exception: pass
    return False
NO_CODE_SCAN = tuple(os.environ.get("NOT_APP_FOLDERS","/etc").split())   # not app folders: scanning them is slow and meaningless

# 3. per copy: metadata, refs, comparison with live .env (counts only)
removable = referenced = 0
now = time.time()
for p in found:
    try: s = p.lstat()
    except OSError: gap(f"stat {p}"); continue
    age = int((now - s.st_mtime) // 86400)
    meta = f"file={p} owner={s.st_uid}:{s.st_gid} mode={stat.S_IMODE(s.st_mode):04o} size={s.st_size} age_days={age}"
    refs = []
    if str(p) in opened: refs.append("open_by_process")
    pb = str(p).encode()
    if pb in units_text: refs.append("systemd_unit")
    if pb in cron_text: refs.append("cron")
    app_root = pathlib.Path(*p.parts[:p.parts.index(".codex-backups")]) if ".codex-backups" in p.parts else p.parent
    key = str(p.relative_to(app_root)) if ".codex-backups" in p.parts else p.name   # ".env" alone would match every app
    if str(app_root) in NO_CODE_SCAN or str(app_root).startswith("/etc/"): code = "app_code=not_an_app_folder"
    else:
        hit = code_mentions(str(app_root), key.encode())
        if hit is None: code = "app_code=TIMEOUT"; gap(f"app_code_scan_deadline {p}")
        else:
            code = f"app_code_mentions={'yes' if hit else 'no'}"
            if hit: refs.append("app_code_name")
    if ".codex-backups" in p.parts: live = app_root / ".env"
    else:
        m = re.match(r"(.*?\.env)(?=[._-])", p.name)   # foo.env.bak-x -> foo.env ; .env.bak -> .env
        live = p.parent / (m.group(1) if m else ".env")
    cmp = "live_env=none"
    try:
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
    else: removable += 1
    fact(f"{meta} refs={','.join(refs) or 'none'} {code} {cmp}")

fact(f"summary copies={len(found)} unreferenced={removable} referenced={referenced}")
fact("note: different_from_live / not_in_live = old secrets that may still be valid at the provider")
sys.exit(1 if incomplete else 0)
PY
then echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false
     echo "SCRIPT RAN CORRECTLY - stale env backups recon, counts only, nothing printed from contents"
else echo state_mutation_performed=false; echo restart_performed=false; echo external_send=false
     echo "SCRIPT FAILED - incomplete: see FACT lines"; exit 1; fi
