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

从中可推断:

1. 将派生类指针强制转换为基类指针后, 派生类信息丢失, 类似于直接访问匿名字段。
推测是否 go 语言不包含运行时类型信息 (RTTI), 反射信息只在代码层面(?)。

2. 直接使用类名访问匿名字段只是 go 语言层面的一个功能, 
外部序列化 (如 json) 并不识别这个 "匿名字段名"。
同时在 go 语言层面匿名字段也占用了一个名字, 不允许出现其他同名字段。

从 go 的 reflect 功能介绍看, go 是包含 RTTI 的。
那么应该是 go 的指针也是静态类型强类型, 派生类指针只能做强转, 不能直接赋值。
希望一个变量持有动态类型, 可以使用 `interface{}` 类型。
强转涉及到类型信息的重建, 如果只是发现动态变量的实际类型, 
可使用 `a.(Type)` type assertion 语法。

参考如下代码:

```
package main 

import (
	"fmt"
	"reflect"
	"unsafe"
)

type A struct {
	X int
}

type B struct {
	A
	Y int
}

func main() {
	var b = &B{ A{ 3, }, 5, }
	var a = (interface{})((*A)(unsafe.Pointer(b)))
	var t = reflect.TypeOf(a)
	fmt.Println(b, a, t)
	
	a2, ok := a.(*A)
	if !ok {
		fmt.Println("ERROR: can't cast a to A")
	}
	fmt.Println(a2)
	
	b2, ok := a.(*B)
	if !ok {
		fmt.Println("ERROR: can't cast a to B")
	}
	fmt.Println(b2)
}
```

输出如下:

```
&{{3} 5} &{3} *main.A
&{3}
ERROR: can't cast a to B
<nil>
```

更进一步, go 还提供了 type switch 语法, 
参考: https://newfivefour.com/golang-interface-type-assertions-switch.html .

```
switch v := anything.(type) {
	case string:
		fmt.Println(v)
	case int32, int64:
		fmt.Println(v)
	case SomeCustomType:
		fmt.Println(v)
	default:
		fmt.Println("unknown")
}
```

