ubuntu 数据迁移
===

工作电脑 (thinkpad x230) 已经使用了 42 个月, 即将光荣退岗。
工作需要经常多开 vm 和 eclipse, 基于硬件性能考虑选择换 macbook pro。
抛开性能, 我更喜欢致轻致薄的联想 yoga。

旧电脑打算自购, 但磁盘需要归还公司, 工作资料需要迁移到新电脑上。
初步想法是 **在新电脑上建立一样的分区结构, 然后将数据对拷过去**。

## 工作电脑分区结构

我一直用 ubuntu, 最近两年开始用 lvm (逻辑卷管理) 磁盘分区。
看了下现有电脑分区如下:

```sh
observer.hany@ali-59375n:~$ sudo lvs
  LV         VG   Attr       LSize  Pool Origin  Data%  Meta%  Move Log Cpy%Sync Convert
  home       vg   -wi-ao---- 78.15g                                                     
  node1n1    vg   swi-aos--- 10.00g      node2n3 3.21                                   
  node2n3    vg   owi-a-s--- 10.00g                                                     
  repo       vg   -wi-ao---- 40.00g                                                     
  swap       vg   -wi-ao----  8.00g                                                     
  ubu1204    vg   -wi-ao---- 12.00g                                                     
  ubu1604    vg   -wi-ao---- 10.00g                                                     
  ubu1604var vg   -wi-ao----  2.00g                                                     
  win7       vg   owi-aos--- 30.00g                                                     
  win7s01    vg   swi-a-s---  5.00g      win7    66.52                                  
  windata    vg   -wi-ao---- 10.00g                                                     
```

fstab 配置如下:

```sh
observer.hany@ali-59375n:~$ cat /etc/fstab 
# /etc/fstab: static file system information.
#
# Use 'blkid' to print the universally unique identifier for a
# device; this may be used with UUID= as a more robust way to name devices
# that works even if disks are added and removed. See fstab(5).
#
# <file system> <mount point>   <type>  <options>       <dump>  <pass>
/dev/mapper/vg-ubu1604 /               ext4    errors=remount-ro 0       1
/dev/mapper/vg-ubu1604var /var            ext4    defaults        0       2
/dev/mapper/vg-home /home           ext4    defaults        0       2
/dev/mapper/vg-repo /repo           ext4    defaults        0       2
/dev/mapper/vg-ubu1204 /ubu           ext4    defaults        0       2
#UUID=DE1075571075381B /d              ntfs    defaults,umask=007,gid=46 0       0
/dev/mapper/vg-swap none            swap    sw              0       0
```

咦, 没有 EFI 分区? 天可怜见, 这台电脑竟然连 EFI 都还不支持(?)。
`ubu1604`， `ubu1604var` 这两个是系统分区 (曾经被 `/var/log/` 日志打爆系统盘坑过, 我现在把 `/var/` 目录拆分开了)。
`home`, `repo` 这两个是数据分区。
`ubu1204` 和 `d` 盘已经废弃不用了。
分区 `node1n1`, `win7`, `windata` 是给 vm 用的。

## 数据迁移方案

`ubu1604`, `ubu1604var`, `home`, `repo` 这 4 个分区都是 ext4 文件系统, 
操作起来就很简单, 在新电脑上分好区, 使用 `rsync` (比 scp 强大, 支持增量拷贝) 命令将数据拷贝过去即可。

vm 分区后面再看如何迁移。

## 网络配置

两台电脑都连公司网络, 拷贝可能有点慢, 用一个 usb3 千兆网卡和一根网线直接将两台电脑直连。

TODO: IMG

看一下现有电脑的网络结构:

