#!/bin/sh
set -eu

image=${1:?Usage: test-image-boot.sh IMAGE.img}
serial_log=$(mktemp)
firmware_vars=$(mktemp)
qemu_log=$(mktemp)
qemu_pid=

cleanup() {
  if [ -n "$qemu_pid" ] && kill -0 "$qemu_pid" 2>/dev/null; then
    kill "$qemu_pid" 2>/dev/null || true
    wait "$qemu_pid" 2>/dev/null || true
  fi
  rm -f "$serial_log" "$firmware_vars" "$qemu_log"
}
trap cleanup EXIT HUP INT TERM

test -f "$image"
cp /usr/share/OVMF/OVMF32_VARS_4M.fd "$firmware_vars"

qemu-system-x86_64 \
  -machine q35,accel=tcg \
  -cpu max \
  -smp 2 \
  -m 2048 \
  -drive if=pflash,format=raw,unit=0,readonly=on,file=/usr/share/OVMF/OVMF32_CODE_4M.fd \
  -drive if=pflash,format=raw,unit=1,file="$firmware_vars" \
  -drive if=none,id=disk,format=raw,file="$image" \
  -device ich9-ahci,id=ahci \
  -device ide-hd,drive=disk,bus=ahci.0 \
  -boot order=c \
  -nic none \
  -display none \
  -monitor none \
  -serial "file:$serial_log" \
  -no-reboot \
  > "$qemu_log" 2>&1 &
qemu_pid=$!

attempt=0
while [ "$attempt" -lt 120 ]; do
  if grep -qi 'login:' "$serial_log"; then
    echo "QEMU reached the Debian login prompt with 32-bit UEFI."
    exit 0
  fi

  if ! kill -0 "$qemu_pid" 2>/dev/null; then
    wait "$qemu_pid" || true
    cat "$qemu_log" >&2
    cat "$serial_log" >&2
    echo "QEMU exited before the Debian login prompt appeared." >&2
    exit 1
  fi

  sleep 2
  attempt=$((attempt + 1))
done

cat "$qemu_log" >&2
cat "$serial_log" >&2
echo "Timed out waiting for the Debian login prompt in QEMU." >&2
exit 1
