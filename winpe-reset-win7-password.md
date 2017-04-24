使用 WinPE 重置 win7 密码
===

1. 准备一只 U 盘做启动盘, U 盘里的数据会被全部删掉。

2. 下载 [UltraISO_9.6.5.3237_green_cn_DownG.com.rar](http://a.oolap.com/windows/UltraISO_9.6.5.3237_green_cn_DownG.com.rar) 和
[Win10PE_x64.iso](http://a.oolap.com/windows/Win10PE_x64.iso) (617M, 需要下载很长时间)。

3. 解压 `UltraISO_9.6.5.3237_green_cn_DownG.com.rar`, 运行里面的 `UltraISO`,
打开下载的 `Win10PE_x64.iso` 文件。

    ![](winpe-reset-win7-password/1-open-iso.jpg)

4. U 盘插到电脑上。点 "启动" 菜单, 选择 "写入硬盘映像..."。

    ![](winpe-reset-win7-password/1-select-write.jpg)

5. "硬盘驱动器" 选择 U 盘, "写入方式" 选择 "USB-HDD+ v2", 点击 "写入"。弹出确定继续操作, 点击 "是"。

    ![](winpe-reset-win7-password/3-write.jpg)

6. 操作完成后点击 "返回", 关闭 "UltraISO" 软件, 弹出 U 盘, U 盘启动盘制作完成。

7. 把 U 盘插到要恢复密码的电脑上, 用 U 盘启动电脑。
一般是开机按 F11 或 F12 或 DEL (不同电脑操作方式不同), 选择从 U 盘启动。

8. 启动成功后从开始菜单打开 "系统解密" -> "Ntpwedit"。

    ![](winpe-reset-win7-password/4-start-menu.jpg)

9. 选择系统密码文件 SAM 的路径, 通常默认路径 "C:\WINDOWS\SYSTEM32\CONFIG\SAM" 即是正确的。

    ![](winpe-reset-win7-password/5-reset.jpg)

    点击 "打开", 选择要操作的用户, 点击 "更改密码", 输入新密码, 为空表示无密码, 点击 "确定", "保存更改", "退出"。

10. 重启系统后即可用新密码登录系统。

