# XXL-Job 调度中心 Docker Compose 部署（3.5.0 / JDK 25）

本目录只负责部署 **1 个** `xxl-job-admin` 调度中心容器：

- 镜像由本仓库 `xxl-job-admin` 源码构建（`full-xxl-job-admin:3.5.0`，JDK 25），不使用官方 `xuxueli/xxl-job-admin` 镜像；
- MySQL、Nginx 复用服务器上已有服务，本编排不启动内置中间件；
- 业务执行器内嵌在业务服务中（如 full-cloud 的 `system-server`、`infra-server`），不需要再部署独立执行器容器；
- 本编排只加入已有的外部网络（默认 `baota_net`），与 MySQL 及业务执行器保持网络互通。

目录结构：

```text
docker/
├── Dockerfile            <-- eclipse-temurin:25-jre，ENTRYPOINT 用 exec 接管信号
├── docker-compose.yml    <-- 调度中心编排，相对路径均相对于本目录
├── .env                  <-- 环境变量（含数据库账号等敏感信息，部署前按实际环境修改）
└── xxl-job-admin-3.5.0.jar  <-- 打包后复制到本目录，文件名由 XXL_JOB_JAR_FILE 指定
```

## 1. 部署前准备

### 1.1 构建 jar

在 xxl-job 源码根目录执行（需要 JDK 25 + Maven 3.9+）：

```shell
mvn -pl xxl-job-admin -am -Dmaven.test.skip=true package
cp xxl-job-admin/target/xxl-job-admin-3.5.0.jar docker/
```

`.env` 中 `XXL_JOB_JAR_FILE` 默认是 `xxl-job-admin-3.5.0.jar`；如果实际文件名不同，请同步修改。也可以直接从构建机把 jar 上传到服务器的 `docker/` 目录。

### 1.2 宿主机网络与 MySQL

- Docker Engine + Docker Compose V2（`docker compose version` 可查看）。
- 宿主机已存在外部网络 `baota_net`；本地首次运行可先执行：

```shell
docker network create baota_net
```

- MySQL 容器已在 `baota_net` 中（网络别名默认 `mysql`）；MySQL、Nginx 不在本编排内启动。
- 如果 MySQL 直接安装在宿主机而不是容器中，把 `.env` 的 `MYSQL_HOST` 改为容器可访问的宿主机内网 IP。
- 宿主机已开启 swap（建议不小于 2G）：

```shell
free -h
swapon --show
```

本编排默认把容器物理内存限制在 `192m`，超出部分换出到 swap；如果宿主机没有 swap，容器内存不足时会直接 OOM，请先开启 swap 或按需调大 `XXL_JOB_MEM_LIMIT`。

### 1.3 初始化数据库（3.5.0 结构）

在 MySQL 中创建 `xxl-job` 库并导入 3.5.0 全量脚本：

```shell
docker exec -i mysql-mysql-1 sh -c 'exec mysql -uroot -p"$MYSQL_ROOT_PASSWORD"' < doc/db/tables_xxl_job.sql
```

脚本会创建 `xxl-job` 库、8 张表及默认账号 `admin / 123456`。**登录后必须立即修改密码**。

建议为调度中心创建专用数据库账号，并同步修改 `.env` 的 `XXL_JOB_DB_USER` / `XXL_JOB_DB_PASSWORD`：

```shell
docker exec -i mysql-mysql-1 sh -c 'exec mysql -uroot -p"$MYSQL_ROOT_PASSWORD"' <<'SQL'
CREATE USER IF NOT EXISTS 'xxl_job'@'%' IDENTIFIED BY '替换为强密码';
GRANT ALL PRIVILEGES ON `xxl-job`.* TO 'xxl_job'@'%';
FLUSH PRIVILEGES;
SQL
```

> 3.5.0 与 2.4.0 表结构不兼容：`title/job_desc` 改名为 `name`，新增 `access_token`、`token` 列和多个索引。旧库需先备份，再删库重建并导入 3.5.0 脚本，旧任务/日志/用户不会保留。

### 1.4 预登记执行器组（3.5.0 按组校验 token）

3.5.0 不再有全局 `xxl.job.accessToken`，改为按执行器组校验 `xxl_job_group.access_token`，且调度中心只会更新已登记组的地址列表。使用 full-cloud 内嵌执行器时，先登记执行器组（`access_token` 需与执行器的 `xxl.job.accessToken` 一致，默认 `default_token`）：

