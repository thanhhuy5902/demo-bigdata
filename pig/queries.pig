-- Bài tập NASA access log, giải bằng Pig.
-- Chạy: pig -x local queries.pig   (hoặc pig -x mapreduce queries.pig trên cluster)

-- Bước chung: đọc từng dòng rồi tách 7 trường bằng regex
logs   = LOAD 'access_log_Aug95' USING TextLoader() AS (line:chararray);
parsed = FOREACH logs GENERATE FLATTEN(
           REGEX_EXTRACT_ALL(line, '^(\\S+) \\S+ \\S+ \\[([^\\]]+)\\] "(\\S+) (\\S+)\\s*(\\S*)" (\\d{3}) (\\S+)$'))
         AS (host:chararray, ts:chararray, method:chararray, url:chararray,
             protocol:chararray, status:chararray, size_str:chararray);
clean  = FILTER parsed BY status IS NOT NULL;

-- Câu 1: số request theo HTTP status
by_status = GROUP clean BY status;
q1        = FOREACH by_status GENERATE group AS status, COUNT(clean) AS n;
q1_sorted = ORDER q1 BY n DESC;
DUMP q1_sorted;

-- Câu 2: top 10 URL được truy cập nhiều nhất
by_url  = GROUP clean BY url;
q2      = FOREACH by_url GENERATE group AS url, COUNT(clean) AS hits;
q2_sorted = ORDER q2 BY hits DESC;
q2_top    = LIMIT q2_sorted 10;
DUMP q2_top;

-- Câu 3: tổng byte trả về mỗi ngày
with_day  = FOREACH clean GENERATE SUBSTRING(ts, 0, 11) AS day,
                                   (size_str == '-' ? 0L : (long) size_str) AS size;
by_day    = GROUP with_day BY day;
q3        = FOREACH by_day GENERATE group AS day, SUM(with_day.size) AS total_bytes;
q3_sorted = ORDER q3 BY day;
DUMP q3_sorted;
