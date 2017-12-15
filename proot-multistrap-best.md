proot multistrap 最佳实践
===

基本观念：先搭建一个最小的可用环境, 其他软件包使用 apt-get 按需安装。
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

multistrap 安装最小基本包 (脚本没有额外设置, 少 perl-base debconf initscripts, apt 调到前面):

```
libc-bin dash coreutils findutils mawk sed grep apt base-passwd base-files
```

locales 也是很基本的软件包, 其又依赖 bash 和 gzip:

```
gzip bash locales
```

## 添加 fakeinit 脚本

```sh
cat > sbin/fakeinit.sh <<'EOF'
#!/bin/sh

if ! [ -e "$TARGET/usr/sbin/policy-rc.d.REAL" ]; then
	test -e "$TARGET/usr/sbin/policy-rc.d" || touch "$TARGET/usr/sbin/policy-rc.d"
	mv -T "$TARGET/usr/sbin/policy-rc.d" "$TARGET/usr/sbin/policy-rc.d.REAL"
	echo \
"#!/bin/sh
exit 101" > "$TARGET/usr/sbin/policy-rc.d"
	chmod 755 "$TARGET/usr/sbin/policy-rc.d"
fi

if ! [ -e "$TARGET/sbin/start-stop-daemon.REAL" ]; then
	mv "$TARGET/sbin/start-stop-daemon" "$TARGET/sbin/start-stop-daemon.REAL"
	echo \
"#!/bin/sh
echo
echo \"Warning: Fake start-stop-daemon called, doing nothing\"" > "$TARGET/sbin/start-stop-daemon"
	chmod 755 "$TARGET/sbin/start-stop-daemon"
fi

if ! [ -e "$TARGET/sbin/initctl.REAL" ]; then
	if [ -x "$TARGET/sbin/initctl" ]; then
	  mv "$TARGET/sbin/initctl" "$TARGET/sbin/initctl.REAL"
	  echo \
"#!/bin/sh
if [ \"\$1\" = version ]; then exec /sbin/initctl.REAL \"\$@\"; fi
echo
echo \"Warning: Fake initctl called, doing nothing\"" > "$TARGET/sbin/initctl"
	  chmod 755 "$TARGET/sbin/initctl"
	fi
fi
EOF
chmod 755 sbin/fakeinit.sh

cat > sbin/unfakeinit.sh <<'EOF'
#!/bin/sh

	if [ -x "$TARGET/sbin/initctl.REAL" ]; then
		mv "$TARGET/sbin/initctl.REAL" "$TARGET/sbin/initctl"
	fi

if [ -x "$TARGET/sbin/start-stop-daemon.REAL" ]; then
	mv "$TARGET/sbin/start-stop-daemon.REAL" "$TARGET/sbin/start-stop-daemon"
fi

if [ -e "$TARGET/usr/sbin/policy-rc.d.REAL" ]; then
	mv -T "$TARGET/usr/sbin/policy-rc.d.REAL" "$TARGET/usr/sbin/policy-rc.d"
	test -z "$(cat "$TARGET/usr/sbin/policy-rc.d")" && rm -f "$TARGET/usr/sbin/policy-rc.d"
fi
EOF
chmod 755 sbin/unfakeinit.sh
```

## debootstrap 安装

拷贝 `/usr/share/debootstrap/scripts/trusty` 脚本,
修改 `work_out_debs()` 函数, 直接修改 required 为最小基本包, 不包含 apt.

执行如下命令安装 foreign 第一阶段:

```sh
~/software/proot-x86_64 -0 debootstrap --foreign --variant=minbase trusty ./ http://mirrors.ustc.edu.cn/ubuntu/
```

第二阶段安装, 结合 proot, 将 `setup_proc()`, `setup_devices()` 相关函数置空.

```sh
rsync -av ~/software/proot-x86_64 sbin/
sed -i -r '/^setup_(proc|devices)(_fakechroot)? / a \'$'\n\treturn 0\n' debootstrap/functions
sed -i 's#repeatn\ [0-9]#repeatn 1#g' debootstrap/suite-script
mkdir -p var/log/ var/lib/dpkg/updates/ 
sbin/proot-x86_64 -0 -b /dev -b /proc -b /sys -b /etc/resolv.conf -r . debootstrap/debootstrap --keep-debootstrap-dir --second-stage
```

## multistrap 安装

准备一个最小配置文件 `ubu1404.conf` 如下:

```
[General]
bootstrap=Ubuntu
#aptsources=Ubuntu
omitrequired=true
#omitpreinst=false
ignorenativearch=true

[Ubuntu]
packages=libc-bin dash coreutils findutils mawk sed grep apt base-passwd base-files
source=http://mirrors.ustc.edu.cn/ubuntu/
keyring=ubuntu-keyring
suite=trusty
#components=main universe
components=main
omitdebsrc=true
```

* 配置名必须全部为小写字母，读起来有点吃力。
* 初始安装尽量少的包，配置 `omitrequired`，手动指定包列表。
* 宿主机上已安装了不用设置ubuntu-keyring。可手动执行下载避免此操作。
* multistrap 执行 preinst 或安装本地包需要 root 权限执行 chroot，配置 `omitpreinst` 和 `ignorenativearch` 避免此操作。
* multistrap 未执行 preinst，则必须手动执行。参考 `man multistrap`，可编写配置脚本如下：

	```
#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive DEBCONF_NONINTERACTIVE_SEEN=true
export LC_ALL=C LANGUAGE=C LANG=C
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
#for e in var/lib/dpkg/info/*.preinst ; do basename "${e}" .preinst ; done > preinst.txt
for e in $(cat preinst.txt) ; do
	echo "preinst ${e}"
	/var/lib/dpkg/info/"${e}".preinst install
done
#dpkg --configure -a
	```

	可使用如下命令获取 preinst 包列表，然后手动调整执行顺序。
	
	```
for e in var/lib/dpkg/info/*.preinst ; do basename "${e}" .preinst ; done > preinst.txt
	```

* `multiarch` 影响安装后的系统 dpkg 配置，参考 `dpkg --print-foreign-architectures`。

第一阶段:

```
multistrap -d . -f ../ubu1404.conf
find -type d -exec bash -c 'test $(ls -A {} | wc -l) -eq 0' \; -print > dir.txt
rsync -av ~/software/proot-x86_64 sbin/
# 添加 fakeinit 脚本
# ... ...
TARGET=. sbin/fakeinit.sh
```

第二阶段, 在非 ubuntu 系统上执行第 2 阶段, 可能需要同时带上 `PATH=/usr/sbin:/usr/bin:/sbin:/bin`:

```
#mkdir -p $(cat dir.txt)
LANG=C sbin/proot-x86_64 -S . dpkg --configure -a
```

基本配置和软件包安装:

```
: > etc/apt/sources.list
for e in 'deb http://mirrors.ustc.edu.cn/ubuntu/ trusty'{,-updates}' main restricted universe multiverse' ; do echo "${e}" >> etc/apt/sources.list ; done
LANG=C sbin/proot-x86_64 -S . apt-get update
LANG=C sbin/proot-x86_64 -S . apt-get install bash locales gzip bzip2 xz-utils
LANG=C sbin/proot-x86_64 -S . locale-gen en_US.UTF-8 zh_CN.UTF-8 zh_CN.GBK zh_CN.GB18030
sbin/proot-x86_64 -S . apt-get install command-not-found
```
