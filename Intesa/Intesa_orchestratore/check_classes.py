import requests, os, urllib3, re
from dotenv import load_dotenv
urllib3.disable_warnings()
load_dotenv(r"C:\Users\zhossain012\Desktop\Progetti\Test_claude\.env")
HOST = os.getenv("SAP_HOST")
CLIENT = os.getenv("SAP_CLIENT")
USER = os.getenv("SAP_USER")
PWD = os.getenv("SAP_PASSWORD")
s = requests.Session()
s.auth = (USER, PWD)
s.verify = False
params = {"sap-client": CLIENT, "sap-language": "IT"}

r = s.get(f"{HOST}/sap/bc/adt/repository/informationsystem/search",
          params={**params, "operation": "quickSearch", "query": "ZAFC_*", "maxResults": "50", "objectType": "CLAS"},
          timeout=30)
classes = re.findall(r'adtcore:name="([^"]*)"', r.text)
print(f"Classi trovate: {len(classes)}")
for name in sorted(classes):
    r2 = s.get(f"{HOST}/sap/bc/adt/oo/classes/{name.lower()}", params=params, timeout=15)
    ver = re.search(r'adtcore:version="([^"]*)"', r2.text) if r2.status_code == 200 else None
    status = ver.group(1) if ver else f"HTTP {r2.status_code}"
    flag = "[OK]" if status == "active" else "[!!]"
    print(f"  {flag} {name} — {status}")
