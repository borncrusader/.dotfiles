import json, sys
from datetime import datetime, timezone, timedelta

prs = json.load(sys.stdin)
PT = timezone(timedelta(hours=-7))  # PDT
start = datetime(2026, 4, 20, 0, 0, tzinfo=PT)
end = datetime(2026, 4, 26, 23, 59, 59, tzinfo=PT)

filtered = [p for p in prs if start <= datetime.fromisoformat(p['createdAt'].replace('Z','+00:00')) <= end]
for p in filtered:
    date = datetime.fromisoformat(p['createdAt'].replace('Z','+00:00')).astimezone(PT).strftime('%b %d %H:%M PT')
    print(f"{date} | #{p['number']} | {p['state']} | {p['title']}")
