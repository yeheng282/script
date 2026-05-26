#!/bin/bash
# remote to windows: spicy --uri=spice+unix:///tmp/win_spice.socket
exec qemu-system-x86_64 \
    -name "Windows10" \
    -enable-kvm \
    -cpu host,hv_relaxed,hv_spinlocks=0x1fff,hv_vapic,hv_time \
    -smp 8 \
    -m 8G \
    -drive file=/mnt/data/qemu/win10/win10-vm1.qcow2,index=0,media=disk,if=virtio \
    -drive file=/mnt/data/qemu/win10/virtio.iso,index=2,media=cdrom \
    -nic user,model=virtio-net-pci \
    -usb -device usb-tablet \
    -vga qxl \
    -device virtio-serial-pci \
    -spice unix=on,addr=/tmp/win_spice.socket,disable-ticketing=on \
    -device virtserialport,chardev=spicechannel0,name=com.redhat.spice.0 \
    -chardev spicevmc,id=spicechannel0,name=vdagent \
    -audiodev pipewire,id=snd0 \
    -device ich9-intel-hda \
    -device hda-output,audiodev=snd0 \
    -device hda-micro,audiodev=snd0 \
    -device ich9-usb-ehci1,id=usb \
    -device ich9-usb-uhci1,masterbus=usb.0,firstport=0,multifunction=on \
    -device ich9-usb-uhci2,masterbus=usb.0,firstport=2 \
    -device ich9-usb-uhci3,masterbus=usb.0,firstport=4 \
    -chardev spicevmc,name=usbredir,id=usbredirchardev1 -device usb-redir,chardev=usbredirchardev1,id=usbredirdev1 \
    -chardev spicevmc,name=usbredir,id=usbredirchardev2 -device usb-redir,chardev=usbredirchardev2,id=usbredirdev2 \
    -chardev spicevmc,name=usbredir,id=usbredirchardev3 -device usb-redir,chardev=usbredirchardev3,id=usbredirdev3 \
    "$@"
