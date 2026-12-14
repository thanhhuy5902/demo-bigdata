# Một container chứa đủ Hadoop (HDFS + YARN), Pig và Hive để chạy bài tập.
# Chế độ pseudo-distributed: NameNode, DataNode, ResourceManager, NodeManager
# cùng chạy trong một máy, replication = 1.
FROM eclipse-temurin:8-jdk-jammy

ARG HADOOP_VERSION=3.3.6
ARG PIG_VERSION=0.17.0
ARG HIVE_VERSION=3.1.3
ARG APACHE=https://archive.apache.org/dist

RUN apt-get update \
 && apt-get install -y --no-install-recommends python3 wget procps \
 && rm -rf /var/lib/apt/lists/*

RUN wget -q ${APACHE}/hadoop/common/hadoop-${HADOOP_VERSION}/hadoop-${HADOOP_VERSION}.tar.gz \
 && tar xzf hadoop-${HADOOP_VERSION}.tar.gz -C /opt \
 && mv /opt/hadoop-${HADOOP_VERSION} /opt/hadoop \
 && rm hadoop-${HADOOP_VERSION}.tar.gz \
 && rm -rf /opt/hadoop/share/doc

RUN wget -q ${APACHE}/pig/pig-${PIG_VERSION}/pig-${PIG_VERSION}.tar.gz \
 && tar xzf pig-${PIG_VERSION}.tar.gz -C /opt \
 && mv /opt/pig-${PIG_VERSION} /opt/pig \
 && rm pig-${PIG_VERSION}.tar.gz

RUN wget -q ${APACHE}/hive/hive-${HIVE_VERSION}/apache-hive-${HIVE_VERSION}-bin.tar.gz \
 && tar xzf apache-hive-${HIVE_VERSION}-bin.tar.gz -C /opt \
 && mv /opt/apache-hive-${HIVE_VERSION}-bin /opt/hive \
 && rm apache-hive-${HIVE_VERSION}-bin.tar.gz

ENV JAVA_HOME=/opt/java/openjdk \
    HADOOP_HOME=/opt/hadoop \
    HADOOP_CONF_DIR=/opt/hadoop/etc/hadoop \
    HADOOP_MAPRED_HOME=/opt/hadoop \
    PIG_HOME=/opt/pig \
    PIG_CLASSPATH=/opt/hadoop/etc/hadoop \
    HIVE_HOME=/opt/hive \
    HDFS_NAMENODE_USER=root \
    HDFS_DATANODE_USER=root \
    HDFS_SECONDARYNAMENODE_USER=root \
    YARN_RESOURCEMANAGER_USER=root \
    YARN_NODEMANAGER_USER=root
ENV PATH=$PATH:$HADOOP_HOME/bin:$HADOOP_HOME/sbin:$PIG_HOME/bin:$HIVE_HOME/bin

# Hive 3.1.3 mang guava 19, Hadoop 3.3 cần guava 27: thay bằng bản của Hadoop.
RUN rm -f $HIVE_HOME/lib/guava-*.jar \
 && cp $HADOOP_HOME/share/hadoop/common/lib/guava-*-jre.jar $HIVE_HOME/lib/ \
 && echo "export JAVA_HOME=$JAVA_HOME" >> $HADOOP_CONF_DIR/hadoop-env.sh

COPY docker/core-site.xml docker/hdfs-site.xml docker/mapred-site.xml docker/yarn-site.xml $HADOOP_CONF_DIR/
COPY docker/hive-site.xml $HIVE_HOME/conf/
COPY docker/start.sh /usr/local/bin/start.sh
RUN chmod +x /usr/local/bin/start.sh

WORKDIR /lab
EXPOSE 9870 8088
CMD ["/usr/local/bin/start.sh"]
