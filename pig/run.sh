#!/usr/bin/env bash
# Giải 3 câu bằng Pig (trong container).
#   bash pig/run.sh          chạy trên Hadoop (mapreduce mode, đọc file từ HDFS)
#   bash pig/run.sh local    chạy local mode, đọc file trong thư mục pig/
set -e
cd "$(dirname "$0")"
gunzip -c ../data/NASA_access_log_Aug95_sample.gz > access_log_Aug95

if [ "$1" = "local" ]; then
  pig -x local queries.pig
  exit 0
fi

until [ -f /tmp/hadoop-ready ]; do echo "Đợi Hadoop khởi động..."; sleep 3; done
# LOAD 'access_log_Aug95' trong mapreduce mode đọc từ thư mục home trên HDFS: /user/root
hdfs dfs -put -f access_log_Aug95 /user/root/access_log_Aug95
pig -x mapreduce queries.pig
