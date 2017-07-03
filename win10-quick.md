win10 快速设置

1. "系统属性" -> "性能" 优化设置，关闭防火墙。

2. 关闭 ”Windows defender" 和小娜，设置如下注册表项：

```
"HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender" DisableAntiSpyware REG_DWORD 0
"HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" AllowCortana REG_DWORD 0
```
