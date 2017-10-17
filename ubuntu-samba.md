ubuntu samba 配置
===

本文简单说明如何在 ubuntu 16.04 安装配置 samba 服务, 实现与 windows 共享文件.

安装:

```sh
sudo aptitude install samba
```

编辑 `/etc/samba/smb.conf` 配置。

参考:

* Securing File and Print Server: https://help.ubuntu.com/lts/serverguide/samba-fileprint-security.html
* `man 5 smb.conf`

samba 配置项可以由多个空格分割的单词组成, 这个要注意一下, 如:

```
create mask = 0755
```

重要的几个配置有 `security`, `read only`, `create mask`, `directory mask` 几个。
多数配置都有合适的默认值, 简单做如下修改即可。

1. `read only` 默认是 `yes`, 要创建可写共享, 可修改为 `no`。
2. `create mask` 默认是 `0755`, 一般文件不需要执行权限, 建议修改为 `0644`。
3. 默认注释了 `[homes]` 配置, 可取消注释, 允许访问用户 home 目录。

	```
[homes]
;   comment = Home Directories
;   browseable = no
	```

4. 默认配置了打印机共享, 通常不需要, 可注释掉这部分内容。

```
#[printers]
#   comment = All Printers
#   browseable = no
#   path = /var/spool/samba
#   printable = yes
#   guest ok = no
#   read only = yes
#   create mask = 0700
#
## Windows clients look for this share name as a source of downloadable
## printer drivers
#[print$]
#   comment = Printer Drivers
#   path = /var/lib/samba/printers
#   browseable = yes
#   read only = yes
#   guest ok = no
```

5. 添加自定义共享配置

```
[repo]
    path = /repo
```

如果修改了配置, 重启 samba 服务即可生效:

```
sudo systemctl restart smbd
```

samba 有自己的用户认证方式, 并与 linux 用户做映射实现权限控制。
默认同一用户名即同一用户。

可使用 `smbpasswd` 命令添加 samba 用户并设置密码:

```
sudo smbpasswd -a $USER
```

如果安装了 `libpam-smbpass`, 
则 linux 用户登录时会自动同步用户名和密码到 samba 服务。
但 ubuntu 16.04 下貌似没这个软件包了, 那就手动使用 smbpasswd 命令操作一下吧。

samba 在 Linux 文件系统上提供 windows 网络文件系统（CIFS）（而不是专门提供 CIFS），从而实现 windows 可以共享访问 Linux 文件系统。
所以这套文件系统有两个视角，一个是从 windows 的角度看，一个是从 Linux 的角度看。

搭建/使用这套文件系统有以下事项需要关注：

1. 访问网络文件系统用户认证。使用用户名密码登录，samba 使用用户名将登录用户和 Linux 用户关联起来。

2. 文件大小写。windows 不区分大小写，Linux 区分大小写。samba 默认配置是保留大小写但不区分大小写。
所以如果一个文件夹下有两个名字相同大小写不同的文件夹，Linux 访问正常，windows 访问就会混乱，应避免这种用法。

3. 文件属性和权限。dos/windows 下有 R/S/H 等属性（参考 attrib 命令），Linux 下有 user/group/other rwx 标志位。
samba 默认将一些属性（如 readonly）和标志位映射起来，没有映射的就不支持。
samba 也支持配置将这些属性存储到 Linux 文件系统的 `user_xattr`，默认没有打开。
默认没有映射 System 属性（参考 `man smb.conf` 中 `map system` 一节），
而 Cygwin 默认 symlink 依赖此属性（参考 https://cygwin.com/cygwin-ug-net/using.html#pathnames-symlinks )，
导致 samba 共享上的 Cygwin 不能正常工作。
解决办法是打开映射（推荐？）或使用 `user_xattr` 存储 dos 属性。

参考:

* https://launchpad.net/ubuntu/xenial/amd64/libpam-smbpass/
* Why is package libpam-smbpass removed? https://lists.ubuntu.com/archives/ubuntu-devel-discuss/2016-March/016298.html

