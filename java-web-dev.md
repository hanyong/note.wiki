spring boot: java web 开发进化史
===

web 开发哪家强, 牧童遥指 java servlet。
java servlet 容器包装了 http 连接, 请求解析, 响应构造等内容,
开发者只需要实现一个 servlet 方法, 可能只有几行代码, 即可提供一个 http 服务。

大概从 2007 年开始接触 java 和 spring, 算起来已有 10 年之久。
那时候 spring 还是 `2.0`, `2.5` 版本, maven 也还没有出现。
那时候学习的技术栈, 却一直用了很多年。
最近重温了一下 spring, 才发现这几年来 spring 也有许多突飞猛进的变化。
本文尝试从传统 java servlet 开发讲起, 梳理这些年 java web 开发技术的演变和进步。

本文示例代码 [java-web-dev](https://github.com/hanyong/java-web-dev)。
为了跟随潮流, 示例代码使用了较新版本的软件包及 maven 编译, 但所展现的技术实现是不变的。

## java servlet 快速开发

java servlet 是 JavaEE 的一部分, 是要拿来卖钱的商业产品。
好在开源社区也有成熟流行的 servlet 容器实现, 如 tomcat 和 jetty。

前面我们说提供一个 http 服务只需要写一个 servlet 方法, 示例如下。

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

servlet 也采用了面向接口编程的设计, `servlet-api` 提供了面向用户的接口和基础类, 
如 `HttpServlet`, `HttpServletRequest`, `HttpServletResponse` 等。
开发者只需要依赖 `servlet-api` 即可开始开发, 不需要依赖具体容器实现。
`HttpServlet` 包含多个方法, 对应不同的 http 方法, 如 GET, POST 等, 默认实现为返回错误。
如果希望 GET, POST 返回相同的结果, 提供一个公共方法让两者直接调用即可, JSP 即是这样做的。

servlet 如何与 servlet 容器对应起来呢?
每个 webapp 有一个配置文件 `web.xml`, 示例配置如下。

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

如上配置表示创建一个名为 `hello` 的 servlet, 访问 URL `/hello` 的请求映射到此 servlet 。

>`url-pattern` 只支持 4 种匹配模式:
>
>0. 前缀匹配, 如 `/api/*`.
>0. 扩展名匹配, 如 `*.do`.
>0. 默认匹配 `/`, 即其他映射都不匹配时匹配此映射.
>0. 否则为精确匹配。注意精确匹配必需包含前缀 `/`。
>
>由此可知, 无法实现精确匹配根路径 `/`, 会被识别为默认匹配。

至此第一个 java web 应用开发完毕, 完整代码见示例代码 tag `v1-servlet`。

如何部署呢?
一个 webapp 可打包为一个应用目录, 或一个 war 包, 内部结构完全相同。
应用目录下的文件通常被作为静态资源访问, 但 `WEB-INF` 是个特殊的目录, 这个目录禁止被作为静态资源访问。
`web.xml` 配置文件即位于 `WEB-INF` 下, servlet class 等文件位于 `WEB-INF/classes` 目录下, 依赖库位于 `WEB-INF/lib` 目录下。
为了灵活性和共享节约资源, servlet 容器被设计为可部署多个 webapp。
一个应用对应一个 ServletContext, 通过不同的 URL 前缀访问, 叫做 `context path`。
以 tomcat 为例, `webapps` 目录下一个子目录或 war 包即为一个应用, 
目录或 war 包名即为 `context path`。
如果希望直接以根路径访问, 则使用特殊名字 `ROOT` 命名。
上文提到的 servlet 映射路径, 如 `/hello`, 实际上是 `context path` 下的路径, 而不是 URL 根目录下的路径。
将 tomcat `webapps` 目录清空, 将应用打包文件夹拷贝到 `webapps` 目录下命名为 `ROOT`, 启动 tomcat 即完成应用部署。
传统部署需要先打包应用, 但线上应用部署频率不高, 长久以来都在采用这种方式部署。
开发测试环境需要频繁修改代码重新部署时, 就显得极为不方便。

## 嵌入式部署 java webapp

如何更方便的部署 webapp?
许多 IDE 插件尝试自动化重新打包部署, 然而都做的不好用。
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

