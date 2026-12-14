# Hive

Hive cho phép truy vấn file trên HDFS bằng SQL (HiveQL). Hive tự dịch câu SQL thành các job MapReduce.

## File `queries.hql`

1. **Tạo bảng `nasa_log`** với `RegexSerDe`: Hive dùng regex để biến mỗi dòng log thành một hàng 7 cột. Nhóm ngoặc thứ nhất vào cột thứ nhất, nhóm thứ hai vào cột thứ hai, và cứ thế. Mọi cột đều là STRING, và dòng không khớp regex thành hàng toàn NULL.
2. **`LOAD DATA LOCAL INPATH`**: chép file log vào thư mục của bảng trong HDFS (`/user/hive/warehouse/nasa_log`), không chuyển đổi gì. Đây là schema-on-read: file vẫn là chữ thô, chỉ lúc đọc mới áp cột.
3. **Ba câu SELECT** cho 3 câu hỏi. `WHERE ... IS NOT NULL` dùng để bỏ dòng hỏng, còn `CAST(bytes AS BIGINT)` dùng để cộng số byte.

## Chạy

Trong container (xem README ở thư mục gốc để bật container):

```bash
docker compose exec hadoop bash hive/run.sh
```

Script giải nén log vào thư mục `hive/` rồi chạy `hive -f queries.hql`. Metastore dùng Derby, lưu ở `/data/metastore_db` trong container và đã được tạo sẵn khi container khởi động.

Muốn gõ từng câu:

```bash
docker compose exec hadoop bash
cd hive && hive
hive> SELECT status, COUNT(*) AS n FROM nasa_log WHERE status IS NOT NULL GROUP BY status ORDER BY n DESC;
```

Lần chạy đầu Hive in nhiều cảnh báo (SLF4J, "Hive-on-MR is deprecated"). Đó là bình thường; kết quả nằm sau mỗi dòng `OK`.
