# xxl-job 3.5.0：JDK 25 / Spring Boot 4 升级与内存优化说明

> 适用代码：`D:\work\personal\xxl-job`（xxl-job 3.5.0 定制版）与 `D:\work\personal\full-cloud`（xxl-job-core 2.4.0 -> 3.5.0）
> 升级日期：2026-12-02

## 1. 升级范围与结论

| 项目 | 升级前 | 升级后 |
| --- | --- | --- |
| xxl-job 源码 | 3.5.0，编译目标 Java 17，镜像 Java 17 | 3.5.0，`--release 25`，镜像 JDK 25 |
| Spring Boot BOM | 4.1.1（Spring 7.0.9） | 4.1.2（Spring 7.0.10） |
| 运行环境 | JDK 17+ | JDK 25（强制，enforcer 校验） |
| full-cloud xxl-job-core | 2.4.0 | 3.5.0 |

结论：

- xxl-job 3.5.0 上游**已经基于 Spring Boot 4 / Jakarta**，全仓不存在 `javax.servlet`、`spring.factories`、Spring Security 等 Boot 3 -> 4 迁移问题。本次不是“Boot 3 迁 Boot 4”，而是 **JDK 17 -> 25、Boot 4.1.1 -> 4.1.2、废弃 API 清理、内存优化，以及 full-cloud 的 2.4.0 -> 3.5.0 集成升级**。
- 已完成：全量编译、12 个纯单测、无数据库启动冒烟、真实执行器冒烟（beat / trigger / 日志 / 超时 / GLUE / 有界队列）。
- **未完成**：需要 MySQL 的调度中心全流程回归（任务 CRUD、调度、告警、回调入库）。本机无 MySQL/Docker，该部分以第 8 节手工清单交付，未实际执行。

## 2. 依赖版本调整清单

| 组件 | 升级前 | 升级后 | 说明 |
| --- | --- | --- | --- |
| Java | 17 | **25** | `maven.compiler.release=25`，enforcer 强制 `[25,26)` |
| Spring Boot BOM | 4.1.1 | **4.1.2** | 与 full-cloud 对齐 |
| Spring Framework | 7.0.9（显式管理） | 7.0.10（由 Boot BOM 管理） | 删除显式 `spring-context` 版本，避免混合版本 |
| JUnit | engine 6.1.3 + API 6.0.3（错位） | **6.0.3（Boot BOM 统一）** | 删除显式 engine 版本，消除平台/引擎错位 |
| Maven 插件 | compiler 只在 release profile | compiler 3.16.0 + surefire 3.5.6 + enforcer 3.6.2 上移到根 | release profile 改为 `-Prelease` 显式启用 |
| Docker 基础镜像 | eclipse-temurin:17-jre | **eclipse-temurin:25-jre** | admin + 两个 sample |
| Lombok | dify-java-client 编译期传递 | 排除 | 运行期不需要 |
| protobuf-java / oci-java-sdk-common | MySQL 驱动传递 | 排除 | 仅 X DevAPI / OCI IAM 使用，经典 JDBC 不需要 |
| Groovy | 6.0.0（admin 也携带） | admin 排除，执行器保留 | admin 不执行 GLUE；执行器 `GlueFactory` 启动时即初始化 `GroovyClassLoader`，不能排除 |
| Netty | 4.2.19（admin 也携带） | admin 排除，执行器保留 | admin 不运行 EmbedServer |
| Netty API | `NioEventLoopGroup`（4.2 已废弃） | `MultiThreadIoEventLoopGroup` + `NioIoHandler` | 消除废弃告警 |
| gson / netty / groovy（full-cloud） | Boot BOM 会压到 2.13.2 / 4.2.19 / 5.0.8 | **2.14.0 / 4.2.19 / 6.0.0** | full-dependencies 显式管理，与 xxl-job 3.5.0 对齐 |

## 3. 兼容性改造点

### 3.1 JDK 25 废弃 API

- `GlueFactory#loadNewInstance`：`Class.newInstance()` -> `getDeclaredConstructor().newInstance()`。
- Netty 事件循环：`NioEventLoopGroup` -> `MultiThreadIoEventLoopGroup(threads, NioIoHandler.newFactory())`。
- `XxlJobHelper.log`：`new Throwable().getStackTrace()[1]` -> `StackWalker`（保留类/方法/行号，降低每次日志分配）。
- 删除两个**全注释、无字节码、无引用**的历史包：`admin/framework/util/old/*`、`core/util/deprecated/*`。

