semantic-ui 使用
===

## 修改 google 字体引用

semantic-ui 使用了 google 字体, 有时会导致页面打开很慢或无法打开。

grep 看了一下, 有 4 个文件引用了 google 字体 URL:

```
$ grep -F 'fonts.googleapis.com' bower_components/semantic/dist/ -Ro
bower_components/semantic/dist/semantic.min.css:fonts.googleapis.com
bower_components/semantic/dist/components/site.min.css:fonts.googleapis.com
bower_components/semantic/dist/components/site.css:fonts.googleapis.com
bower_components/semantic/dist/semantic.css:fonts.googleapis.com
```

baidu 了一下, 国内可使用 360 google 字体加速, 将域名替换为 fonts.useso.com 即可:

```
find bower_components/semantic/dist/ -type f -exec grep -Fq 'fonts.googleapis.com' {} \; -print | xargs sed -r 's#fonts\.googleapis\.com#fonts.useso.com#g' -i
```

