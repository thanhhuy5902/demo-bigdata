#!/usr/bin/env python3
# Dùng chung cho cả 3 câu: cộng value của từng key.
# Hadoop đưa vào các dòng đã sort theo key, nên chỉ cần cộng tới khi key đổi.
import sys
current, total = None, 0
for line in sys.stdin:
    key, value = line.rstrip('\n').split('\t', 1)
    if key != current:
        if current is not None:
            print(f"{current}\t{total}")
        current, total = key, 0
    total += int(value)
if current is not None:
    print(f"{current}\t{total}")