### 3.2 配置项清理

- JDBC URL 去掉 `autoReconnect=true`（现代 Connector/J 已不推荐）。
- 删除 `spring.datasource.hikari.connection-test-query=SELECT 1`（HikariCP 7 使用 JDBC4 `isValid`）。
- logback：`scan="true" scanPeriod="1 seconds"` -> `scan="false"`，去掉常驻扫描线程。
- `spring.mail.from` 是项目自定义属性（由 `XxlJobAdminBootstrap` 的 `@Value` 读取），保留。

### 3.3 已确认无需修改的 Boot 4 项

`WebErrorPageRegistrar` / `WebMvcConfigurer` / `HandlerExceptionResolver` / FreeMarker、Actuator、Hikari 配置键 / `MockMvcBuilders.webAppContextSetup` 在 Boot 4.1.2 + Spring 7.0.10 下均可用；启动冒烟已验证登录页（FreeMarker + i18n + 静态资源）正常渲染。

### 3.4 明确不启用全局懒加载

`spring.main.lazy-initialization=true` 会让：
- `XxlJobAdminBootstrap` 的调度器延迟启动；
- 执行器 `XxlJobSpringExecutor` 跳过 lazy bean，导致 `@XxlJob` 处理器静默消失。

因此“不必要组件懒加载”只采用已有的 `spring.mvc.servlet.load-on-startup=0`、Actuator 按需加载，不开启全局 lazy-init。

## 4. 内存优化明细

### 4.1 配置层（admin）

| 配置 | 升级前 | 升级后 |
| --- | --- | --- |
| Hikari `minimum-idle` / `maximum-pool-size` | 10 / 30 | **2 / 10** |
| Hikari `idle-timeout` | 30s | **300s** |
| Tomcat `threads.max` / `min-spare` | 200 / 10 | **50 / 5** |
| Tomcat `max-connections` / `accept-count` | 8192 / 100 | **1024 / 100** |
| 请求线程 | 平台线程 | **`spring.threads.virtual.enabled=true`（虚拟线程）** |
| 触发池 fast / slow | 300 / 200，下限 200 / 100 | **100 / 50，下限 20 / 10** |
| 触发池队列 fast / slow | 2000 / 5000 | **1000 / 2000（可配置）** |
| 调度预读条数 | `(fast+slow)*10`，最高 5000 | 统一计算并封顶 5000；默认 1500 |
| logback 扫描 | 每秒 | **关闭** |

> 注意：上游 3.5.0 会把小于 200/100 的触发池值静默抬高。full-cloud compose 之前传的 50/30 实际被抬到 200/100；本次把下限降到 20/10 后才真正生效。

### 4.2 代码层（core / admin）

| 位置 | 优化 | 行为影响 |
| --- | --- | --- |
| `JobThread` | 触发队列由无界改为有界，默认 200，可通过 `XxlJobExecutor#setTriggerQueueCapacity` 配置；满时返回失败并清理去重 logId | 过载时快速失败，不再无限堆积 |
| `JobThread` | 超时看护线程改为虚拟线程 | 每次超时执行少一个平台线程栈 |
| `XxlJobContext` | 新增 `clear()`；JobThread 执行结束、回调日志线程写完后清理 ThreadLocal | 释放最多 50KB 的 handleMsg 引用 |
| `XxlJobFileAppender#readLog` | 单次最多 1000 行 / 1MB，BufferedReader 提前 break | 恢复上游注释掉的分页意图，O(file) -> O(1000 行) |
| `XxlJobHelper` | StackWalker 替代 Throwable 栈 | 日志调用分配更低 |
| `TriggerCallbackThreadHelper` | 回调日志写入后清理上下文；修复 `stop()` 空指针判断 | 回调线程不再滞留上下文 |
| `EmbedServer` | boss=1，worker=min(4,max(2,CPU))；业务池默认 100 / 队列 1000，可系统属性覆盖；业务线程使用虚拟线程工厂 | 线程数显著下降 |
| `XxlJobSpringExecutor` | `glueEnabled=false` 时跳过 `GlueFactory.refreshInstance` | 为裁剪 Groovy 留出可能 |
| `XxlJobAdminBootstrap` | 触发池下限 20/10；新增队列配置；统一 `getPreReadCount()` | 小内存配置真正生效 |
| `JobTriggerPoolHelper` | corePool = min(10, max)，队列可配置 | 避免 core > max 异常 |
| `JobScheduleHelper` | 使用 `getPreReadCount()` | 预读量随配置下降 |
| `JobRegistryHelper` | 每 30s 不再 Gson 序列化整表；地址未变化不更新数据库；缓存按字段比较 | 去掉周期性 JSON 分配和无效 UPDATE |
| `I18nUtil` | 整份 i18n JSON 在启动时预计算缓存 | 每个页面少 2 次 map 构建 + Gson 序列化 |

