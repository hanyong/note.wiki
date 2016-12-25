spring boot: java web 开发进化史
===

web 开发哪家强, 牧童遥指 java servlet。
java servlet 容器包装了 http 连接, 请求解析, 响应构造等内容, 并封装成 java 对象。
开发者只需要实现一个 servlet 方法, 可能只有几行代码, 即可实现一个 http 服务。

大概从 2007 年开始接触 java 和 spring, 算起来差不多有 10 年之久。
那时候 spring 还是 `2.0`, `2.5` 版本, maven 也还没有出现。
那时候学习的技术栈, 却一直用了很多年。
最近一两年重温了一下 spring, 才发现这几年来 spring 也有了许多突飞猛进的变化。
本文尝试从传统 java servlet 开发讲起, 梳理 java web 开发技术演变和进步。
本文示例代码 [java-web-dev](https://github.com/hanyong/java-web-dev),
为了跟随潮流示例代码使用了较新版本的软件包及 maven 编译, 但所展示的传统技术是不变的。

## java servlet 快速指南

java servlet 属于 JavaEE 的一部分, 是要拿来卖钱的商业产品。
好在开源社区也有成熟流行的 servlet 容器实现, 如 tomcat 和 jetty。

前面我们说到实现一个 http 服务只需要写一个 servlet 方法, 示例如下。

```java
public class HelloServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		PrintWriter out = resp.getWriter();
		String name = req.getParameter("name");
		out.printf("Hello %s!\n", name);
	}
	
}
```

servlet 设计也采用了面向接口编程, 
抽象类 `HttpServlet` 和接口 `HttpServletRequest`, `HttpServletResponse` 由 servlet-api 提供, 而接口实现由容器提供。
`HttpServlet` 包含多个方法, 对应不同的 http 方法, 如 GET, POST 等, 默认实现为返回错误。
如果希望 GET, POST 返回相同的结果, 可提供一个公共方法让两者直接调用, JSP 即是这样做的。

每个 webapp 有一个配置文件, 位于 `WEB-INF/web.xml`。
通常应用目录下的文件会被当做静态资源, 而 `WEB-INF` 是个特殊的目录, 这个目录禁止被作为静态资源访问,
因此 `classes`, `lib` 等文件都放在这个目录下。
要访问到 servlet, 可添加配置如下。

```xml
<?xml version="1.0" encoding="UTF-8"?>
<web-app version="3.1" xmlns="http://xmlns.jcp.org/xml/ns/javaee" xmlns:xml="http://www.w3.org/XML/1998/namespace"
	xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:schemaLocation="http://xmlns.jcp.org/xml/ns/javaee http://xmlns.jcp.org/xml/ns/javaee/web-app_3_1.xsd ">

	<servlet>
		<servlet-name>hello</servlet-name>
		<servlet-class>com.example.javawebdev.HelloServlet</servlet-class>
	</servlet>
	<servlet-mapping>
		<servlet-name>hello</servlet-name>
		<url-pattern>/hello</url-pattern>
	</servlet-mapping>

</web-app>
```

以上配置实例化了一个名为 `hello` 的 servlet, 并指定 URL `/hello` 映射到此 servlet。

>`url-pattern` 只支持 4 种匹配模式:
>
>0. 前缀为 `/`, 后缀为 `/*`, 如 `/api/*`, 表示按访问路径前缀匹配.
>0. 前缀为 `*.`, 如 `*.do`, 表示按扩展名匹配.
>0. 根路径 `/`, 表示默认映射, 即其他映射都不匹配时匹配此映射.
>0. 否则为精确匹配。注意精确匹配必需包含前缀 `/`。
>
>由此可知, 如果希望只精确匹配根路径 `/`, 无法实现, 会被识别为默认匹配。

至此第一个 java web 应用开发完毕, 完整代码参考示例代码 tag `v1-servlet`。
如何部署呢?
一个 java web 应用可打包为一个文件夹或一个 war 包, 其内部目录结构是完全一样的。
为了共享节约资源, servlet 容器被设计为可部署多个 web 应用, 还可以动态部署和卸载应用。
一个应用对应一个 ServletContext, 不同应用添加不同的 URL 前缀访问, 叫做 `context path`。
以 tomcat 为例, `webapps` 目录下一个子目录或 war 包即为一个应用, 目录或 war 包名即为 `context path`。
如果希望直接以根路径访问, 则使用特殊名字 `ROOT` 命名。
将 tomcat `webapps` 目录清空, 打包 web 应用, 将打包文件夹拷贝到 `webapps` 目录下命名为 `ROOT`, 启动 tomcat 即完成应用部署。
可见, 传统的部署模式相对复杂, 但线上应用部署频率不高, 长久以来都在采用这种方式部署。
开发测试环境需要频繁修改代码重新部署时, 就显得极为不方便。

## 嵌入式部署 java webapp

如何更方便的部署 webapp?
许多 IDE 插件尝试自动化重新部署, 然而都做的不好用。
tomcat 7.0 有一个 [virtual webapp](https://tomcat.apache.org/tomcat-7.0-doc/config/context.html#Virtual_webapp) 的功能 (tomcat 8.5 貌似没看到相关文档),
旨在不打包的情况下直接部署 webapp, 然而需要书写 context 配置文件, 特别是要写 classpath, 难以直接使用。
相对较好的算是利用类似原理制作的 eclipse run-jetty-run 插件,
而且容器 jar 包不由 IDE 管理, 需要调试容器相关功能也比较麻烦, 插件容器产品和版本跟线上不一样也有可能导致问题。

另一种思路是, 不再把容器当做一个外部的平台, 而是当着一个 3 方库, 以写一个普通 java 应用的方式把 servlet 容器的能力引入进来。
tomcat 和 jetty 都支持这种方式, 叫做嵌入式运行, 即把 servlet 容器嵌入到普通应用中。
以这种方式, 可以像普通应用一样运行、调试 web 应用, 方便不少。
线上也可以使用这种方式运行, 保证容器功能和版本一致。

以 tomcat 8.5.6 为例, 首先引入 maven 依赖如下:

```xml
		<dependency>
			<groupId>org.apache.tomcat.embed</groupId>
			<artifactId>tomcat-embed-core</artifactId>
		</dependency>
```

注意:
* `org.apache.tomcat.embed` 是对 tomcat 代码的重写打包, `tomcat-embed-core` 是其核心组件的杂合包, 包含了 catalina engine, servlet-api 等内容。
* `javax.servlet-api` 是标准 servlet-api 包, 由于 tomcat 自己重写了 servlet-api 定义而没有依赖该包, 这个依赖可以去掉以避免冲突。

启动嵌入式 tomcat 的基本代码如下:

```java
public class App {

	public static void main(String[] args) throws Exception {
		Tomcat tomcat = new Tomcat();
		tomcat.setBaseDir("tomcat");
		tomcat.start();
		tomcat.getServer().await();
	}
	
}
```

这样只是启动空容器, 没有部署应用。要部署应用, `start()` 前需要再加两行代码如下:

```java
		File webapp = new File("src/main/webapp").getAbsoluteFile();
		tomcat.addWebapp("", webapp.getPath());
```

webapp 路径默认是相对于 tomcat base 下的 `webapps` 目录, 因此这里使用了绝对路径。
注意 tomcat 提供了 `addWebapp()` 与 `addContext()` 两个方法, 
`addWebapp()` 与 tomcat 独立运行时部署 webapp 的方式一致, 而 `addContext()` 是完全编程化的方式设置 Context。
为了简化起见我们使用 `addWebapp()`, 这时默认会启用 jsp 支持, 因此需要再增加支持 jsp 的 maven 依赖如下:

```xml
		<dependency>
			<groupId>org.apache.tomcat.embed</groupId>
			<artifactId>tomcat-embed-jasper</artifactId>
		</dependency>
```

至此, 使用嵌入式 tomcat 就开发完成, 完整代码参考示例代码 tag `v2-embed-tomcat`。
程序启动后可看到 tomcat 日志输出, tomcat juli log 默认还是使用 jdk 日志。
tomcat 启动完成后即可成功访问应用 URL。

需要注意的是, tomcat 会为每个 webapp 创建一个 WebappClassLoader, 由于我们这样部署时 `WEB-INF` 目录下没有 classes 和 lib 目录,
实际上所有类都是用 tomcat 的 ClassLoader (这里即系统 ClassLoader) 加载的。
如果我们把应用 classes (即 HelloServlet) 拷贝到 `WEB-INF` 目录下, 这些类就会由 WebappClassLoader 加载了。
多 ClassLoader 本来是为容器与应用隔离, 多应用隔离考虑, 在嵌入式单应用场景下, 所有 class 都由一个 ClassLoader 加载没有问题。