```sh
observer.hany@ali-59375n:~$ ip addr
# ... ...
2: enp0s25: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc pfifo_fast state DOWN group default qlen 1000
    link/ether 3c:97:0e:62:a7:5f brd ff:ff:ff:ff:ff:ff
3: wlp3s0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc mq state UP group default qlen 1000
    link/ether 84:3a:4b:13:7e:2a brd ff:ff:ff:ff:ff:ff
    inet 30.9.77.144/21 brd 30.9.79.255 scope global dynamic wlp3s0
       valid_lft 3373sec preferred_lft 3373sec
    inet6 fe80::863a:4bff:fe13:7e2a/64 scope link 
       valid_lft forever preferred_lft forever
4: nat0-nic: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc pfifo_fast master nat0 state DOWN group default qlen 1000
    link/ether ca:8f:95:0e:c0:a2 brd ff:ff:ff:ff:ff:ff
5: nat0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc noqueue state UP group default qlen 1000
    link/ether ca:8f:95:0e:c0:a2 brd ff:ff:ff:ff:ff:ff
    inet 192.168.1.2/24 brd 192.168.1.255 scope global nat0
       valid_lft forever preferred_lft forever
# ... ...

observer.hany@ali-59375n:~$ ip route
default via 30.9.72.1 dev wlp3s0  proto static  metric 600 
10.20.0.6 via 30.9.72.1 dev wlp3s0  proto dhcp  metric 600 
30.9.72.0/21 dev wlp3s0  proto kernel  scope link  src 30.9.77.144  metric 600 
169.254.0.0/16 dev nat0  scope link  metric 1000 
192.168.1.0/24 dev nat0  proto kernel  scope link  src 192.168.1.2 

observer.hany@ali-59375n:~$ brctl show
bridge name	bridge id		STP enabled	interfaces
nat0		8000.ca8f950ec0a2	no		nat0-nic
							vnet0
							vnet1
```

ubuntu 16.04 换 systemd 后网卡名字变的奇形怪状, 
`enp0s25` 是有线网卡 (目前 `state DOWN`), `wlp3s0` 是无线网卡 (连着 wifi)。
`nat0` 是我给本地 vm 和 docker 容器搭的网桥, `192.168.1.0/24` 是分给网桥的 IP 段。
vm node1n1 在网桥上搭了 DHCP, 把有线网卡接到网桥上, 远程机器就可以自动配置网络。

```sh
observer.hany@ali-59375n:~$ sudo brctl addif nat0 enp0s25

observer.hany@ali-59375n:~$ sudo brctl show
bridge name	bridge id		STP enabled	interfaces
nat0		8000.3c970e62a75f	no		enp0s25
							nat0-nic
							vnet0
							vnet1

observer.hany@ali-59375n:~$ ip link show enp0s25
2: enp0s25: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc pfifo_fast master nat0 state DOWN mode DEFAULT group default qlen 1000
    link/ether 3c:97:0e:62:a7:5f brd ff:ff:ff:ff:ff:ff
```

mac 识别不了我的 usb 网卡 (缺少驱动?), 不过我已经在 mac 上装了 ubuntu, 
否则 ext4 mac 也识别不了, 而且 mac 的 rsync 也用着不放心 (mac 下很多工具有特性差异, 怕踩坑)。
mac 重启到 ubuntu, 有线网络自动连接 OK 。查看网络状态:

```sh
hanyong@ali-59375mac:~$ ip addr
# ... ...
2: wlp3s0: <NO-CARRIER,BROADCAST,MULTICAST,UP> mtu 1500 qdisc pfifo_fast state DOWN group default qlen 1000
    link/ether 98:01:a7:a8:47:09 brd ff:ff:ff:ff:ff:ff
3: enx001b9e9aa2a7: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc pfifo_fast state UP group default qlen 1000
    link/ether 00:1b:9e:9a:a2:a7 brd ff:ff:ff:ff:ff:ff
    inet 192.168.1.103/24 brd 192.168.1.255 scope global dynamic enx001b9e9aa2a7
       valid_lft 43075sec preferred_lft 43075sec
# ... ...
```

再看本机:

```sh
observer.hany@ali-59375n:~$ ip link show enp0s25 
2: enp0s25: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 qdisc pfifo_fast master nat0 state UP mode DEFAULT group default qlen 1000
    link/ether 3c:97:0e:62:a7:5f brd ff:ff:ff:ff:ff:ff
```

可见本机有线网卡连上网络后链路层状态从 `state DOWN` 变成 `state UP`。

