ubuntu 16.04 快速配置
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

## 全局配置

```
# inputrc
cat <<'EOF' | sudo tee /etc/skel/.inputrc
$include /etc/inputrc

# mappings for Ctrl-up-arrow and Ctrl-down-arrow for history search
"\e[1;5A": history-search-backward
"\e[1;5B": history-search-forward
EOF
cp /etc/skel/.inputrc ~/

# fix grub config
sudo sed -r -e 's/^(GRUB_DEFAULT=).*/\1saved/g' -e '/^GRUB_HIDDEN/ s/^/#/g' -e 's/^(GRUB_TIMEOUT=).*/\13/g' -e 's/^(GRUB_CMDLINE_LINUX_DEFAULT=).*/\1"quiet"/g' -e $'/^GRUB_CMDLINE_LINUX=/ a\\\nGRUB_DISABLE_SUBMENU=y' -e '/^GRUB_DISABLE_SUBMENU=/ d' /etc/default/grub -i
sudo update-grub

# adduser 用户名允许使用 "."
sudo sed -i '/^NAME_REGEX=/ d; /^#NAME_REGEX=/ a \''
NAME_REGEX="^[a-z][-a-z0-9_.]*$"
' /etc/adduser.conf

# fix terminal color
sudo mv /usr/share/themes/Ambiant-MATE/gtk-2.0/apps/gnome-terminal.rc{,-bak}
sudo touch /usr/share/themes/Ambiant-MATE/gtk-2.0/apps/gnome-terminal.rc
sudo mv /usr/share/themes/Ambiant-MATE/gtk-3.0/apps/gnome-terminal.css{,-bak}
sudo touch /usr/share/themes/Ambiant-MATE/gtk-3.0/apps/gnome-terminal.css
# fix tooltip color
sudo sed -i -r -e 's/tooltip_bg_color\:\#\w+/tooltip_bg_color:#FFFFAF/' \
-e 's/tooltip_fg_color\:\#\w+/tooltip_fg_color:#000000/' \
/usr/share/themes/Ambiant-MATE/{gtk-2.0/gtkrc,gtk-3.0/settings.ini}

sudo update-locale --reset LANG=en_US.UTF-8
sudo locale-gen zh_CN.UTF-8 zh_CN.GBK

# `/etc/apt/sources.list` 添加如下一行:
# deb http://archive.ubuntukylin.com:10006/ubuntukylin/ xenial main
sudo sed -i -e '/ubuntukylin/ d' -e '4 a \
deb http://archive.ubuntukylin.com:10006/ubuntukylin/ xenial main' /etc/apt/sources.list
sudo apt-key adv --keyserver keyserver.ubuntu.com --recv-keys 8D5A09DC9B929006
sudo aptitude update

# vim 配置
sudo aptitude install vim
sudo tee /etc/vim/vimrc.local <<'EOF'
set ts=4 sw=4 "nu
"set noet
set nobackup
set noundofile
set backupdir=/tmp
set undodir=/tmp
EOF
#>
sed -re '/^\s*set\s+backup/ s#^#"# ; /^\s*set\s+undofile/ s#^#"#' /usr/share/vim/vim7*/vimrc_example.vim | sudo tee /etc/skel/.vimrc
cp /etc/skel/.vimrc ~/

# tmux
sudo aptitude install -y tmux
sudo tee /etc/tmux.conf <<'EOF'
set -g history-limit 5000
set -g default-terminal 'xterm'
set -g xterm-keys on
#set -g alternate-screen off
set -ga terminal-overrides ',xterm*:smcup=:rmcup='

set -g prefix C-a
unbind-key C-b
bind-key C-a send-prefix
set -g mode-keys vi
set -g status-keys vi
EOF
#>

sudo aptitude install -y language-pack{,-gnome}-zh-hans
#sudo aptitude install -y ibus-sunpinyin
sudo aptitude install -y sogoupinyin
# "开始" -> "系统" -> "首选项" -> "个人" -> "语言支持",
# "键盘输入法系统修改为 "fcitx", 配置 sogou 输入法。

sudo aptitude install -y flashplugin-installer
sudo aptitude install -y git
sudo aptitude install -y gitk git-cola
# 交换复制完整路径 (默认 COPY, Ctrl-C) 和相对路径 (默认 CUT, Ctrl-X) 两个快捷键.
sudo sed -r -i -e '/hotkeys\.COPY/ { s#hotkeys\.COPY#hotkeys.CUT#g ; b } ; s#hotkeys\.CUT#hotkeys.COPY#g' /usr/share/git-cola/lib/cola/widgets/status.py
#sudo aptitude install -y gconf-editor
sudo aptitude install -y shutter

sudo adduser --gecos '' --gid 1000 observer.hany
sudo usermod -a -G 4,24,27,30,46,113,129 observer.hany
sudo chfn -o umask=0002 observer.hany
```

