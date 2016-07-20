macbook 安装 windows
===

由于我先在 macbook 上装了 grub2, 尝试用 grub2 引导 winpe 安装 windows，结果老是报错, 无法启动 winpe。
后来查了一下网上的安装步骤, 要用 "Boot Camp" 制作 windows 启动 U 盘。
"Boot Camp" 是 mac 自带的一个工具, 简单看了一下它会下载 mac 驱动整合到 windows 的安装盘。
这样看, 原来是原生的 winpe 缺少 mac 驱动, 所有无法在 mac 上启动。
由于 macbook 没有光驱, 所以要求提供一个安装光盘镜像和一个 U 盘, U 盘内容将被全部擦除来制作 windows 安装盘。
以就是说, 在 macbook 上安装 windows 是 mac 自己开发工具和驱动来支持的, 原生 windows 并不支持。

按步骤操作了一下, 结果第一步就提示说启动盘不对, 我还是以为是说启动 U 盘分区结构不对,
于是对 U 盘做了各种分区调整, 甚至填 "0" 抹空, 还是说不对。
想了一会儿觉得是说 mac 系统盘的分区结构不对。

mac 默认的分区结构如下:

```
$ diskutil list
/dev/disk0 (internal, physical):
   #:                       TYPE NAME                    SIZE       IDENTIFIER
   0:      GUID_partition_scheme                        *251.0 GB   disk0
   1:                        EFI EFI                     209.7 MB   disk0s1
   2:          Apple_CoreStorage Macintosh HD            250.1 GB   disk0s2
   3:                 Apple_Boot Recovery HD             650.0 MB   disk0s3
/dev/disk1 (internal, virtual):
   #:                       TYPE NAME                    SIZE       IDENTIFIER
   0:                  Apple_HFS Macintosh HD           +249.8 GB   disk1
                                 Logical Volume on disk0s2
                                 125926CF-FE2E-477D-8F6A-BB33EE74CBF1
                                 Unlocked Encrypted
```

`disk0` 是物理盘, 划了 3 个分区, 一个 ESP (EFI System Partition), 一个系统盘, 一个恢复盘。
然后 mac 把系统盘虚拟成 `disk1`, 在 GUI 磁盘工具上只能看到系统盘。
难怪有 mac 老鸟给我说 mac 不支持分区。
mac 系统难用但是硬件还不错, 所以后来 mac 为了拉拢 windows 用户, 开发工具和驱动开始支持 windows,
这样就必须划一块磁盘空间给 windows。
于是 mac 做了磁盘分区功能, 但这是个 "残疾" 的分区功能, 你只能再额外划一个分区出来, 
而不能像 linux 的 parted 等工具那样自由定制磁盘分区。
在 GUI 磁盘工具上, 只能看到一个分区或者两个分区, 这是 mac 认可的 "合法" 形式,
而我的系统盘已经使用 ubuntu 划了 6, 7 个分区, 于是 mac 不认了。
要么我把 linux 分区删了恢复 mac 出厂设置, 这样有点麻烦 (还得做数据迁移),
还是借同事原装 mac 来搞吧。

TODO: IMG

如你所见, mac 要求制作启动盘的同时划分磁盘分区, 只能选择划给 windows 的磁盘空间大小, 不能自由定制分区。
然后开始下载 windows 支持软件 (其中应该包括 mac hfs 文件系统驱动) 和制作安装盘。

TODO: IMG

接下来是漫长的等待, 先去做其他事。
再回来看时, 已经自动跳到 windows 安装界面, 自动重启了吗(?)。
直接点窗口上的关闭按钮退出, 然后系统重启了。
关机, 拔出 U 盘。