### 4.3 JVM / 容器

三个 Dockerfile 改为 `eclipse-temurin:25-jre`，修正 ENTRYPOINT（`$JAVA_OPTS` 在 `-jar` 之前，`exec` 接管信号），并内置小内存默认参数；`docker/.env` 的 `MYSQL_PATH` 改为相对路径。

推荐参数（小内存档，admin）：

```text
-Xms96m -Xmx192m
-XX:MetaspaceSize=64m -XX:MaxMetaspaceSize=128m
-XX:ReservedCodeCacheSize=32m -XX:MaxDirectMemorySize=32m
-Xss512k -XX:ActiveProcessorCount=2 -XX:+UseSerialGC
-XX:+UseCompactObjectHeaders -XX:+ExitOnOutOfMemoryError
-Duser.timezone=Asia/Shanghai
```

执行器档（小内存）：

```text
-Xms64m -Xmx128m -XX:MetaspaceSize=48m -XX:MaxMetaspaceSize=96m
-XX:ReservedCodeCacheSize=32m -XX:MaxDirectMemorySize=32m
-Xss512k -XX:ActiveProcessorCount=2 -XX:+UseSerialGC
-XX:+UseCompactObjectHeaders -Dio.netty.eventLoopThreads=2
-XX:+ExitOnOutOfMemoryError -Duser.timezone=Asia/Shanghai
```

中等内存档（1GB 级容器）：`-Xms256m -Xmx512m -XX:MaxMetaspaceSize=192m -XX:ReservedCodeCacheSize=64m -XX:MaxDirectMemorySize=64m -XX:+UseG1GC -XX:+UseCompactObjectHeaders`。

注意事项：
- `-XX:+UseCompactObjectHeaders` 是 JDK 25 产品参数，**不能**用于 Java 17 及以下镜像，否则 JVM 直接启动失败。
- 小堆（< 256m）优先 `SerialGC`，线程和 native 内存占用低于 G1。
- 启用虚拟线程后 `server.tomcat.threads.max` 不再限制请求并发，真正的闸门是 `max-connections` / `accept-count`。

## 5. 内存优化效果对比数据

测试环境：Windows 11，JDK 25.0.4.1，同一台机器；admin 在数据库不可达的情况下启动（调度线程会持续报连接失败，读数取启动后 10~15 秒的瞬时值，属于同条件对比，存在约 ±5% 噪声）。

### 5.1 启动占用（无数据库、空载）

| 版本 | JVM 参数 | 堆 used | Metaspace used | RSS |
| --- | --- | --- | --- | --- |
| 基线 3.5.0 | 默认（G1） | ~62.3 MB | ~52.6 MB | ~246.6 MB |
| 基线 3.5.0 | 调优档 | ~29.1 MB | ~49.2 MB | ~183.0 MB |
| 升级后 | 默认（G1） | ~55.4 MB | ~47.4 MB | ~232.6 MB |
| **升级后** | **调优档** | **~29.3 MB** | **~50.6 MB** | **~180.8 MB** |

结论：主要收益来自 JVM/容器参数（RSS 约 -26%），代码与依赖优化再带来数 MB 级下降；空载 metaspace 差异在噪声范围内，不宜单独引用。

### 5.2 依赖与镜像体积（admin）

| 指标 | 升级前 | 升级后 | 变化 |
| --- | --- | --- | --- |
| 运行时依赖数 | 91 | **80** | -11 |
| admin fat jar | 47 MB | **33 MB** | **-14 MB（约 -30%）** |

### 5.3 readLog 内存实测

