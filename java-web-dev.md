Java Spring Web 开发进化史
===

Web 开发哪家强, 牧童遥指 Java Servlet。
Servlet 容器实现了 HTTP 连接管理，请求解析，响应构造等逻辑，
开发者只需要实现一个 Servlet 方法，可能只有几行代码，即可提供一个 HTTP 服务。

大学时开始接触 Java Servlet 和 Spring，算起来已有 10 年。
那时候的学习经验和技术栈，却一直用到现在。
那时候 Spring 还是 `2.0/2.5` 版本，Maven 还没有出现。
这些年来 Java 和 Spring 有了许多长足的进步，[Vert.x](http://vertx.io/) 等新框架也开始流行。
理解这些技术的思想和设计，可以帮助我们开发优秀的程序，做出正确决策。
本文尝试从传统的 Java Servlet 开发讲起，梳理这些年 Java Spring Web 开发的演变和进步，也是对自我学习的梳理和重温。
本文示例代码在 github 上 [java-web-dev](https://github.com/hanyong/java-web-dev)。

## Java Servlet 快速开发

Java Servlet 是 JavaEE 的一部分, 是拿来卖钱的商业产品。
也有许多成熟流行的免费开源实现，如 tomcat， jetty 等。

如前面所说，Servlet 容器实现了 HTTP 连接管理，请求解析，响应构造等逻辑，
真正的 HTTP 请求处理逻辑定义为 Servlet 接口，即 `javax.servlet-api`，由应用开发者实现。
如一个最简单的 HTTP 服务只需要实现 `HttpServlet` 的 `doGet()` 方法即可。

```java
public class HelloServlet extends HttpServlet {

	private static final long serialVersionUID = 1L;

	@Override
	protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
		String name = req.getParameter("name");
		resp.setContentType("text/plain");
		PrintWriter out = resp.getWriter();
		out.printf("Hello Servlet %s\n", name);
	}
	
}
```

* Java Servlet 也采用了面向接口编程的设计，通过 Servlet API 将应用与容器解耦，
应用开发时只需要依赖 `javax.servlet-api`，不需要依赖具体容器。
* `HttpServlet` 包含多个方法, 对应不同的 HTTP 方法, 如 GET, POST 等, 默认实现为返回错误。
如果希望 GET, POST 返回相同的结果, 可提供一个公共方法让两者直接调用, JSP 即是这样做的。
* Servlet 方法（如 `doGet()`）返回后 Servlet 容器会自动构造响应返回给客户端。
不需要调 `out.flush()`，其表示立即将当前响应发送到客户端，将导致使用 chunked 传输编码。

一个 Java webapp 可打包为一个文件夹（或 war 包），结构如下：

```
webapp/
├── WEB-INF/
│   ├── classes/
│   ├── lib/
│   └── web.xml
└── index.html
```

* 这个文件夹下的文件通常被作为静态资源访问（tomcat 下把应用根目录叫做 `docBase`）。
* `WEB-INF` 是个特殊的目录, 不会被作为静态资源访问，这个目录下通常包含应用配置（`web.xml`及其他配置），类（`classes`）和依赖库（`lib`）等文件。
`javax.servlet-api` 等依赖库由容器提供，不需要打包到应用，Maven 中使用 `provided` scope 识别。
* `web.xml` 是 Java webapp 的核心配置文件，在传统 Java webapp 中是必不可少的，用于配置应用 Listener，Servlet，Filter 等。
* Maven 项目默认使用 `src/main/webapp` 作为应用根目录，保存应用静态资源和配置等。
打包应用时只需要在此目录（Maven 将其拷贝到打包目录）下添加类和依赖库即可。

`web.xml` 示例配置如下：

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

* 该配置创建了一个名为 `hello` 的 Servlet, 映射访问 URL `/hello` 的请求由此 Servlet 处理。

* Servlet 通常是单例，可使用 `<init-param>` 进行简单 `name`/`value` 对配置，`Servlet.init(ServletConfig config)` 方法可获取配置。

* `url-pattern` 只支持 4 种匹配模式:

	0. 路径前缀匹配, 如 `/api/*`.
	0. 扩展名匹配, 如 `*.do`.
	0. 默认匹配 `/`, 即其他映射都不匹配时匹配此映射.
	0. 否则为精确匹配。注意精确匹配必需包含前缀 `/`。

	由此可知, 无法实现精确匹配根路径 `/`, 会被识别为默认匹配。可使用 `<welcome-file-list>` 配置根路径默认访问的页面。

早期计算机资源十分珍贵，为了灵活性和共享节约资源，Servlet 容器被设计为可部署多个 webapp。
一个 webapp 对应一个 ServletContext, 通过不同的 URL 前缀（叫做 `context path`）访问。
如 tomcat `webapps` 目录下一个子目录或 war 包即为一个应用，
目录或 war 包名即为 `context path`，特殊命名 `ROOT` 表示直接以根路径访问。

打包应用，拷贝到 tomcat `webapps` 目录下命名为 `ROOT`，启动 tomcat，tomcat 即自动完成应用部署。

测试应用结果如下：

```
$ curl localhost:8080/hello
Hello Servlet null

$ curl localhost:8080/hello?name=java
Hello Servlet java
```

这是传统的部署 webapp 方式，需要先打包应用，但线上应用部署频率不高，长久以来都在采用这种方式部署。
开发测试环境需要频繁修改代码重新部署时，就显得极为不方便了。

## 嵌入式 tomcat

如何更方便的部署 webapp?
许多 IDE 插件尝试自动化重新打包部署, 然而都做的不好用。
tomcat 7.0 有一个 [virtual webapp](https://tomcat.apache.org/tomcat-7.0-doc/config/context.html#Virtual_webapp) 的功能 (tomcat 8.5 貌似没看到相关文档),
旨在不打包的情况下直接部署 webapp, 然而需要书写 context 配置文件, 特别是写 classpath, 难以直接使用。
相对好用的算是利用类似原理制作的 eclipse run-jetty-run 插件,
然而容器 jar 包不由 IDE 管理, 需要调试到容器内部代码时比较麻烦, 插件使用的容器跟线上不一样也有可能导致问题。

另一种思路是, 不再把容器当做一个外部平台, 而是当成一个 3 方库, 以写一个普通 java 应用的方式把 servlet 容器的能力引入进来。
tomcat 和 jetty 都支持这种方式, 叫做嵌入式运行。
这样就可以像普通应用一样运行、调试 web 应用, 方便不少。
线上也可以使用这种方式运行, 保证容器功能和版本一致。

以 tomcat 8.5.6 为例, 首先引入 maven 依赖如下:

```xml
		<dependency>
			<groupId>org.apache.tomcat.embed</groupId>
			<artifactId>tomcat-embed-core</artifactId>
		</dependency>
```

注意:
* `org.apache.tomcat.embed` 是对 tomcat 代码的重新组织打包, `tomcat-embed-core` 是其核心组件的杂合包, 包含了 servlet-api, catalina engine 等内容。
* `javax.servlet-api` 是标准 servlet-api 包, 由于 tomcat 自己重写了 servlet-api 而没有依赖该包, 这个依赖可以去掉以避免冲突。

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

这样只是启动空容器, 没有部署应用。要部署应用, `tomcat.start()` 前可加两行代码如下:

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
