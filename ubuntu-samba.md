ubuntu samba 配置
===

ubuntu 16.04 安装配置 samba 服务, 实现与 windows 共享文件.

安装:

```sh
#sudo aptitude install samba libpam-smbpass
sudo aptitude install samba
```

ubuntu 16.04 下貌似 `libpam-smbpass` 没了.

参考:
* https://launchpad.net/ubuntu/xenial/amd64/libpam-smbpass/
* Why is package libpam-smbpass removed? https://lists.ubuntu.com/archives/ubuntu-devel-discuss/2016-March/016298.html

samba 配置参考:
* Securing File and Print Server: https://help.ubuntu.com/lts/serverguide/samba-fileprint-security.html
* `man 5 smb.conf`

编辑 `/etc/samba/smb.conf` 添加如下全局配置:

```
# default user
security = user
# default yes
browseable = yes
# default auto
case sensitive = yes
# default yes
preserve case = yes
# default 0744
create mask = 0664
# default 0775
directory mask = 0775
```

取消注释 "homes":

```
[homes]
;   comment = Home Directories
;   browseable = no
```

注释掉默认的 "printers":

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

添加共享配置:

```
[repo]
    path = /repo

[windata]
    path = /repo/windata
    create mask = 0755
```

"windata" 设置 "create mask = 0755" 以允许 windows 保存可执行文件和安装程序.

如果没有安装 `libpam-smbpass`, 那么还需要运行 `smbpasswd` 专门为 samba 服务添加用户和设置密码.

```
sudo smbpasswd -a $USER
```

