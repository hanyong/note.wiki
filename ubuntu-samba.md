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

参考:

* https://launchpad.net/ubuntu/xenial/amd64/libpam-smbpass/
* Why is package libpam-smbpass removed? https://lists.ubuntu.com/archives/ubuntu-devel-discuss/2016-March/016298.html

