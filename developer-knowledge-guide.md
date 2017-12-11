开发者知识指南
===

2017-12-07

## 写作

* 2017-12 绘图，[PlantUML](http://plantuml.com/)，简易文档：[plantuml](http://ogom.github.io/draw_uml/plantuml/)。

## XML 处理

* 2017-12 Java 标准库 [JAXP](https://docs.oracle.com/javase/tutorial/jaxp/)
* 2017-12 [jdom](http://www.jdom.org/)

## HTTP

* 2017-12 HTTP 请求使用 gzip 压缩。

	apache 可使用 [SetInputFilter](http://httpd.apache.org/docs/2.4/mod/core.html#setinputfilter) 配置 [mod_deflate](http://httpd.apache.org/docs/2.4/mod/mod_deflate.html)。
nginx 参考 [Nginx与Gzip请求](https://huoding.com/2013/09/02/283)，
可使用 [lua-nginx-module](https://github.com/openresty/lua-nginx-module) 和 [lua-zlib](https://github.com/brimworks/lua-zlib)。

	```lua
local zlib = require "zlib"
local encoding = ngx.req.get_headers()["Content-Encoding"]
if encoding == "gzip" then
    local body = ngx.req.get_body_data()
    if body then
        local stream = zlib.inflate()
        ngx.req.set_body_data(stream(body))
    end
end
	```

