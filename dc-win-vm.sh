#!/usr/bin/env bash

set -euo pipefail

VM_DIR="${HOME}/VMs"
SHARED_DIR="${VM_DIR}/shared"

mkdir -p "$VM_DIR" "$SHARED_DIR"

qemu-system-x86_64 \
    -enable-kvm \
    -machine pc,accel=kvm \
    -cpu host \
    -smp 4 \
    -m 8G \
    -drive file="${VM_DIR}/win11.qcow2",if=none,id=disk0,format=qcow2 \
    -device ide-hd,drive=disk0,bootindex=1,bus=ide.0,unit=0 \
    -drive file="${VM_DIR}/Win11.iso",if=none,id=cd0,media=cdrom \
    -device ide-cd,drive=cd0,bootindex=2,bus=ide.1,unit=0 \
    -drive file=fat:rw:"${SHARED_DIR}",if=none,id=shared,format=raw \
    -device ide-hd,drive=shared,bus=ide.1,unit=1 \
    -drive if=pflash,format=raw,readonly=on,file=/usr/share/edk2/x64/OVMF_CODE.4m.fd \
    -drive if=pflash,format=raw,file="${VM_DIR}/win11_OVMF_VARS.fd" \
    -netdev user,id=net0 \
    -device e1000,netdev=net0 \
    -vga qxl \
    -device virtio-serial-pci \
    -chardev spicevmc,id=vdagent,name=vdagent \
    -device virtserialport,chardev=vdagent,name=com.redhat.spice.0 \
    -spice port=5900,addr=127.0.0.1,disable-ticketing=on \
    -device qemu-xhci \
    -device usb-tablet \
    -display gtk \
    -name "Windows 11 - DC Admin Test"

echo ""
echo "VM apagada"