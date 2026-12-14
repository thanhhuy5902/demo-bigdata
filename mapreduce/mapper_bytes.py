#!/usr/bin/env python3
# Câu 3: tổng byte trả về mỗi ngày. Nhả ra: ngày \t số byte
import sys, io, re
LOG = re.compile(r'^(\S+) \S+ \S+ \[([^\]]+)\] "(\S+) (\S+)\s*(\S*)" (\d{3}) (\S+)$')
for line in io.TextIOWrapper(sys.stdin.buffer, encoding='latin-1'):
    m = LOG.match(line.rstrip('\n'))
    if m:
        day = m.group(2)[:11]            # 01/Aug/1995
        size = m.group(7)
        print(f"{day}\t{0 if size == '-' else int(size)}")