```shell
docker exec -i mysql-mysql-1 sh -c 'exec mysql -uroot -p"$MYSQL_ROOT_PASSWORD" xxl-job' <<'SQL'
INSERT INTO `xxl_job_group`(`app_name`, `name`, `address_type`, `address_list`, `access_token`, `update_time`)
VALUES ('system-server', 'system-server', 0, NULL, 'default_token', NOW()),
       ('infra-server', 'infra-server', 0, NULL, 'default_token', NOW());
SQL
```

线上建议把 `xxl_job_group.access_token` 改成随机值（如 `openssl rand -hex 24`），并同步修改执行器在 Nacos/应用配置中的 `xxl.job.accessToken`，两边改完重启。

## 2. `.env` 配置说明

关键变量：

| 变量 | 默认值 | 说明 |
| --- | --- | --- |
| `SHARED_NETWORK` | `baota_net` | 调度中心加入的外部网络 |
| `XXL_JOB_ADMIN_IMAGE` | `full-xxl-job-admin:3.5.0` | 调度中心镜像 tag |
| `XXL_JOB_JAR_FILE` | `xxl-job-admin-3.5.0.jar` | 与 docker-compose.yml 同目录的 jar 文件名 |
| `XXL_JOB_PORT` | `9090` | 宿主机 Nginx 反向代理端口，只绑定 `127.0.0.1` |
| `XXL_JOB_ADMIN_CONTEXT_PATH` | `/` | 调度中心上下文路径；当前为根路径，执行器地址需对应配置（见第 5 节） |
| `MYSQL_HOST` / `MYSQL_PORT` | `mysql` / `3306` | 容器网络内 MySQL 地址 |
| `MYSQL_DATABASE` | `xxl-job` | 调度中心数据库名（需为 3.5.0 结构） |
| `XXL_JOB_DB_USER` / `XXL_JOB_DB_PASSWORD` | `xxl_job` / 必填 | 调度中心数据库账号与密码 |
| `XXL_JOB_LOG_RETENTION_DAYS` | `7` | 调度日志保留天数（当前 7 天；xxl-job 允许最小值 3 天） |
| `XXL_JOB_JAVA_OPTS` | 见 `.env` | JVM 参数 |
| `XXL_JOB_MEM_LIMIT` | `192m` | 容器物理内存硬上限 |
| `XXL_JOB_MEM_RESERVATION` | `128m` | 容器内存软预留（必须小于 `mem_limit`） |
| `XXL_JOB_MEMSWAP_LIMIT` | `1g` | 内存 + swap 总上限（即物理内存 192m + 最多约 832m swap） |
| `XXL_JOB_MEM_SWAPPINESS` | `100` | 尽量把不活跃内存页换出到 swap |

## 3. 内存与启动参数调优

### 3.1 内存预算

| 项目 | 值 |
| --- | --- |
| 堆内存 | `-Xms64m -Xmx192m` |
| 元空间 | 初始 64m，上限 128m |
| 代码缓存 | 上限 32m |
| 直接内存 | 上限 32m |
| 线程栈 | 512k |
| 容器物理内存上限 | 192m |
| 容器内存软预留 | 128m |
| 内存 + swap 总上限 | 1g（最多约 832m 可换出） |
| swap 倾向 | `mem_swappiness=100`（尽量使用 swap） |
| Docker 日志上限 | `local` 驱动 5m × 2（默认压缩，约 10MB） |
| 应用文件日志 | `./applogs`，logback 保留 7 天 / 总量 100MB |
| 数据库调度日志 | 保留 7 天（`--xxl.job.logretentiondays=7`） |

说明：

- `-Xms64m` 降低启动时提交的堆内存，`-Xmx192m` 保留必要的调度峰值空间；
- `-XX:ActiveProcessorCount=1` 减少 GC、编译器和线程池按宿主机核数创建线程；
- `-XX:+UseSerialGC`、`-XX:+UseCompactObjectHeaders` 降低小堆下的 native 内存与对象头开销；
- `-XX:+ExitOnOutOfMemoryError` 让进程在堆溢出时快速退出并由 `restart` 策略重启；
- 应用参数同步收紧：Hikari 连接池 `1~5`、触发线程池 `20/10`（队列各 500）、Tomcat 线程 `10/1`（最大连接 100）；
- `memswap_limit` 是“物理内存 + swap”的总上限，不是单独的 swap 上限。192m 之外的匿名内存页会按 `mem_swappiness=100` 尽量换出到宿主机 swap，从而把常驻物理内存压到 192m 以内。

