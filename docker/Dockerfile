# base image
FROM eclipse-temurin:25-jre

# jar path, relative to this directory (the build context); override with --build-arg JAR_FILE=...
ARG JAR_FILE=xxl-job-admin-*.jar

# set params
ENV PARAMS=""

# default jvm options, compose overrides with JAVA_OPTS
ENV JAVA_OPTS="-Xms64m -Xmx192m -XX:MetaspaceSize=64m -XX:MaxMetaspaceSize=128m -XX:ReservedCodeCacheSize=32m -XX:MaxDirectMemorySize=32m -Xss512k -XX:ActiveProcessorCount=1 -XX:+UseSerialGC -XX:+UseCompactObjectHeaders -XX:+ExitOnOutOfMemoryError -Duser.timezone=Asia/Shanghai"

# set timezone
ENV TZ=PRC
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# copy jar
COPY ${JAR_FILE} /app.jar

# expose port
EXPOSE 8080

# command
# log home: -e LOG_HOME=/data/applogs
# jvm options: -e JAVA_OPTS="-Xms128m -Xmx128m"
# app params: -e PARAMS="--server.port=8080"
ENTRYPOINT ["sh","-c","exec java $JAVA_OPTS ${LOG_HOME:+-DLOG_HOME=$LOG_HOME} -jar /app.jar $PARAMS"]
