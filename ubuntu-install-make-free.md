安装 ubuntu 缩小分区腾出空间记录
===

本地虚拟机 2G 硬盘, 启用网络安装, 建立两个 ssh 连接, 一个执行安装, 一个通过 `tail -f /var/log/syslog` 查看日志.

```
  ┌──────────────────────────────────────────────────┤ [!!] Partition disks ├───────────────────────────────────────────────────┐   
  │                                                                                                                             │   
  │ The installer can guide you through partitioning a disk (using different standard schemes) or, if you prefer, you can do    │   
  │ it manually. With guided partitioning you will still have a chance later to review and customise the results.               │   
  │                                                                                                                             │   
  │ If you choose guided partitioning for an entire disk, you will next be asked which disk should be used.                     │   
  │                                                                                                                             │   
  │ Partitioning method:                                                                                                        │   
  │                                                                                                                             │   
  │                                    Guided - use entire disk                                                                 │   
  │                                    Guided - use entire disk and set up LVM                                                  │   
  │                                    Guided - use entire disk and set up encrypted LVM                                        │   
  │                                    Manual                                                                                   │   
  │                                                                                                                             │   
  │     <Go Back>                                                                                                               │   
  │                                                                                                                             │   
  └─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┘   
```

选择 `Manual`, 无日志.

```
  ┌──────────────────────────────────────────────────┤ [!!] Partition disks ├───────────────────────────────────────────────────┐   
  │                                                                                                                             │   
  │ This is an overview of your currently configured partitions and mount points. Select a partition to modify its settings     │   
  │ (file system, mount point, etc.), a free space to create partitions, or a device to initialize its partition table.         │   
  │                                                                                                                             │   
  │                                    Guided partitioning                                                                      │   
  │                                    Configure software RAID                                                                  │   
  │                                    Configure the Logical Volume Manager                                                     │   
  │                                    Configure encrypted volumes                                                              │   
  │                                    Configure iSCSI volumes                                                                  │   
  │                                                                                                                             │   
  │                                    Virtual disk 1 (vda) - 2.1 GB Virtio Block Device                                        │   
  │                                    >     #1  primary  2.1 GB      ext2                                                      │   
  │                                                                                                                             │   
  │                                    Undo changes to partitions                                                               │   
  │                                    Finish partitioning and write changes to disk                                            │   
  │                                                                                                                             │   
  │     <Go Back>                                                                                                               │   
  │                                                                                                                             │   
  └─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┘   
```

选择分区1 `>     #1  primary  2.1 GB      ext2`, 


```
      ┌──────────────────────────────────────────────┤ [!!] Partition disks ├───────────────────────────────────────────────┐       
      │                                                                                                                     │       
      │ You are editing partition #1 of Virtual disk 1 (vda). This partition is formatted with the Ext2 file system.        │       
      │                                                                                                                     │       
      │ Partition settings:                                                                                                 │       
      │                                                                                                                     │       
      │                                     Use as:         do not use                                                      │       
      │                                                                                                                     │       
      │                                     Bootable flag:  off                                                             │       
      │                                                                                                                     │       
      │                                     Resize the partition (currently 2.1 GB)                                         │       
      │                                     Copy data from another partition                                                │       
      │                                     Erase data on this partition                                                    │       
      │                                     Delete the partition                                                            │       
      │                                     Done setting up the partition                                                   │       
      │                                                                                                                     │       
      │     <Go Back>                                                                                                       │       
      │                                                                                                                     │       
      └─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┘       
```

选择 resize,

```
                  ┌───────────────────────────────────┤ [!!] Partition disks ├───────────────────────────────────┐                  
                  │                                                                                              │                  
                  │ Before you can select a new partition size, any previous changes have to be written to disk. │                  
                  │                                                                                              │                  
                  │ You cannot undo this operation.                                                              │                  
                  │                                                                                              │                  
                  │ Please note that the resize operation may take a long time.                                  │                  
                  │                                                                                              │                  
                  │ Write previous changes to disk and continue?                                                 │                  
                  │                                                                                              │                  
                  │     <Go Back>                                                              <Yes>    <No>     │                  
                  │                                                                                              │                  
                  └──────────────────────────────────────────────────────────────────────────────────────────────┘                  
```

