# bluestacks-root-bindmount

Editable `/system/bin` on a BlueStacks guest (macOS), surviving reboots,
without touching any system image.

## What it does

1. Mirrors `/system/bin` into `/data/local/system_bin` (once).
2. Bind-mounts that mirror back over `/system/bin` on demand.

After the mount is up, editing anything in `/system/bin` edits the mirror on
`/data` — persistent, and never writes to the read-only `/system` image or the
host-side ramdisk.

## Requirements

- BlueStacks (tested on BlueStacks Air for macOS, x86_64 guest) with **root
  enabled** — root comes from the bstk binary at `/system/xbin/bstk/su`.
- `adb` on your machine: `brew install --cask android-platform-tools`.
- macOS (the `.command` shortcut is Finder-double-click; the scripts are plain
  POSIX sh).

## One-time setup

```sh
git clone git@github.com:ParthPatel2000/-bluestacks-root-bindmount-macos.git
cd -bluestacks-root-bindmount-macos
./setup.sh
```

Setup checks root, mirrors `/system/bin`, replaces the mirror's `su` with a
symlink to `/system/xbin/bstk/su`, installs the mount script, and applies the
first mount. Output ends with `uid=0(root)`.

After a BlueStacks update resets `/data`, re-run `./setup.sh --force`
(this deletes the mirror and your edits, then re-mirrors).

## Daily use

Double-click `get-root.command` (or copy it to your Desktop). A Terminal
window opens; root is ready when it prints `uid=0(root)`. Run it again after
every guest reboot — the mount does not survive reboots by design.

## How it works

```
/data/local/system_bin/   ← mirror of /system/bin (lives on /data, writable)
        │  bind mount
        ▼
/system/bin               ← guest sees the mirror; edits persist
```

The mount script is idempotent: it peels any previous bind layer, then mounts
only if none is present — repeated runs never stack mounts.

## Gotchas (learned the hard way)

- **Always use the absolute path `/system/xbin/bstk/su`.** Bare `su` only
  resolves while the bind mount is up, and the real `/system/bin/su` is not
  guaranteed to exist at boot.
- **`/system/xbin/bstk` is mode `0111`** — execute-only, so `ls` inside it
  fails. Normal; the full path still executes.
- **BlueStacks recomposes `/system` per boot** — anything written directly to
  `/system` can vanish on the next reboot, and the app-visible `/system`
  varies from boot to boot. Never rely on either; that's the whole point of
  the mirror.
- The bind mount may be listed at `/data/local/system_bin` instead of
  `/system/bin` in `/proc/mounts` — both are fine.

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| `su: inaccessible or not found` | Bind mount not up — run `get-root.command` |
| `which su` empty in the guest | Same |
| `setup.sh` says mirror already exists | Re-run with `--force` (deletes edits) |
| `setup.sh` says bind mount is busy | Reboot the guest, then re-run |

## Disclaimer

For your own machines and instances only. Use at your own risk.
