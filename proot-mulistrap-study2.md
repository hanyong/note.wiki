proot debootstrap 最佳实践
===

基本观念: 先搭一个最小的可用的环境, 其他软件包按需安装.
配合 ubuntu 的 command-not-found, 很容易知道需要安装什么软件包.

## 最小软件包整理

debootstrap 安装最小基本包:

```sh
libc-bin dash coreutils findutils mawk sed grep perl-base debconf base-passwd base-files initscripts apt
```

libc-bin 到 grep 为 dpkg 必须的基本包, 到 base-passwd 为补充 debootstrap 脚本里操作的包, 
base-files 为设置系统基本文件 ("/etc/host.conf" 等) 补充基本包.
initscripts 安装配置会使用到.
apt 软件包管理.
debootstrap 安装包分为 required 和 base, 最小安装的 base 默认为 apt 一个包, required 不要包含 apt.

multistrap 安装最小基本包 (脚本没有额外设置, 少几个包):

```
libc-bin dash coreutils findutils mawk sed grep apt base-passwd base-files
```

## debootstrap 安装

拷贝 `/usr/share/debootstrap/scripts/trusty` 脚本,
修改 `work_out_debs()` 函数, 直接修改 required 为最小基本包, 不包含 apt.

执行如下命令安装 foreign 第一阶段:

```sh
FAKECHROOT=true ~/software/proot-x86_64 -0 debootstrap --foreign --variant=fakechroot trusty ./ http://mirrors.ustc.edu.cn/ubuntu/
```

第二阶段安装, 结合 proot, 先将 `setup_*_fakechroot` 相关函数置空.

```sh
rsync -av ~/software/proot-x86_64 sbin/
sed -i '/^setup\_.*\_fakechroot/ a \'$'\n\treturn\n' debootstrap/functions
sed -i 's#repeatn\ [0-9]#repeatn 1#g' debootstrap/suite-script
mkdir -p var/log/ var/lib/dpkg/updates/ 
FAKECHROOT=true sbin/proot-x86_64 -0 -b /dev -b /proc -b /sys -b /etc/resolv.conf -r . debootstrap/debootstrap --keep-debootstrap-dir --second-stage
```
