#!/usr/bin/env bash
# Giải 3 câu bằng Hive (trong container).
#   bash hive/run.sh
set -e
cd "$(dirname "$0")"
# LOAD DATA LOCAL INPATH 'access_log_Aug95' đọc file này trong thư mục hive/
gunzip -c ../data/NASA_access_log_Aug95_sample.gz > access_log_Aug95

until [ -f /tmp/hadoop-ready ]; do echo "Đợi Hadoop khởi động..."; sleep 3; done
hive -f queries.hql
