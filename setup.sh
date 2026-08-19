#!/bin/sh
# One-time setup: mirror /system/bin into /data/local/system_bin and make it
# bind-mountable over /system/bin, so edits to /system/bin persist across
# reboots without touching any system image.
#
# Re-run with --force to re-mirror after a BlueStacks update resets /data.
# WARNING: --force deletes the existing mirror and any edits inside it.
set -e

ADB="$(command -v adb || true)"
[ -z "$ADB" ] && for p in /opt/homebrew/bin/adb /usr/local/bin/adb "$HOME/Library/Android/sdk/platform-tools/adb"; do
  [ -x "$p" ] && { ADB=$p; break; }
done
[ -z "$ADB" ] && { echo "adb not found. Install Android platform-tools (e.g. brew install --cask android-platform-tools)."; exit 1; }

echo "==> checking device"
"$ADB" devices
"$ADB" shell "/system/xbin/bstk/su -c id" >/dev/null \
  || { echo "No root at /system/xbin/bstk/su — this setup requires a BlueStacks guest with bstk su (enable root in BlueStacks settings)."; exit 1; }
echo "    root ok"

if "$ADB" shell "/system/xbin/bstk/su -c 'test -d /data/local/system_bin'"; then
  [ "$1" = "--force" ] || { echo "Mirror already exists. Re-run with --force to rebuild it (deletes your edits)."; exit 1; }
  echo "==> peeling existing bind mount (reboot the guest and re-run if this fails)"
  "$ADB" shell "/system/xbin/bstk/su -c 'umount /system/bin 2>/dev/null'" || true
  n=$("$ADB" shell "/system/xbin/bstk/su -c 'grep -cE \" (/system/bin|/data/local/system_bin) \" /proc/mounts'" | tr -d '\r')
  [ "$n" = "0" ] || { echo "Bind mount is busy — reboot the guest, then re-run setup."; exit 1; }
fi

echo "==> mirroring /system/bin to /data/local/system_bin"
"$ADB" shell "/system/xbin/bstk/su -c 'rm -rf /data/local/system_bin; mkdir -p /data/local/system_bin; cp -a /system/bin/. /data/local/system_bin/'"

echo "==> pointing su at the real bstk binary (a copy would go stale)"
"$ADB" shell "/system/xbin/bstk/su -c 'rm -f /data/local/system_bin/su; ln -s /system/xbin/bstk/su /data/local/system_bin/su'"

echo "==> installing mount_script.sh"
"$ADB" push mount_script.sh /data/local/tmp/mount_script.sh >/dev/null
"$ADB" shell "/system/xbin/bstk/su -c 'cp /data/local/tmp/mount_script.sh /data/local/system_bin/mount_script.sh; chmod 755 /data/local/system_bin/mount_script.sh; rm /data/local/tmp/mount_script.sh'"

echo "==> applying bind mount"
"$ADB" shell "/system/xbin/bstk/su -c 'sh /data/local/system_bin/mount_script.sh'"
"$ADB" shell "/system/bin/su -c id"

echo
echo "Done. Copy get-root.command to your Desktop (or run it from anywhere)."
echo "Run it again after every guest reboot."
