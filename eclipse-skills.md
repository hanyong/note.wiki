eclipse 使用技巧
===

* 2017-12 远程调试时关联依赖项目的源码。

	eclipse 远程调试时默认不能自动关联依赖项目的源码。

	参考：
	* Eclipse Debug: Source Not Found while remote debugging 。https://stackoverflow.com/questions/7717096/eclipse-debug-source-not-found-while-remote-debugging
	* "Source not found." when debugging remote 。https://bugs.eclipse.org/bugs/show_bug.cgi?id=442330
	
	相关项目：
	* eclipse 插件：https://github.com/ifedorenko/com.ifedorenko.m2e.sourcelookup 。
可安装 m2e connector "Maven Development Tools"，其包含此插件。
未测试成功。
	
	解决办法：
	
	* 配置远程调试的 Source 配置，手动添加依赖项目。

* 2017-12 m2e 依赖 war 项目的 classes。m2e 环境下不要设置 classifier。

	* 参考：https://wiki.eclipse.org/M2E-WTP_FAQ#How_do_I_add_my_web_project_classes_to_another_project.27s_classpath.3F
	
	```xml
<dependencies>
 ...
 <dependency>
   <groupId>com.company</groupId>
   <artifactId>mywebapp</artifactId>
   <version>1.0.0-SNAPSHOT</version>
   <classifier>${webClassifier}</classifier>
 </dependency>
 ...
</dependencies>
...
<properties>
 ...
 <webClassifier>classes</webClassifier>
</properties>
...
<profiles>
 <profile>
   <id>m2e</id>
   <activation>
     <property>
       <name>m2e.version</name>
     </property>
   </activation>
   <properties>
     <webClassifier></webClassifier>
   </properties>
 </profile>
</profiles>
	```

