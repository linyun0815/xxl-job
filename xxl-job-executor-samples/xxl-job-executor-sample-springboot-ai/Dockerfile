# base image
FROM eclipse-temurin:25-jre

# set params
ENV PARAMS=""

# default jvm options, override with: -e JAVA_OPTS="..."
ENV JAVA_OPTS="-Xms64m -Xmx128m -XX:MetaspaceSize=48m -XX:MaxMetaspaceSize=96m -XX:ReservedCodeCacheSize=32m -XX:MaxDirectMemorySize=32m -Xss512k -XX:ActiveProcessorCount=2 -XX:+UseSerialGC -XX:+UseCompactObjectHeaders -Dio.netty.eventLoopThreads=2 -XX:+ExitOnOutOfMemoryError -Duser.timezone=Asia/Shanghai"

# set timezone
ENV TZ=PRC
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# copy jar
ADD target/xxl-job-executor-sample-springboot-ai*.jar /app.jar

# command
# log home: -e LOG_HOME=/data/applogs
# jvm options: -e JAVA_OPTS="-Xms128m -Xmx128m"
# app params: -e PARAMS="--server.port=8080"
ENTRYPOINT ["sh","-c","exec java $JAVA_OPTS ${LOG_HOME:+-DLOG_HOME=$LOG_HOME} -jar /app.jar $PARAMS"]
