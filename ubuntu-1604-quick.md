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

其他配置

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

sudo update-locale --reset LANG=en_US.UTF-8
sudo locale-gen zh_CN.UTF-8 zh_CN.GBK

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
sudo aptitude install -y gnome-terminal gedit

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

* 显示桌面移动到右上角, 删除右上角关机按钮.
* 下 panel 删除所有配件: 任务栏, workspace 切换器和回收站, 添加 "Mate 主菜单" 和 "Dock". 
属性取消 "扩展", 拖到左边, 大小修改为 48 像素.
"Dock" 右键, "Dock Preferences", "Indicators" tab 勾选 "Display an indicator for each open window".
"Windows" tab, 选择 "Restore all of clicked app's windows".
* 上 panel 删除左边所有项目: menu bar 和图标, 属性取消 "扩展", 拖到右下角.

```
sed -r -i '/^LANG=/ q; d' ~/.pam_environment

## pluma
# "查看" tab, 取消 "启用自动换行
gsettings set org.mate.pluma wrap-mode GTK_WRAP_NONE
# "编辑器" tab, 选中 "启用自动换行"
gsettings set org.mate.pluma auto-indent true
# "字体和颜色" tab, 配色方案选择 "Classic"
gsettings set org.mate.pluma color-scheme classic

## gedit
# "编辑" -> "首选项".
# "查看" tab, 勾选 "显示行号", 取消 "启用自动折行"
gsettings set org.gnome.gedit.preferences.editor display-line-numbers true
gsettings set org.gnome.gedit.preferences.editor wrap-mode none
# 勾选 "突出显示当前行"
gsettings set org.gnome.gedit.preferences.editor highlight-current-line true
# "编辑器" tab, "制表符宽度" 修改为 "4", 勾选 "启用自动缩进", 取消 "在保存前创建备份文件".
gsettings set org.gnome.gedit.preferences.editor tabs-size 4
gsettings set org.gnome.gedit.preferences.editor auto-indent true
gsettings set org.gnome.gedit.preferences.editor create-backup-copy false
# "使用空格代替制表符插入"
#gsettings set org.gnome.gedit.preferences.editor insert-spaces true
# 显示文件末尾换行符
# @see https://bugs.launchpad.net/ubuntu/+source/gedit/+bug/379367
gsettings set org.gnome.gedit.preferences.editor ensure-trailing-newline false

# mate-terminal
# FIXME: 不能使用命令行设置, 只能手动操作.
# 配置文件首选项, "常规" tab, 勾选 "使用自定义默认终端大小", 默认大小设置 132x34.
#gsettings set org.mate.terminal.profiles.default use-custom-default-size true
#gsettings set org.mate.terminal.profiles.default default-size-columns 132
#gsettings set org.mate.terminal.profiles.default default-size-rows 34
# "滚动" tab, 回滚设置 "5120" 行
#gsettings set org.mate.terminal.profiles.default scrollback-lines 5120
```
