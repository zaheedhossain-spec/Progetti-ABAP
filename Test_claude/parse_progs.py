import re
import sys

with open(r'C:\Users\zhossain012\.claude\projects\c--Users-zhossain012-Desktop-Progetti-Text-claude\a63ae260-476c-40b3-8ebc-75adbb2ed20c\tool-results\bjnqa3wd3.txt', 'r', encoding='utf-8') as f:
    content = f.read()

matches = re.findall(r'adtcore:type="PROG/P" adtcore:name="([^"]+)" adtcore:packageName="([^"]+)" adtcore:description="([^"]*?)"', content)

start_after = sys.argv[1] if len(sys.argv) > 1 else ""

for name, pkg, desc in sorted(matches):
    if name > start_after:
        print(f'{name:<40} {pkg:<20} {desc}')
