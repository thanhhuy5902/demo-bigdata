#!/usr/bin/env bash
# Khởi động HDFS + YARN trong container, chuẩn bị thư mục cho Pig và Hive.
set -e
rm -f /tmp/hadoop-ready

# Lần chạy đầu: format NameNode (tạo metadata rỗng)
if [ ! -d /data/hdfs/namenode/current ]; then
  hdfs namenode -format -force -nonInteractive
fi

hdfs --daemon start namenode
hdfs --daemon start datanode
yarn --daemon start resourcemanager
yarn --daemon start nodemanager
mapred --daemon start historyserver   # Pig hỏi trạng thái job đã xong qua cổng 10020

hdfs dfsadmin -safemode wait
hdfs dfs -mkdir -p /tmp /user/root /user/hive/warehouse /lab/nasa/input
hdfs dfs -chmod 1777 /tmp
hdfs dfs -chmod g+w /user/hive/warehouse

# Lần chạy đầu: tạo metastore (Derby) cho Hive
if [ ! -d /data/metastore_db ]; then
  (cd /data && schematool -dbType derby -initSchema)
fi

touch /tmp/hadoop-ready
echo "=============================================="
echo " READY: HDFS http://localhost:9870 | YARN http://localhost:8088"
echo "=============================================="
tail -f /dev/null
