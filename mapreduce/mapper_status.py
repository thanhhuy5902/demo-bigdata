#!/usr/bin/env python3
# Câu 1: đếm số request theo HTTP status. Nhả ra: status \t 1
import sys, io, re
LOG = re.compile(r'^(\S+) \S+ \S+ \[([^\]]+)\] "(\S+) (\S+)\s*(\S*)" (\d{3}) (\S+)$')
for line in io.TextIOWrapper(sys.stdin.buffer, encoding='latin-1'):
    m = LOG.match(line.rstrip('\n'))
    if m:
        print(f"{m.group(6)}\t1")
