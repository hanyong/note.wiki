bash 小技巧
===

## 重新进入当前目录

```
cd .
```

## 列举隐藏文件

清空当前文件夹:

```
rm -rf * .[^.]*
```

## 打印调试信息

```
bash -x a.sh
```

```
env SHELLOPTS=xtrace xxx
```

启动 bash 前设置 `SHELLOPTS` 显式打开 `set` 设置项, 并且能递归到子进程.
启动 bash 后对应值为所有开启的设置项.

````
$ echo $SHELLOPTS
braceexpand:emacs:hashall:histexpand:history:interactive-comments:monitor

$ SHELLOPTS=xtrace bash -c 'echo $SHELLOPTS'
bash: SHELLOPTS: 只读变量
braceexpand:hashall:interactive-comments

$ env SHELLOPTS=xtrace bash -c 'echo $SHELLOPTS'
+ echo braceexpand:hashall:interactive-comments:xtrace
braceexpand:hashall:interactive-comments:xtrace
```

相似的 `BASHOPTS` 对应 `shopt` 设置项.
