linux 虚拟机与容器
===

## KVM/QEMU

* KVM (Kernel-based Virtual Machine): http://www.linux-kvm.org/
* QEMU (Quick Emulator): http://wiki.qemu.org/Main_Page
* linux 下 qemu 默认支持 KVM
* 不需要 root 权限 (取决于 `/dev/kvm` 权限)

## 运行 qemu

```
qemu-system-x86_64
```

![](linux-kvm-lxc-docker/qemu.png)

```
qemu-system-x86_64 -smp 1 -m 1G -cdrom ubuntu-14.04.4-server-amd64.iso
```

![](linux-kvm-lxc-docker/qemu-cdrom.png)

## qemu 命令行

* 优点: 简单直接, 不需要 root 权限
* 缺点: 命令输入繁琐, 手工维护网络结构和 MAC 地址, 前台运行

## libvirt

libvirt: The virtualization API, https://libvirt.org/

* 统一虚拟机操作 API: KVM/QEMU, Xen, VMware, VirtualBox, LXC 等
* 网络管理, 自动生成 MAC 地址
* xml 格式配置文件
* 后台 daemon (后台运行管理 qemu 进程)
* 命令行工具: virsh

## libvirt

* virt-manager: https://virt-manager.org/
* SPICE: http://www.spice-space.org/


* 安装

```
sudo aptitude install libvirt-bin
```

安装后自动将当前用户加入 `libvirtd` 用户组.

* libvirt 支持多种虚拟化技术, 默认使用 QEMU/KVM: http://libvirt.org/drvqemu.html

* 网络配置: http://libvirt.org/formatnetwork.html

用户自定义网桥:

```
<network>
  <name>local</name>
  <bridge name="br0"/>
  <forward mode="bridge"/>
</network>
```

桥接指定设备:

```
<network>
  <name>vlan</name>
  <forward mode="bridge">
    <interface dev="bond0.712"/>
  </forward>
</network>
```

去掉指定网桥, 添加桥接设备.

* 虚拟机配置: http://libvirt.org/formatnetwork.html

```xml
<domain type='kvm'>
  <name>node3</name>
  <os>
    <type arch='x86_64' machine='pc'>hvm</type>
    <boot dev='hd'/>
    <boot dev='cdrom'/>
  </os>
  <features>
    <acpi/>
    <apic/>
  </features>
  <clock offset='localtime'/>
  <cpu mode='host-passthrough'/>
  <vcpu placement='static'>1</vcpu>
  <memory unit='MiB'>1024</memory>
  <devices>
    <console type='pty'>
      <target type='virtio'/>
    </console>
    <graphics type='vnc'/>
    <interface type='network'>
      <source network='local'/>
      <model type='virtio'/>
    </interface>
    <disk type='block' device='disk'>
      <driver name='qemu' type='raw' cache='none'/>
      <source dev='/dev/vg/node3'/>
      <target dev='vda' bus='virtio'/>
    </disk>
    <disk type='file' device='cdrom'>
      <driver name='qemu' type='raw' cache='none'/>
      <source file='/repo/software/ubuntu/ubuntu-14.04.4-server-amd64.iso'/>
      <target dev='hdc'/>
    </disk>
  </devices>
</domain>
```

* 创建网络

```
# 定义网络
virsh net-define local.xml
# 启动网络
virsh net-start local
# 设置网络自动启动
virsh net-autostart local
# 取消定义网络
virsh net-undefine local
```

* 创建虚拟机

临时创建, 立即启动:

```
virsh create 
```