- 输入：约 198MB 的合成日志文件（2,000,000 行 × 98 字符）
- 条件：`-Xmx64m`，调用 `XxlJobFileAppender.readLog(file, 1)`

| 版本 | 结果 |
| --- | --- |
| 基线 3.5.0 | `java.lang.OutOfMemoryError: Java heap space` |
| 升级后 | 正常返回 `toLineNum=1000`、100,000 字符 |

### 5.4 执行器真实冒烟（无调度中心）

本机启动 `xxl-job-executor-sample-springboot`（admin 地址故意不可达），通过 EmbedServer HTTP 接口验证：

| 用例 | 结果 |
| --- | --- |
| `/beat` | `{"code":200,"msg":"Success"}` |
| `/trigger` demoJobHandler | 成功；日志包含开始/5 次 beat/结束，handleCode=200 |
| `/log` | 分页返回，StackWalker 输出的类/方法/行号正确 |
| `executorTimeout=2` | 触发超时处理，日志出现 `job execute timeout` |
| GLUE_GROOVY（Groovy 6 / JDK 25） | 执行成功，日志出现 `glue hello on jdk25` |
| 有界队列（容量 200） | 250 次并发触发：201 接受、49 拒绝（`trigger queue is full`），进程稳定 |

回调因调度中心不可达而失败并落盘 callback 文件，属于预期行为。

## 6. 构建与测试命令

环境要求：JDK 25（`D:\IDE\JDK25`），Maven 3.9+（`D:\IDE\apache-maven-3.9.16`）。本机 `JAVA_HOME` 默认指向 JDK 8，必须显式设置；enforcer 会在 JDK 不符时直接失败。

```bash
export JAVA_HOME=/d/IDE/JDK25
export PATH="/d/IDE/apache-maven-3.9.16/bin:$JAVA_HOME/bin:$PATH"
cd /d/work/personal/xxl-job

# 全量构建（已安装到本地仓库供 full-cloud 使用）
mvn -Dmaven.test.skip=true clean install

# 纯单测（默认跳过 @Tag("db")/@Tag("e2e")）
mvn -pl xxl-job-core -Dmaven.test.skip=false \
  -Dtest=XxlJobFileAppenderTest,XxlJobFileAppenderReadLogTest,JobThreadQueueTest,XxlJobContextClearTest test
mvn -pl xxl-job-admin -am -Dmaven.test.skip=false -Dsurefire.failIfNoSpecifiedTests=false \
  -Dtest=CronExpressionTest,ExecutorRouteConsistentHashTest,XxlJobAdminBootstrapConfigTest,JobRegistryHelperDiffTest test
```

发布到 Maven Central 时显式加 `-Prelease`（默认不再激活 GPG/发布插件）。

## 7. 回归验证记录

已执行并通过：

1. `mvn -Dmaven.test.skip=true clean install`：7 个模块全部 SUCCESS。
2. core 5 个单测、admin 7 个纯单测全部通过。
3. admin 无数据库启动：1.9 秒启动，`/auth/login` 返回 200，FreeMarker/i18n/静态资源正常。
4. 执行器冒烟：见 5.4。
5. full-cloud 受影响模块编译：`full-spring-boot-starter-job`、`full-spring-boot-starter-biz-tenant`、`full-module-system-server`（含依赖模块）全部 SUCCESS。
6. 依赖解析：full-cloud 中 `xxl-job-core:3.5.0`、`gson:2.14.0`、`groovy:6.0.0`、`netty-codec-http:4.2.19.Final`。

未执行（本机无 MySQL/Docker）：

- 调度中心登录后的任务 CRUD、自动调度、失败重试、分片广播。
- 告警邮件、回调入库、注册表清理、丢失任务补偿。
- 数据库迁移脚本的实际执行与大表 DDL 耗时。
- 容器镜像构建与 `docker compose` 运行。

## 8. 手工 E2E 回归清单

> 在有 MySQL 8.x 的环境执行；标记 `[ ]` 为待验证。

### 8.1 准备

- [ ] 备份旧库：`mysqldump --single-transaction xxl_job > xxl_job_backup.sql`
- [ ] 新库导入 `sql/mysql/xxl-job/tables_xxl_job.sql`；旧库执行 `upgrade_2.4.0_to_3.5.0.sql`
- [ ] 准备 SMTP sink（如 `python -m aiosmtpd -n -l 127.0.0.1:1025`），admin 配置对应 `spring.mail.*`
- [ ] 启动 admin：`java -jar xxl-job-admin-3.5.0.jar`，访问 `/xxl-job-admin/auth/login`
- [ ] `admin / 123456` 登录成功，立即修改密码

