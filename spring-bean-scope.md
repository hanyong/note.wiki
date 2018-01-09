spring bean scope 用法分析
===

spring 容器帮我们创建和组装 bean，
并支持 `InitializingBean`, `AbstractBeanDefinition.setInitMethodName(String)`, `@PostConstruct` 等多种方法初始化和销毁 bean。
最常使用的是单例（singleton）bean，spring 自动帮我们管理其生命周期。
代码示例如下：

```java
class Rick {
	@PostConstruct
	void init() {
		System.out.println("rick init");
	}
	@PreDestroy
	void destroy() {
		System.out.println("rick destroy");
	}
}

@Configuration
class RickConfig {
	@Bean
	Rick rick() {
		return new Rick();
	}
}

@Configuration
@ComponentScan
public class App {
	public static void main(String[] args) {
		SpringApplication.run(App.class, args);
	}
}
```

运行结果如下：

```
rick init
rick destroy
```

有些场景不适合使用单例 bean，因此 spring 还支持原型（prototype）bean，每次请求 bean 都返回一个新的实例。
一段 **错误的** 代码示例如下，每个平行宇宙都有一个 rick：

```java
class Rick {
	static int NextId;
	int id = NextId++;
	@PostConstruct
	void init() {
		System.out.println("rick init " + id);
	}
	@PreDestroy
	void destroy() {
		System.out.println("rick destroy " + id);
	}
}

@Configuration
class RickConfig {
	@Bean
	@Scope(ConfigurableBeanFactory.SCOPE_PROTOTYPE)
	Rick rickPrototype() {
		return new Rick();
	}
	@Lookup
	Rick rick() {
		throw new IllegalStateException("this method would be override by spring.");
	}
}

@Component
class WorldC37 {
	@Autowired
	Rick rick;
}

@Component
class WorldZ {
	@Autowired
	Rick rick;
}

@Configuration
@ComponentScan
public class App implements ApplicationRunner {
	public static void main(String[] args) {
		SpringApplication.run(App.class, args);
	}
	@Autowired
	RickConfig rickConfig;
	@Override
	public void run(ApplicationArguments args) throws Exception {
		Rick rick = rickConfig.rick();
	}
}
```

运行结果如下：

```
rick init 0
rick init 1
rick init 2
```

问题：
1. 很显然，原型 bean 被实例化了多次，但没有被销毁。
原型 bean 很灵活，除了容器初始化时创建外，应用运行时还可以通过 `@Lookup` 方法任意创建。
因此 spring 采取了放养政策，初始化完就交给应用自己处理，不会自动管理原型 bean 的生命周期。

不足：
1. 每个平行宇宙的 rick 可能很不一样，应该支持个性化定制。
2. 每个宇宙只有一个 rick，动态创建时应该跟宇宙绑定，不能总是不停的创建。

我们先来解第一个问题，spring 让应用自己管理原型 bean，前面提到 bean 支持多种销毁动作，如果保证处理正确？
还是交回给 spring 销毁靠谱，`ConfigurableBeanFactory.destroyBean(String beanName, Object beanInstance)` 支持销毁 bean，应用主要负责适时回调此方法。
订正代码如下：

```java
abstract class AbstractWorld extends ApplicationObjectSupport {
	@Autowired
	Rick rick;
	@PreDestroy
	void destroy() {
		((ConfigurableApplicationContext) getApplicationContext()).getBeanFactory().destroyBean("rickPrototype", rick);
	}
}

@Component
class WorldC37 extends AbstractWorld {
}

@Component
class WorldZ extends AbstractWorld {
}

@Configuration
@ComponentScan
public class App extends ApplicationObjectSupport implements ApplicationRunner {
	public static void main(String[] args) {
		SpringApplication.run(App.class, args);
	}
	@Autowired
	RickConfig rickConfig;
	@Override
	public void run(ApplicationArguments args) throws Exception {
		Rick rick = rickConfig.rick();
		((ConfigurableApplicationContext) getApplicationContext()).getBeanFactory().destroyBean("rickPrototype", rick);
		rick = null;
	}
}
```

运行结果：

```
rick init 0
rick init 1
rick init 2
rick destroy 2
rick destroy 1
rick destroy 0
```