## 修改默认配置

参考: http://askubuntu.com/questions/214168/default-gconf-and-dconf-for-all-users (未测试)

`/usr/share/glib-2.0/schemas/` 目录下创建 `*.gschema.override` 配置, 覆盖默认配置.

## 个人配置

退出当前用户, 语言选择中文 "zh_CN" 重新登录.

* 下面板 "工作区切换器" 右键 "Preferences", "Number of workspaces" 设置为 1.
"显示桌面" 和 "回收站" 移动到上面板右上角, 删除所有插件: 任务栏, 工作区切换器。
添加 Mate "主菜单" 和 "Dock".
右键 "属性" 取消 "扩展", 大小修改为 48 像素, 拖到屏幕左边.
"Dock" 右键, "Dock Preferences", "Indicators" tab 勾选 "Display an indicator for each open window".
"Windows" tab, 选择 "Restore all of clicked app's windows".
* 上面板删除右上角关机按钮, "显示桌面" 和 "回收站" 移动到最右边. 时间和日历插件设置当前城市.
删除左侧插件: menu bar 和图标, 属性取消 "扩展", 拖到右下角.
* 电源管理. 主菜单 "系统" -> "控制中心" -> "电源管理", 
关闭笔记本上盖时选择 "不执行动作", 电池供电空闲30分钟后转入睡眠, "常规" tab 按下电源按钮时 "关机".

```
# cli 操作 (未验证)
gsettings set org.gnome.settings-daemon.plugins.power lid-close-ac-action nothing
gsettings set org.gnome.settings-daemon.plugins.power lid-close-battery-action nothing
gsettings set org.gnome.settings-daemon.plugins.power sleep-inactive-battery-timeout 1800
gsettings set org.gnome.settings-daemon.plugins.power button-power shutdown
```

* 打开 shutter, "Edit" -> "Preferences", "Main" tab, "Sava" xuan zhe "Do not save file automatically".

```
sed -re '/^\s*set\s+backup/ s#^#"# ; /^\s*set\s+undofile/ s#^#"#' /usr/share/vim/vim7*/vimrc_example.vim > ~/.vimrc
sed -r -i '/^LANG=/ q; d' ~/.pam_environment

## pluma
# "查看" tab, 取消 "启用自动换行
gsettings set org.mate.pluma wrap-mode GTK_WRAP_NONE
# "编辑器" tab, 选中 "启用自动缩进"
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
# 配置文件首选项, "常规" tab, 勾选 "允许粗字体"
#gsettings set org.mate.terminal.profiles.default allow-bold true
# 勾选 "使用自定义默认终端大小", 默认大小设置 132x34.
#gsettings set org.mate.terminal.profiles.default use-custom-default-size true
#gsettings set org.mate.terminal.profiles.default default-size-columns 132
#gsettings set org.mate.terminal.profiles.default default-size-rows 34
# "滚动" tab, 回滚设置 "5120" 行
#gsettings set org.mate.terminal.profiles.default scrollback-lines 5120

# 禁用 "<Alt>F5" 全局快捷键, 避免与 eclipse m2e "Update Project..." 快捷键冲突.
# "开始" -> "系统" -> "控制中心", 打开 "键盘快捷键", 
# "窗口管理" 组找到 "恢复窗口", 默认快捷键为 "<Alt>F5", 清除该快捷键.
# 命令行 tips: 找到上述窗口进程为 "mate-keybinding-properties", 
# dconf-editor 搜索 "keybind" 找到配置路径.
gsettings set org.mate.Marco.window-keybindings unmaximize disabled
```

