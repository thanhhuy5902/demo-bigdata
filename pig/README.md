# Pig

Pig Latin mô tả xử lý thành một chuỗi bước biến đổi dữ liệu (LOAD → FOREACH → FILTER → GROUP → …). Pig tự dịch chuỗi bước đó thành các job MapReduce.

## File `queries.pig`

| Bước | Làm gì |
|---|---|
| `LOAD ... USING TextLoader()` | Đọc mỗi dòng log thành một trường `line` |
| `REGEX_EXTRACT_ALL` + `FLATTEN` | Tách dòng thành 7 trường theo regex; dòng không khớp thành null |
| `FILTER ... IS NOT NULL` | Bỏ 895 dòng hỏng |
| `GROUP` | Gom các dòng cùng key thành một bag, tương ứng bước shuffle |
| `COUNT`, `SUM` | Đếm hoặc cộng trong mỗi bag, tương ứng bước reduce |
| `ORDER`, `LIMIT` | Sắp xếp và lấy top 10, có sẵn |
| `DUMP` | In kết quả ra màn hình |

## Chạy

Trong container (xem README ở thư mục gốc để bật container):

```bash
# Trên Hadoop: đọc file từ HDFS /user/root/access_log_Aug95, chạy bằng YARN
docker compose exec hadoop bash pig/run.sh

# Local mode: đọc file trong thư mục pig/, không dùng HDFS và YARN; nhanh hơn, hợp để thử
docker compose exec hadoop bash pig/run.sh local
```

Nếu tự gõ lệnh:

```bash
gunzip -c ../data/NASA_access_log_Aug95_sample.gz > access_log_Aug95
pig -x local queries.pig
```

Kết quả hiện ra ở 3 chỗ `DUMP`, xen giữa log của Pig. Mỗi dòng là một tuple, ví dụ `(200,1398207)`.
