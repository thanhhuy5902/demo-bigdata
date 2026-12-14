-- Bài tập NASA access log, giải bằng Hive.
-- Chạy: hive -f queries.hql   (hoặc dán từng câu vào beeline)

-- Bước chung: tạo bảng, dùng RegexSerDe để tách 7 trường từ mỗi dòng log
DROP TABLE IF EXISTS nasa_log;
CREATE TABLE nasa_log (
  host STRING, ts STRING, method STRING, url STRING,
  protocol STRING, status STRING, bytes STRING
)
ROW FORMAT SERDE 'org.apache.hadoop.hive.serde2.RegexSerDe'
WITH SERDEPROPERTIES (
  'input.regex' = '^(\\S+) \\S+ \\S+ \\[([^\\]]+)\\] "(\\S+) (\\S+)\\s*(\\S*)" (\\d{3}) (\\S+)$'
)
STORED AS TEXTFILE;

LOAD DATA LOCAL INPATH 'access_log_Aug95' OVERWRITE INTO TABLE nasa_log;

-- Câu 1: số request theo HTTP status
SELECT status, COUNT(*) AS n
FROM nasa_log
WHERE status IS NOT NULL
GROUP BY status
ORDER BY n DESC;

-- Câu 2: top 10 URL được truy cập nhiều nhất
SELECT url, COUNT(*) AS hits
FROM nasa_log
WHERE url IS NOT NULL
GROUP BY url
ORDER BY hits DESC
LIMIT 10;

-- Câu 3: tổng byte trả về mỗi ngày
SELECT substr(ts, 1, 11) AS day,
       SUM(CASE WHEN bytes = '-' THEN 0 ELSE CAST(bytes AS BIGINT) END) AS total_bytes
FROM nasa_log
WHERE ts IS NOT NULL
GROUP BY substr(ts, 1, 11)
ORDER BY day;
