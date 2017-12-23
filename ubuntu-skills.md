ubuntu 使用技巧
===

* 2017-12 只安装安全更新。

	可通过 GUI （如 software-properties-gtk ）配置 apt 自动安装安全更新。
如果不想自动安装，可通过如下命令只安装安全更新。

	```
sudo aptitude update
sudo unattended-upgrade -d
	```

	参考：[How can I install just security updates from the command line?](https://askubuntu.com/questions/194/how-can-i-install-just-security-updates-from-the-command-line)