选择 Yes,

```
       ┌──────────────────────────────────────────────┤ [!!] Partition disks ├──────────────────────────────────────────────┐       
       │                                                                                                                    │       
       │ The minimum size for this partition is 86.6 MB (or 4%) and its maximum size is 2.1 GB.                             │       
       │                                                                                                                    │       
       │ Hint: "max" can be used as a shortcut to specify the maximum size, or enter a percentage (e.g. "20%") to use that  │       
       │ percentage of the maximum size.                                                                                    │       
       │                                                                                                                    │       
       │ New partition size:                                                                                                │       
       │                                                                                                                    │       
       │ 200M______________________________________________________________________________________________________________ │       
       │                                                                                                                    │       
       │     <Go Back>                                                                                       <Continue>     │       
       │                                                                                                                    │       
       └────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┘       
```

输入 "200M",

```
  ┌──────────────────────────────────────────────────┤ [!!] Partition disks ├───────────────────────────────────────────────────┐   
  │                                                                                                                             │   
  │ This is an overview of your currently configured partitions and mount points. Select a partition to modify its settings     │   
  │ (file system, mount point, etc.), a free space to create partitions, or a device to initialize its partition table.         │   
  │                                                                                                                             │   
  │                                    Guided partitioning                                                                      │   
  │                                    Configure software RAID                                                                  │   
  │                                    Configure the Logical Volume Manager                                                     │   
  │                                    Configure encrypted volumes                                                              │   
  │                                    Configure iSCSI volumes                                                                  │   
  │                                                                                                                             │   
  │                                    Virtual disk 1 (vda) - 2.1 GB Virtio Block Device                                        │   
  │                                    >     #1  primary  200.0 MB      ext2                                                    │   
  │                                    >         pri/log    1.9 GB      FREE SPACE                                              │   
  │                                                                                                                             │   
  │                                    Undo changes to partitions                                                               │   
  │                                    Finish partitioning and write changes to disk                                            │   
  │                                                                                                                             │   
  │     <Go Back>                                                                                                               │   
  │                                                                                                                             │   
  └─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┘   
```

选择 "FREE SPACE",

```
                                          ┌───────────┤ [!!] Partition disks ├───────────┐                                          
                                          │                                              │                                          
                                          │ How to use this free space:                  │                                          
                                          │                                              │                                          
                                          │  Create a new partition                      │                                          
                                          │  Automatically partition the free space      │                                          
                                          │  Show Cylinder/Head/Sector information       │                                          
                                          │                                              │                                          
                                          │     <Go Back>                                │                                          
                                          │                                              │                                          
                                          └──────────────────────────────────────────────┘                                          
```

选择 "Automatically partition the free space",

```
  ┌──────────────────────────────────────────────────┤ [!!] Partition disks ├───────────────────────────────────────────────────┐   
  │                                                                                                                             │   
  │ This is an overview of your currently configured partitions and mount points. Select a partition to modify its settings     │   
  │ (file system, mount point, etc.), a free space to create partitions, or a device to initialize its partition table.         │   
  │                                                                                                                             │   
  │                                    Guided partitioning                                                                      │   
  │                                    Configure software RAID                                                                  │   
  │                                    Configure the Logical Volume Manager                                                     │   
  │                                    Configure encrypted volumes                                                              │   
  │                                    Configure iSCSI volumes                                                                  │   
  │                                                                                                                             │   
  │                                    Virtual disk 1 (vda) - 2.1 GB Virtio Block Device                                        │   
  │                                    >     #1  primary  200.0 MB       ext2                                                   │   
  │                                    >     #5  logical    1.1 GB    f  ext4    /                                              │   
  │                                    >     #6  logical  119.5 MB    f  swap    swap                                           │   
  │                                    >     #7  logical  726.7 MB    f  ext4    /home                                          │   
  │                                                                                                                             │   
  │                                    Undo changes to partitions                                                               │   
  │                                    Finish partitioning and write changes to disk                                            │   
  │                                                                                                                             │   
  │     <Go Back>                                                                                                               │   
  │                                                                                                                             │   
  └─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┘   
```

