ubuntu 16.04 kuai su shezhi
===

## install

```
menuentry 'netboot1604' {
	linux /netboot1604/linux \
		locale=en_US.UTF-8 \
		console-setup/ask_detect=false \
		keyboard-configuration/layoutcode=us \
		\
		netcfg/get_hostname=ali-59375n \
		netcfg/get_domain= \
		\
		url=http://a.oolap.com/ubuntu1404.seed \
		\
		#debian-installer/exit/poweroff=true \
	
	initrd /netboot1604/initrd.gz
}
```

preseed

``
tasksel tasksel/first multiselect standard, ubuntu-mate-desktop
d-i pkgsel/include string openssh-server vim curl debconf-utils aptitude tmux
``

qi ta she zhi xiang shenglue.

```
# vim 配置
sudo tee /etc/vim/vimrc.local <<'EOF'
set ts=4 sw=4 "nu
"set noet
set nobackup
set backupdir=/tmp,.
EOF
#>

sed -re '/^\s*set\s+backup/ s#^#"#' /usr/share/vim/vim7*/vimrc_example.vim > ~/.vimrc

# adduser 用户名允许使用 "."
sudo sed -i '/^NAME_REGEX=/ d; /^#NAME_REGEX=/ a \''
NAME_REGEX="^[a-z][-a-z0-9_.]*$"
' /etc/adduser.conf

sudo mv /usr/share/themes/Ambiant-MATE/gtk-2.0/apps/gnome-terminal.rc{,-bak}
sudo mv /usr/share/themes/Ambiant-MATE/gtk-3.0/apps/gnome-terminal.css{,-bak}

* zuo shang jiao cai dan, da kai "System" -> "Preferences" -> "Personal" -> "Language Support", 
"Language", dian ji "Install/Remove Languages...", 
shuru "chinese" zhaodao bing xuan zhong "Chinese(simplified)", dian ji "Apply".

sudo aptitude install -y shutter
sudo aptitude install -y git gitk
sudo aptitude install -y gconf-editor
sudo aptitude install -y flashplugin-installer
sudo aptitude install -y ibus-sunpinyin ibus-pinyin

sudo adduser --gecos '' --gid 1000 observer.hany
sudo usermod -a -G 4,24,27,30,46,113,129 observer.hany
sudo chfn -o umask=0002 observer.hany

tuichu dangqian yonghu, yuyan xuanze zhongwen "zh_CN" deng lu observer.hany,

* you xia jiao ZHUO mian qie huan qi youjian "Preferences", "Number of workspaces" jian xiao wei 1.
* "电源管理", 关闭笔记本上盖时 "不执行动作", 电池供电空闲30分钟后转入睡眠, 按下电源按钮时 "关机".
* 状态栏语言图标右键, "首选项", "常规" tab, "快捷键" 修改为 "Control+Space", 
"输入法" tab, 点击 "添加" -> "汉语" -> "SunPinyin".
* shutter, "Edit" -> "Preferences", "Main" tab, "Sava" xuan zhe "Do not save file automatically".

```

