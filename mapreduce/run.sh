#!/usr/bin/env bash
# Giải 3 câu bằng MapReduce (Hadoop Streaming + Python).
#   bash mapreduce/run.sh         chạy trên Hadoop (trong container)
#   bash mapreduce/run.sh local   chạy thử bằng pipe, chỉ cần python3, không cần Hadoop
set -e
cd "$(dirname "$0")"
DATA=../data/NASA_access_log_Aug95_sample.gz

if [ "$1" = "local" ]; then
  # Lệnh sort ở giữa đóng vai bước shuffle & sort của Hadoop
  for q in status url bytes; do
    gunzip -c $DATA | python3 mapper_$q.py | LC_ALL=C sort | python3 reducer_sum.py > /tmp/out_$q.txt
  done
  echo "== Câu 1";  sort -t$'\t' -k2 -nr /tmp/out_status.txt
  echo "== Câu 2";  sort -t$'\t' -k2 -nr /tmp/out_url.txt | head -10
  echo "== Câu 3";  cat /tmp/out_bytes.txt
  exit 0
fi

until [ -f /tmp/hadoop-ready ]; do echo "Đợi Hadoop khởi động..."; sleep 3; done
STREAMING=$(ls $HADOOP_HOME/share/hadoop/tools/lib/hadoop-streaming-*.jar)

# Đưa file log lên HDFS: lúc này file bị cắt thành block 128 MB
gunzip -c $DATA > /tmp/access_log_Aug95
hdfs dfs -mkdir -p /lab/nasa/input
hdfs dfs -put -f /tmp/access_log_Aug95 /lab/nasa/input/

run () {   # $1 = mapper, $2 = thư mục output
  hdfs dfs -rm -r -f /lab/nasa/$2
  hadoop jar $STREAMING \
    -files $1,reducer_sum.py \
    -mapper "python3 $1" \
    -reducer "python3 reducer_sum.py" \
    -input /lab/nasa/input -output /lab/nasa/$2
}

run mapper_status.py q1    # Câu 1
run mapper_url.py    q2    # Câu 2
run mapper_bytes.py  q3    # Câu 3

echo "== Câu 1";  hdfs dfs -cat /lab/nasa/q1/part-* | sort -t$'\t' -k2 -nr
echo "== Câu 2";  hdfs dfs -cat /lab/nasa/q2/part-* | sort -t$'\t' -k2 -nr | head -10
echo "== Câu 3";  hdfs dfs -cat /lab/nasa/q3/part-* | sort