选择 "Finish".

直到选择 "Finish" 操作前, 未看到任何日志输出,
是否说 "缩小分区腾出空间" 这个操作没有可用的自动化配置, 只能手动操作?

在测试机 250G 执行时, 发现初始对话框多了一个 resize 选项, 看来安装程序要检测到磁盘有足够剩余空间时才会自动出来这个选项.

```
  ┌──────────────────────────────────────────────────┤ [!!] Partition disks ├───────────────────────────────────────────────────┐   
  │                                                                                                                             │   
  │ The installer can guide you through partitioning a disk (using different standard schemes) or, if you prefer, you can do    │   
  │ it manually. With guided partitioning you will still have a chance later to review and customise the results.               │   
  │                                                                                                                             │   
  │ If you choose guided partitioning for an entire disk, you will next be asked which disk should be used.                     │   
  │                                                                                                                             │   
  │ Partitioning method:                                                                                                        │   
  │                                                                                                                             │   
  │                         Guided - resize Virtual disk 1, partition #1 (xvda1) and use freed space                            │   
  │                         Guided - use entire disk                                                                            │   
  │                         Guided - use entire disk and set up LVM                                                             │   
  │                         Guided - use entire disk and set up encrypted LVM                                                   │   
  │                         Manual                                                                                              │   
  │                                                                                                                             │   
  │     <Go Back>                                                                                                               │   
  │                                                                                                                             │   
  └─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┘   
```

选择 resize,

```
                  ┌───────────────────────────────────┤ [!!] Partition disks ├───────────────────────────────────┐                  
                  │                                                                                              │                  
                  │ Before you can select a new partition size, any previous changes have to be written to disk. │                  
                  │                                                                                              │                  
                  │ You cannot undo this operation.                                                              │                  
                  │                                                                                              │                  
                  │ Please note that the resize operation may take a long time.                                  │                  
                  │                                                                                              │                  
                  │ Write previous changes to disk and continue?                                                 │                  
                  │                                                                                              │                  
                  │     <Go Back>                                                              <Yes>    <No>     │                  
                  │                                                                                              │                  
                  └──────────────────────────────────────────────────────────────────────────────────────────────┘                  
```

选择 Yes,

```
       ┌──────────────────────────────────────────────┤ [!!] Partition disks ├──────────────────────────────────────────────┐       
       │                                                                                                                    │       
       │ The minimum size for this partition is 26.3 GB (or 9%) and its maximum size is 265.8 GB.                           │       
       │                                                                                                                    │       
       │ Hint: "max" can be used as a shortcut to specify the maximum size, or enter a percentage (e.g. "20%") to use that  │       
       │ percentage of the maximum size.                                                                                    │       
       │                                                                                                                    │       
       │ New partition size:                                                                                                │       
       │                                                                                                                    │       
       │ 146.0 GB__________________________________________________________________________________________________________ │       
       │                                                                                                                    │       
       │     <Go Back>                                                                                       <Continue>     │       
       │                                                                                                                    │       
       └────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┘       
```

输入 "50%",

```
  ┌─────────────────────────────────────────────────────┤ Please wait... ├──────────────────────────────────────────────────────┐   
  │                                                                                                                             │   
  │                                                              0%                                                             │   
  │                                                                                                                             │   
  │ Checking the ext3 file system in partition #1 of Virtual disk 1 (xvda)...                                                   │   
  │                                                                                                                             │   
  └─────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────┘   
```

