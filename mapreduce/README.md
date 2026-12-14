# MapReduce (Hadoop Streaming + Python)

Hadoop Streaming cho phép viết mapper và reducer bằng bất kỳ ngôn ngữ nào: Hadoop đưa dữ liệu vào stdin và đọc kết quả từ stdout, mỗi dòng có dạng `key<TAB>value`.

## Các file

| File | Vai trò |
|---|---|
| `mapper_status.py` | Câu 1: nhả ra `(status, 1)` cho mỗi dòng log |
| `mapper_url.py` | Câu 2: nhả ra `(url, 1)` |
| `mapper_bytes.py` | Câu 3: nhả ra `(ngày, số byte)`; byte là `-` thì tính 0 |
| `reducer_sum.py` | Dùng chung cho cả 3 câu: cộng value theo từng key |
| `run.sh` | Đưa dữ liệu lên HDFS rồi chạy cả 3 job |

Ba câu chỉ khác nhau ở mapper, tức là ở chỗ chọn key và value. Reducer giống nhau vì câu nào cũng là "cộng theo key".

## Chạy

**Thử trên máy, không cần Hadoop** (chỉ cần Python 3). Lệnh `sort` ở giữa đóng vai bước shuffle & sort:

```bash
bash run.sh local

# hoặc từng câu bằng tay
gunzip -c ../data/NASA_access_log_Aug95_sample.gz | python3 mapper_status.py | sort | python3 reducer_sum.py
```

**Trên Hadoop**, trong container (xem README ở thư mục gốc để bật container):

```bash
docker compose exec hadoop bash mapreduce/run.sh
```

Script làm 3 việc:

1. Giải nén log rồi `hdfs dfs -put` lên `/lab/nasa/input`. File 168 MB được cắt thành 2 block, nên mỗi job có 2 map task.
2. Chạy 3 job Hadoop Streaming, output nằm ở `/lab/nasa/q1`, `q2`, `q3`.
3. In kết quả. Riêng câu 2 phải sắp thêm theo số đếm rồi lấy 10 dòng đầu, vì output của reducer chỉ được sắp theo key (URL).

Lệnh chạy một job, giống trên slide:

```bash
hadoop jar $HADOOP_HOME/share/hadoop/tools/lib/hadoop-streaming-*.jar \
  -files mapper_status.py,reducer_sum.py \
  -mapper "python3 mapper_status.py" -reducer "python3 reducer_sum.py" \
  -input /lab/nasa/input -output /lab/nasa/q1
```

## Thêm combiner (tuỳ chọn)

Thêm `-combiner "python3 reducer_sum.py"` vào lệnh trên thì mỗi máy map sẽ cộng tạm trước khi gửi qua mạng. Ví dụ `(200,1)(200,1)` thành `(200,2)`. Kết quả không đổi, nhưng ở câu 1 số dòng đi qua bước shuffle giảm từ khoảng 1,57 triệu xuống còn 7 dòng mỗi map task. Dùng được vì phép cộng gom nhiều lần vẫn ra cùng kết quả; với phép tính trung bình thì không dùng được.