### 8.2 调度中心

- [ ] 执行器管理：`system-server`、`infra-server` 30 秒内自动注册，地址正确
- [ ] 新增/编辑/删除 BEAN 任务；执行器组切换、路由策略、阻塞策略保存正常
- [ ] 手动「执行一次」：调度结果 200、执行结果 200
- [ ] 启动任务，等待 Cron 自动触发
- [ ] 调度日志列表、详情、执行日志（>1000 行时分页加载）
- [ ] 停止任务、停止运行中的任务（kill）
- [ ] 超时任务（`executorTimeout`）标记超时并告警
- [ ] 失败重试（`executorFailRetryCount`）产生多次调度记录
- [ ] 分片广播（`broadcastIndex/broadcastTotal`）各分片参数正确
- [ ] GLUE(Java/Groovy) 新建、编辑、执行；GLUE 版本回滚
- [ ] 子任务（`childJobId`）级联触发
- [ ] 告警邮件发送成功，`alarm_status` 从 0 变为 2；错误 SMTP 时变为 3
- [ ] 执行器离线时任务标记失败；恢复后重新注册
- [ ] 回调：kill 执行器进程后重启，回调文件重试成功，日志完整
- [ ] 权限：普通用户仅能看到授权执行器；错误 token 被拒绝

### 8.3 full-cloud 执行器

- [ ] `system-server` 的 `demoJob`、`tokenCleanJob` 正常执行
- [ ] `infra-server` 的 `accessLogCleanJob`、`errorLogCleanJob` 正常执行
- [ ] `TenantJobAspect` 多租户任务按租户并行执行，结果汇总正确
- [ ] 执行器日志落盘路径与保留天数正确

## 9. 运维注意事项

1. **协议不兼容**：2.4.0 与 3.5.0 调度中心/执行器不能混用；full-cloud 已整体升级到 3.5.0。
2. **context-path**：3.5.0 admin 默认 `/`；full-cloud compose 显式设置 `/xxl-job-admin`，保持执行器地址不变。
3. **access token**：3.5.0 按执行器组校验 `xxl_job_group.access_token`，必须与执行器 `XXL_JOB_ACCESS_TOKEN` 一致；3.5.0 admin 不再读取全局 `xxl.job.accessToken`。
4. **密码算法**：MD5 -> SHA-256；旧库迁移后必须重置密码（脚本会把 admin 重置为 123456）。
5. **数据库迁移是单向的**：回滚 2.4.0 必须恢复迁移前备份。
6. **本地仓库覆盖**：`mvn install` 会把定制版 `com.xuxueli:xxl-job-core:3.5.0` 写入本地仓库，后续 full-cloud 构建会使用它；如要恢复官方包，删除本地仓库对应目录后重新下载。CI/服务器构建若没有先安装定制版，会从 Maven Central 解析官方 3.5.0：功能兼容，但不包含本次 core 层内存优化（有界触发队列、日志分页、Netty 池收紧等）；需要一致行为时，请把定制版发布到私有仓库或在构建机先执行 `mvn install`。
7. **镜像**：调度中心统一使用本仓库源码构建的 `full-xxl-job-admin:3.5.0`，**不使用**官方 `xuxueli/xxl-job-admin` 镜像；full-cloud 的 `XXL_JOB_ADMIN_IMAGE` 默认值已改为该镜像。
8. **触发池下限**：只有本定制版把下限降到 20/10；官方 3.5.0 仍会把小于 200/100 的配置抬高。

## 10. 回滚

- xxl-job 源码：`git log --oneline`，基线为 `a29de7b chore: baseline upstream xxl-job 3.5.0`（tag `baseline-3.5.0`），逐提交 revert 即可。
- full-cloud 代码：改动集中在 `full-dependencies/pom.xml`、`TenantJobAspect.java`、compose/docs/sql，可 `git diff` 回滚。
- 数据库：恢复 `xxl_job_2.4.0_backup.sql`；同时把 `xxl-job-core` 退回 2.4.0。