等待一段时间, 安装程序完成分区调整后, 自动完成分区并开始安装系统.

整个安装过程我们人工介入了 3 次操作, 看看是否有办法将这 3 个操作自动化.

安装后的系统安装 debconf-utils `sudo aptitude install debconf-utils`,
然后执行 `sudo debconf-get-selections --installer` 分析安装选项.

自动分区系统看到:

```
ubuntu@v101091117:~$ sudo debconf-get-selections --installer | grep -F 'partman-auto/'
... ...
partman-auto	partman-auto/init_automatically_partition	select	10resize_use_free__________/var/lib/partman/devices/=dev=xvda//1048576-268432012799
```

手动分区系统看到:

```
$ sudo debconf-get-selections --installer | grep -F 'partman-auto/init_automatically_partition'
partman-auto	partman-auto/init_automatically_partition	select	80custom__________custom
```

可推测自动分区用了 "resize_use_free" 这个选项, 相关磁盘分区应该是安装程序自动分析选择出来的.

设置 resize 分区大小, 自动分区系统找到:

```
$ sudo debconf-get-selections --installer | grep -F 'partman' | grep size
... ...
partman-partitioning	partman-partitioning/new_size	string	50%
```

手动区分系统也看到:

```
$ sudo debconf-get-selections --installer | grep -F 'partman-partitioning/new_size'
partman-partitioning	partman-partitioning/new_size_commit_failed	error	
partman-partitioning	partman-partitioning/new_size	string	200M
```

从无论上下文语义还是数字都对上了, 就是 `partman-partitioning/new_size` 这个选项没跑了.

还差一步, resize 前写磁盘并确认,
自动分区系统查看:

```
$ sudo debconf-get-selections --installer | grep -F 'partman' | grep confirm
d-i	partman-crypto/confirm_nooverwrite	boolean	false
d-i	partman-lvm/confirm	boolean	true
partman-lvm	partman-lvm/confirm	boolean	true
partman-partitioning	partman-partitioning/confirm_copy	boolean	
partman-crypto	partman-crypto/confirm_nochanges	boolean	false
partman-base	partman/confirm_nochanges	boolean	false
d-i	partman-md/confirm_nooverwrite	boolean	false
partman-lvm	partman-lvm/vgdelete_confirm	boolean	true
d-i	partman/confirm_nooverwrite	boolean	false
partman-base	partman/confirm_nooverwrite	boolean	false
partman-partitioning	partman-partitioning/confirm_resize	boolean	true
partman-md	partman-md/confirm_nochanges	boolean	false
partman-crypto	partman-crypto/confirm	boolean	false
partman-lvm	partman-lvm/confirm_nochanges	boolean	false
d-i	partman/confirm	boolean	true
partman-base	partman/confirm	boolean	true
partman-md	partman-md/confirm	boolean	false
d-i	partman-lvm/confirm_nooverwrite	boolean	false
d-i	partman-partitioning/confirm_write_new_label	boolean	true
partman-partitioning	partman-partitioning/confirm_write_new_label	boolean	true
partman-partitioning	partman-partitioning/confirm_new_label	boolean	false
```

挨个看了下, 很快也找到一个选项, 应该就是这个了:

```
partman-partitioning	partman-partitioning/confirm_resize	boolean	true
```

总结起来, 对应的 3 个操作配置如下:

```
partman-auto	partman-auto/init_automatically_partition	select	resize_use_free
partman-partitioning	partman-partitioning/confirm_resize	boolean	true
partman-partitioning	partman-partitioning/new_size	string	50%
```

但是, 安装 14.04.3 时发现, 如果设置了 "partman-partitioning/confirm_resize=true",
安装程序就会卡死, 好像进入了死循环, 可能是安装程序的一个 bug ?
