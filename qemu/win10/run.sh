#!/bin/bash
# ============================================
# QEMU Windows 10 虚拟机启动脚本
# 功能：KVM加速 + VirtIO驱动 + SPICE远程桌面
# 显卡方案：QXL（SPICE原生支持，稳定优先）
# ============================================
# 远程连接命令：
# spicy --uri=spice+unix:///tmp/win_spice.socket
# 或
# remote-viewer spice+unix:///tmp/win_spice.socket

cd "$(dirname "$0")"

# ===== 基础配置 =====
QEMU_OPTS=(
  -name "Windows10"
  -enable-kvm
  -machine pc,accel=kvm
)

# ===== CPU配置 =====
QEMU_OPTS+=(
  # host: 透传宿主机CPU所有特性（性能最佳）
  # hv_*: Hyper-V enlightenments，优化Windows性能
  -cpu host,hv_relaxed,hv_spinlocks=0x1fff,hv_vapic,hv_time,hv_vpindex,hv_synic
  # 8核CPU：1个CPU插槽，8个核心，每核心1线程
  -smp 8,sockets=1,cores=8,threads=1
)

# ===== 内存配置 =====
QEMU_OPTS+=(
  -m 8G
)

# ===== 磁盘设备（VirtIO半虚拟化） =====
# ===== 安装系统时需挂载的ISO =====
# -drive file=windows10_x64.iso,index=2,media=cdrom
# -drive file=virtio-win.iso,index=3,media=cdrom
QEMU_OPTS+=(
  # # 系统盘：raw格式，VirtIO接口
  # -drive file=system.raw,format=raw,if=virtio,cache=none,aio=io_uring
  # # 数据盘：qcow2格式（支持快照）
  # -drive file=data.qcow2,format=qcow2,if=virtio,cache=none,aio=io_uring

  # 系统盘（raw格式），使用 iothread1，启用2个队列
  -object iothread,id=iothread1
  -drive file=system.raw,format=raw,if=none,id=drive0,cache=writeback,aio=io_uring,discard=unmap
  -device virtio-blk-pci,drive=drive0,iothread=iothread1,num-queues=4

  # 数据盘（qcow2格式），使用 iothread2，启用2个队列
  -object iothread,id=iothread2
  -drive file=data.qcow2,format=qcow2,if=none,id=drive1,cache=writeback,aio=io_uring,discard=unmap
  -device virtio-blk-pci,drive=drive1,iothread=iothread2,num-queues=2
)

# ===== 网络设备（桥接模式） =====
# ===== 网络模式说明 =====
# 桥接模式（当前使用，需提前创建br0）：
#   -netdev bridge,id=eth0,br=br0
#   -device virtio-net,netdev=eth0
#
# 用户模式（NAT，备选）：
#   -device virtio-net-pci,netdev=nic0
#   -netdev user,id=nic0,smb=/home/yeh-a/ShareDir
QEMU_OPTS+=(
  -netdev bridge,id=eth0,br=br0
  -device virtio-net,netdev=eth0,mac=B4:2E:99:67:C2:36,mq=on
)

# ===== 音频设备 =====
QEMU_OPTS+=(
  -audiodev pipewire,id=snd0
  -device ich9-intel-hda
  -device hda-output,audiodev=snd0
  -device hda-micro,audiodev=snd0
)

# ===== USB控制器 =====
QEMU_OPTS+=(
  -usb
  -device usb-tablet
  -device ich9-usb-ehci1,id=usb
  -device ich9-usb-uhci1,masterbus=usb.0,firstport=0,multifunction=on
  -device ich9-usb-uhci2,masterbus=usb.0,firstport=2
)

# ===== USB重定向（SPICE通道） =====
QEMU_OPTS+=(
  -chardev spicevmc,name=usbredir,id=usbredirchardev1
  -device usb-redir,chardev=usbredirchardev1,id=usbredirdev1
  -chardev spicevmc,name=usbredir,id=usbredirchardev2
  -device usb-redir,chardev=usbredirchardev2,id=usbredirdev2
)

# ===== 显卡（QXL）+ SPICE远程桌面 =====
QEMU_OPTS+=(
  # QXL显卡（SPICE原生支持最好，无需额外驱动）
  -vga qxl
  # 设置 VGA 帧缓存为 64MB
  -global qxl-vga.vgamem_mb=64
  # SPICE服务：Unix Socket（不启用GL，稳定优先）
  -spice unix=on,addr=/tmp/win_spice.socket,disable-ticketing=on
  # SPICE剪贴板与鼠标同步通道
  -device virtio-serial-pci
  -chardev spicevmc,id=spicechannel0,name=vdagent
  -device virtserialport,chardev=spicechannel0,name=com.redhat.spice.0
)

# ===== 执行QEMU =====
exec qemu-system-x86_64 "${QEMU_OPTS[@]}" "$@"
