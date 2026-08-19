#!/system/bin/sh
# Idempotent bind mount: peel any previous layer, then mount only if none is
# present, so repeated runs never stack.
umount /system/bin 2>/dev/null
grep -qE ' (/system/bin|/data/local/system_bin) ' /proc/mounts || mount -o bind /data/local/system_bin /system/bin
