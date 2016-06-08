go 语言继承与匿名字段
===

从对象布局上来说, 派生类实际上是在基类后面添加字段。
go 语言直接将基类书写在派生类字段前面表示 "继承"。
代码如下:

```go
type A struct {
	X int
	Y int
}

type B struct {
	A
	Z int
}
```

A 本质上是一个匿名字段, 外层结构体可以直接访问匿名字段的成员, 类似 C 语言中匿名 union 的用法。
结构体可以有多个匿名字段, 因而可以支持 "多重继承"。
匿名字段不一定要在最前面, 在中间或任意位置都可以, 即可以自由安排对象布局。
另外, 结构体也可以直接通过类名访问到匿名字段。

参考如下代码:

```go
package main

import (
	"fmt"
	"strings"
	"os"
	"unsafe"
	"encoding/json"
)

type A struct {
	X int
	Y int
}

type B struct {
	A
	Z int
}

func main() {
	b := B{ A{1, 2,}, 3, }
	json.NewEncoder(os.Stdout).Encode(b)
	fmt.Println(b.A, b.X, b.A.X)
	fmt.Println(unsafe.Pointer(&b), unsafe.Pointer(&b.A))
	fmt.Println("----")
	
	var a *A = (*A)(unsafe.Pointer(&b))
	json.NewEncoder(os.Stdout).Encode(a)
	fmt.Println("----")

	for _, e := range []string{ "{\"X\": 5}", "{\"A\": {\"X\": 5}}", } {
		var p *B
		err := json.NewDecoder(strings.NewReader(e)).Decode(&p)
		fmt.Println(p, err)
	}
	fmt.Println("----")
}
```

运行输出为:

```
{"X":1,"Y":2,"Z":3}
{1 2} 1 1
0xc820012360 0xc820012360
----
{"X":1,"Y":2}
----
&{{5 0} 0} <nil>
&{{0 0} 0} <nil>
----
```

从中可推断如下信息:

1. 将派生类指针强制转换为基类指针后, 派生类信息丢失, 类似于直接访问匿名字段。
推测 go 语言不包含运行时类型信息 (RTTI), 反射信息只在代码层面。
按照 go 的设计, 反射代码能看到所有代码和所有类型信息, 因此可以实现反射(?)。

2. 直接使用类名访问匿名字段只是 go 语言层面的一个功能, 
外部序列化 (如 json) 并不识别这个 "匿名字段名"。
同时在 go 语言层面匿名字段也占用了一个名字, 不允许出现其他同名字段。

