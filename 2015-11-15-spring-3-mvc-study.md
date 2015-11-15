spring 3 mvc 学习与最佳实践
===

spring 是一个高度设计的框架,
它有很清晰的架构设计和职责划分,
但是当我们尝试用 spring 来做一件事,
比如搭一套 mvc 流程,
发现需要创建很多组件,
如 pathMatcher, handlerMapping(urlMapping), requestHandler, viewResolver 等,
它们之间有很多复杂的依赖协作关系.
要 "亲手" 创建每一个组件, 并恰当的组装好,
需要对整套体系和流程有很完善的理解和把握, 
这相当复杂和困难.

所幸 spring 为了简化入门者的使用, 提供了许多预定义好的框架。
如我们只需要新建一个类继承 `WebMvcConfigurerAdapter`, 加上 `@Configuration @EnableWebMvc` 注解,
它就自动搭好一套已经可以运行的 mvc 框架, 
自动注册了很多默认的 handlerMapping 和 viewResolver,
并预留了一些接口给我们添加自定义配置。
不幸的是, 它在哪些场景下会自动做哪些事? 怎么做的? 
哪些东西我们可以改, 哪些东西我们不能改, 如何改? 
有哪些默认约定?
需要我们对这些预定义的规则和框架比较了解才行。
