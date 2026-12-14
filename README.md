# Demo Big Data: MapReduce, Pig, Hive trên NASA access log

Một đề bài, giải ba lần bằng ba công cụ của Hadoop, rồi so sánh. Đây là mã nguồn đi kèm bộ slide "Big Data with Hadoop".

## Đề bài

File `data/NASA_access_log_Aug95_sample.gz` là log truy cập web server của NASA, tháng 8/1995: 1.569.898 dòng, khoảng 168 MB khi giải nén. Mỗi dòng có dạng:

```
in24.inetnebr.com - - [01/Aug/1995:00:00:01 -0400] "GET /shuttle/missions/sts-68/news/sts-68-mcc-05.txt HTTP/1.0" 200 1839
```

1. Đếm số request theo HTTP status.
2. Tìm 10 URL được truy cập nhiều nhất.
3. Tính tổng số byte trả về mỗi ngày.

Cả ba công cụ dùng chung một regex để tách mỗi dòng thành 7 trường (host, ts, method, url, protocol, status, bytes):

```
^(\S+) \S+ \S+ \[([^\]]+)\] "(\S+) (\S+)\s*(\S*)" (\d{3}) (\S+)$
```

Có 895 dòng hỏng không khớp regex; cả ba cách giải đều bỏ qua chúng.

## Cấu trúc

| Thư mục | Nội dung |
|---|---|
| `mapreduce/` | Mapper và reducer viết bằng Python, chạy bằng Hadoop Streaming |
| `pig/` | Script Pig Latin `queries.pig` |
| `hive/` | Script HiveQL `queries.hql` |
| `data/` | File log nén |
| `docker/`, `Dockerfile`, `docker-compose.yml` | Môi trường Hadoop 3.3.6 + Pig 0.17 + Hive 3.1.3 trong một container |

## Chạy nhanh bằng Docker

Cần Docker Desktop, cấp cho Docker ít nhất 6 GB RAM.

```bash
# 1. Build và bật container (lần đầu tải khoảng 1 GB, mất vài phút)
docker compose up -d --build

# 2. Đợi tới khi log in ra dòng READY rồi Ctrl+C
docker compose logs -f

# 3. Chạy từng công cụ
docker compose exec hadoop bash mapreduce/run.sh
docker compose exec hadoop bash pig/run.sh
docker compose exec hadoop bash hive/run.sh

# Tắt container (dữ liệu HDFS vẫn giữ trong volume)
docker compose down
```

Trong lúc chạy có thể xem giao diện web: HDFS ở http://localhost:9870, YARN ở http://localhost:8088.

Muốn thử MapReduce mà không cần Docker hay Hadoop, chỉ cần Python 3:

```bash
bash mapreduce/run.sh local
```

Hướng dẫn chi tiết của từng công cụ nằm trong README của thư mục tương ứng.

## Kết quả đúng

**Câu 1:** 200 → 1.398.207 · 304 → 134.138 · 302 → 26.437 · 404 → 10.020 · 403 → 171 · 501 → 27 · 500 → 3

**Câu 2:**

| URL | Lượt truy cập |
|---|---|
| /images/NASA-logosmall.gif | 97.384 |
| /images/KSC-logosmall.gif | 75.332 |
| /images/MOSAIC-logosmall.gif | 67.441 |
| /images/USA-logosmall.gif | 67.061 |
| /images/WORLD-logosmall.gif | 66.437 |
| /images/ksclogo-medium.gif | 62.771 |
| /ksc.html | 43.683 |
| /history/apollo/images/apollo-logo1.gif | 37.824 |
| /images/launch-logo.gif | 35.135 |
| / | 30.327 |

**Câu 3:** 30 ngày (không có 02/Aug/1995 vì server ngừng ghi log). Ngày 01/Aug/1995 là 529.321.719 byte; cao nhất là 31/Aug/1995 với 1.426.704.951 byte.

## Khi gặp lỗi

- **Container dừng hoặc job bị treo ở trạng thái ACCEPTED:** Docker thiếu RAM. Tăng RAM trong Docker Desktop > Settings > Resources.
- **Muốn làm lại từ đầu:** `docker compose down -v` xoá luôn dữ liệu HDFS và metastore, rồi `docker compose up -d`.
- **Pig mapreduce mode báo lỗi:** chạy `bash pig/run.sh local`, kết quả giống hệt.