> 注意：swap 用得多会带来磁盘 I/O 和响应延迟，调度中心管理操作可能变慢；这是用小内存换物理内存占用的权衡。若宿主机 swap 未开启、或 `XXL_JOB_MEMSWAP_LIMIT` 设置得不够，容器在 192m 内仍可能因内存不足被 OOM Kill。可在宿主机执行 `free -m` 确认 swap 总量不少于 2G。

## 4. 启动与验证

在 `docker/` 目录执行：

```shell
docker compose config
docker compose up -d --build
docker compose ps
docker compose logs -f --tail=100 xxl-job-admin
```

日志出现 `Started XxlJobAdminApplication` 和 `Tomcat started on port(s): 8080` 表示启动成功。首次启动会建立连接池、加载 FreeMarker 模板，通常需要 30~60 秒。

检查内存与 swap 使用情况：

```shell
docker stats --no-stream --format "table {{.Name}}\t{{.MemUsage}}\t{{.MemPerc}}"
free -m
docker inspect -f '{{.Name}} OOMKilled={{.State.OOMKilled}} Status={{.State.Status}}' xxl-job-admin
```

- `docker stats` 的 `MEM USAGE` 应不超过 `192MiB` 太多（接近上限时超出部分会被换出到 swap）；
- cgroup v2 下可查看 swap 实际用量：

```shell
cat /sys/fs/cgroup/system.slice/docker-$(docker inspect -f '{{.Id}}' xxl-job-admin).scope/memory.swap.current
```

### 访问调度中心

admin 只绑定宿主机 `127.0.0.1:9090`，推荐二选一：

- **SSH 隧道（临时验证）**：本地执行 `ssh -L 9090:127.0.0.1:9090 root@服务器IP`，然后访问 `http://127.0.0.1:9090/`（若修改过上下文路径，则为 `http://127.0.0.1:9090/xxl-job-admin/`）。
- **Nginx 反向代理（长期方案）**：使用第 6 节的配置。

默认账号 `admin / 123456`，登录后第一件事是修改密码。

## 5. 业务执行器对接

full-cloud 的 `system-server`、`infra-server` 等业务服务内嵌 XXL-Job 执行器，**不在本编排中**；full-cloud 编排也不再配置任何 `XXL_JOB_*` 环境变量。执行器参数统一在 Nacos 配置或业务服务的 `application*.yaml` 中管理：

| 配置项 | 示例值 | 说明 |
| --- | --- | --- |
| `xxl.job.enabled` | `true` | 是否启用内嵌执行器 |
| `xxl.job.admin.addresses` | `http://xxl-job-admin:8080` 或 `http://xxl-job-admin:8080/xxl-job-admin` | 调度中心地址，**必须与 `XXL_JOB_ADMIN_CONTEXT_PATH` 对应** |
| `xxl.job.accessToken` | `default_token` | 需与 `xxl_job_group.access_token` 一致 |
| `xxl.job.executor.appname` | `system-server` / `infra-server` | 默认取 `spring.application.name` |
| `xxl.job.executor.port` | `9999` | 容器间每个容器 IP 独立，端口可复用 |
| `xxl.job.executor.logretentiondays` | `7` | 执行器任务日志保留天数 |

- 当前 `.env` 的 `XXL_JOB_ADMIN_CONTEXT_PATH=/` 时，执行器地址应为 `http://xxl-job-admin:8080`；
- 如果继续使用 full-cloud 配置中常见的 `/xxl-job-admin` 地址，请把 `.env` 的 `XXL_JOB_ADMIN_CONTEXT_PATH` 改为 `/xxl-job-admin`，并同步把执行器地址配成 `http://xxl-job-admin:8080/xxl-job-admin`。
- 调度中心与执行器必须能互相访问：两个编排都加入同一个外部网络 `baota_net`，调度中心服务名/容器名为 `xxl-job-admin`，执行器在调度中心侧使用容器 IP（由 xxl-job 自动识别），不要手工填写宿主机回环地址。
- 调度中心晚于执行器启动没问题：执行器会周期性重试注册。

