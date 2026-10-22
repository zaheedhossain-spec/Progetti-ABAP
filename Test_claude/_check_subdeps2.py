import requests, os, urllib3, re
from dotenv import load_dotenv
urllib3.disable_warnings()
load_dotenv()
host = os.getenv("SAP_HOST")
client = os.getenv("SAP_CLIENT")
user = os.getenv("SAP_USER")
pwd = os.getenv("SAP_PASSWORD")
s = requests.Session()
s.auth = (user, pwd)
s.verify = False
params = {"sap-client": client, "sap-language": "IT"}

checks = [
    ("DE", "ZAFC_ORGANIZATIONAL_ID", "/sap/bc/adt/ddic/dataelements/zafc_organizational_id"),
    ("DOM", "SYSUUID_X16", "/sap/bc/adt/ddic/domains/sysuuid_x16"),
    ("DE", "INT4", "/sap/bc/adt/ddic/dataelements/int4"),
    ("DE", "FIELDNAME", "/sap/bc/adt/ddic/dataelements/fieldname"),
]

for typ, name, uri in checks:
    r = s.get(f"{host}{uri}", params=params, timeout=15)
    status = "OK" if r.status_code == 200 else "MISS"
    desc = ""
    if r.status_code == 200:
        d = re.findall(r'adtcore:description="([^"]*)"', r.text)
        desc = d[0] if d else ""
    print(f"  {status:5s} {typ:5s} {name:35s} {desc}")
