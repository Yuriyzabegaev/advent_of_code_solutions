import re

regex = re.compile(r"(.+)\1+")

with open("2025/day2/test_input.txt") as f:
    ranges = f.read().split(",")

sum = 0
for r in ranges:
    start, end = r.split("-")
    for i in range(int(start), int(end) + 1):
        if regex.search(str(i)) != None:
            sum += i

print(sum)