在调度中心「执行器管理」看到 `system-server`、`infra-server` 自动注册，且「调度日志」能跑通一次真实任务，说明对接正常。

## 6. Nginx 反向代理（可选）

当前上下文路径为 `/` 时，可按实际域名/路径配置（示例为 `/xxl-job-admin/` 子路径，同时应把 `XXL_JOB_ADMIN_CONTEXT_PATH` 设为 `/xxl-job-admin`）：

```nginx
location /xxl-job-admin/ {
    proxy_pass http://127.0.0.1:9090;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_read_timeout 300s;
}
```

安全建议：

- 不要对公网裸露 9090，保持 `127.0.0.1` 绑定；
- 给调度中心入口增加 IP 白名单或 Basic Auth；
- 上线后立即修改 admin 密码和 `access_token`。

## 7. 故障排查

| 现象 | 排查与处理 |
| --- | --- |
| 启动报找不到镜像 / jar | 确认已把 `xxl-job-admin-3.5.0.jar` 放到 `docker/` 且 `XXL_JOB_JAR_FILE` 文件名一致；执行 `docker compose up -d --build` |
| 启动报 `Table 'xxl-job.xxl_job_info' doesn't exist` | 未导入 3.5.0 SQL，按 1.3 初始化 |
| 启动报 `Unknown column 'job_desc'` / `'title'` | 旧库未重建，按 1.3 备份后删库并导入 3.5.0 全量脚本 |
| 页面 404 | 确认 `XXL_JOB_ADMIN_CONTEXT_PATH` 与访问路径一致；当前默认 `/`，旧链接 `/xxl-job-admin/` 需要把该变量改为 `/xxl-job-admin` |
| 登录提示用户名或密码错误 | 3.5.0 使用 SHA-256，旧 MD5 哈希失效；旧库应备份后重建（默认 `admin/123456`），或执行 `UPDATE xxl_job_user SET password=SHA2('新密码',256)` |
| 执行器列表为空 | 检查 Nacos/应用配置中的 `xxl.job.enabled`、`xxl.job.admin.addresses` 是否与上下文路径一致、`xxl.job.accessToken` 是否匹配，以及 Nacos 是否覆盖了 `xxl.job.*`（full-cloud 编排已不再注入 `XXL_JOB_*` 环境变量，旧 `.env` 中的这些变量已失效） |
| 注册报 token 不匹配 | admin 按执行器组校验 token：`xxl_job_group.access_token` 必须等于执行器的 `xxl.job.accessToken`，改完两边都重启 |
| 调度失败但执行器在线 | 检查 admin 到执行器 `http://<容器IP>:9999` 是否可达（同一 `baota_net`）；确认没有手工填写错误的执行器 IP |
| `OOMKilled=true` | 检查宿主机 swap 是否开启、`free -m` 是否仍有可用内存；可适当调大 `XXL_JOB_MEMSWAP_LIMIT` 或降低 `-Xmx`；不要直接取消 `mem_limit` |
| 管理页面很慢 / 卡顿 | 容器内存可能大量在 swap 中，查看 `memory.swap.current` 与 `free -m`；说明服务器内存紧张，可按需调大 `XXL_JOB_MEM_LIMIT` 或增加内存 |
| 任务执行成功但看不到执行器日志 | 执行器日志路径由业务服务挂载（如 full-cloud 的 `system-server/logs`），检查对应宿主机目录权限和磁盘 |
| 日志文件占用磁盘 | Docker 日志已用 `local` 5m×2；应用日志在 `./applogs`，logback 限制 7 天 / 100MB；数据库日志保留 7 天 |

## 8. 回滚与清理

- 3.5.0 表结构与 2.4.0 不兼容，回滚到 2.4.0 需同时恢复旧库备份，并把执行器侧的 `xxl-job-core` 退回 2.4.0。
- 临时停用调度中心（不影响业务请求）：
  1. 在 full-cloud 的执行器配置（Nacos/应用配置）中把 `xxl.job.enabled` 设为 `false` 并重启业务服务，避免反复重连；
  2. 执行 `docker compose stop xxl-job-admin`；`restart: unless-stopped` 不会重新拉起已手动停止的容器。
- `docker compose down` 只删除本编排容器，不影响外部 MySQL 中的 `xxl-job` 数据，也不影响宿主机 `./applogs`（除非手动清理）。
