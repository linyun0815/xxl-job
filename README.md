# xxl-job 3.5.0（JDK 25 定制版）

基于上游 xxl-job 3.5.0 的定制升级版：**JDK 25 + Spring Boot 4.1.2**，并针对小内存部署做了执行器/管理端优化。升级细节、兼容性改造与内存对比数据见 [doc/UPGRADE-JDK25-SB4-MEMORY.md](doc/UPGRADE-JDK25-SB4-MEMORY.md)。

## 模块

- `xxl-job-core`：执行器、Netty 内置服务、GLUE、OpenAPI DTO
- `xxl-job-admin`：调度中心（Spring Boot + MyBatis + FreeMarker）
- `xxl-job-executor-samples`：无框架、Spring Boot、Spring AI 三个执行器示例

## 环境要求

- JDK **25**（`maven.compiler.release=25`，enforcer 强制校验）
- Maven **3.9+**
- MySQL 8.0+（仅调度中心需要）

> 本机 `JAVA_HOME` 必须指向 JDK 25，否则 Maven 会以 JDK 8 运行并触发 enforcer 失败。

## 构建

```bash
export JAVA_HOME=/path/to/jdk-25
export PATH="$JAVA_HOME/bin:$PATH"

# 全量构建并安装到本地仓库（full-cloud 依赖此产物）
mvn clean install -Dmaven.test.skip=true

# 仅构建调度中心
mvn -pl xxl-job-admin -am -Dmaven.test.skip=true package
```

发布到 Maven Central 时显式启用发布插件：

```bash
mvn -Prelease clean deploy
```

`release` profile 默认不激活，因此本地构建不需要 GPG 密钥。

## 测试

根 POM 默认 `maven.test.skip=true`；需要运行时显式覆盖。标记为 `db` / `e2e` 的用例需要 MySQL 或外部服务，默认被 surefire 跳过。

```bash
# 执行器纯单测
mvn -pl xxl-job-core -Dmaven.test.skip=false \
  -Dtest=XxlJobFileAppenderTest,XxlJobFileAppenderReadLogTest,JobThreadQueueTest,XxlJobContextClearTest test

# 调度中心纯单测
mvn -pl xxl-job-admin -am -Dmaven.test.skip=false -Dsurefire.failIfNoSpecifiedTests=false \
  -Dtest=CronExpressionTest,ExecutorRouteConsistentHashTest,XxlJobAdminBootstrapConfigTest,JobRegistryHelperDiffTest test
```

需要 MySQL 的完整回归清单见升级文档第 8 节。

## 运行调度中心

1. 导入数据库：`mysql -uroot -p < doc/db/tables_xxl_job.sql`
2. 按需修改 `xxl-job-admin/src/main/resources/application.properties` 的数据源/邮箱配置
3. 启动：

```bash
java -jar xxl-job-admin/target/xxl-job-admin-3.5.0.jar
```

默认账号 `admin / 123456`（3.5.0 使用 SHA-256，登录后请立即修改）。默认 context-path 为 `/`。

## 运行示例执行器

```bash
java -jar xxl-job-executor-samples/xxl-job-executor-sample-springboot/target/xxl-job-executor-sample-springboot-3.5.0.jar
```

## Docker

三个模块各自带有 JDK 25 Dockerfile，内置小内存 JVM 参数（含 `-XX:+UseCompactObjectHeaders`）。本地编排：

```bash
cd docker
docker compose up -d
```

`docker/.env` 中的 `MYSQL_PATH` 为相对路径，可按需修改。

## 内存优化摘要

- 执行器：触发队列有界（默认 200）、超时看护虚拟线程、日志读取单次 1000 行/1MB、Netty 事件循环收紧
- 管理端：触发池下限 20/10、队列可配、Hikari 2/10、虚拟线程、注册表缓存不再周期序列化、i18n JSON 预计算
- 推荐 JVM 参数：`-Xms96m -Xmx192m -XX:MaxMetaspaceSize=128m -XX:MaxDirectMemorySize=32m -Xss512k -XX:ActiveProcessorCount=2 -XX:+UseSerialGC -XX:+UseCompactObjectHeaders -XX:+ExitOnOutOfMemoryError`

本地实测：admin 运行时依赖 91 -> 80、fat jar 47MB -> 33MB、空载 RSS 约 247MB -> 181MB；198MB 日志读取在 `-Xmx64m` 下由 OOM 变为正常返回 1000 行。
