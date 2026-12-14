#!/usr/bin/env python3
# Câu 2: đếm số lượt truy cập mỗi URL. Nhả ra: url \t 1
import sys, io, re
LOG = re.compile(r'^(\S+) \S+ \S+ \[([^\]]+)\] "(\S+) (\S+)\s*(\S*)" (\d{3}) (\S+)$')
for line in io.TextIOWrapper(sys.stdin.buffer, encoding='latin-1'):
    m = LOG.match(line.rstrip('\n'))
    if m:
        print(f"{m.group(4)}\t1")
