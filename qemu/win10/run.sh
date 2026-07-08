#!/bin/bash
# remote to windows
# spicy --uri=spice+unix:///tmp/win_spice.socket
#
# 桥接模式（echo 'allow br0' >> /etc/qemu/bridge.conf）
# -netdev bridge,id=eth0,br=br0 \
# -device virtio-net,netdev=eth0 \
#
# 用户模式
# -device virtio-net-pci,netdev=nic0 \
# -netdev user,id=nic0,smb=/home/yeh-a/ShareDir \

cd "$(dirname "$0")"
exec qemu-system-x86_64 \
  -name "Windows10" \
  -enable-kvm \
  -cpu host,hv_relaxed,hv_spinlocks=0x1fff,hv_vapic,hv_time,hv_vpindex \
  -smp 8 \
  -m 8G,slots=2,maxmem=16G \
  -drive file=windows_snapshot1.qcow2,index=0,media=disk,if=virtio \
  -drive file=windows10_x64.iso,index=2,media=cdrom \
  -drive file=virtio-win.iso,index=3,media=cdrom \
  -netdev user,id=nic0,smb=/home/yeh-a/ShareDir \
  -device virtio-net-pci,netdev=nic0 \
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
  -chardev spicevmc,name=usbredir,id=usbredirchardev1 -device usb-redir,chardev=usbredirchardev1,id=usbredirdev1 \
  -chardev spicevmc,name=usbredir,id=usbredirchardev2 -device usb-redir,chardev=usbredirchardev2,id=usbredirdev2 \
  "$@"
