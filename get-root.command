#!/bin/sh
# Re-applies the /system/bin bind mount on the BlueStacks guest.
# Root is ready when the last line prints uid=0(root).
# Run again after every guest reboot.
ADB="$(command -v adb || true)"
[ -z "$ADB" ] && for p in /opt/homebrew/bin/adb /usr/local/bin/adb "$HOME/Library/Android/sdk/platform-tools/adb"; do
  [ -x "$p" ] && { ADB=$p; break; }
done
[ -z "$ADB" ] && { echo "adb not found. Install Android platform-tools (e.g. brew install --cask android-platform-tools)."; exit 1; }

"$ADB" shell "/system/xbin/bstk/su -c 'sh /data/local/system_bin/mount_script.sh'"
"$ADB" shell "/system/bin/su -c id"
