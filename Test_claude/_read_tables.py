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

for tbl in ["ZAFC_SRV_JOBDEF", "ZAFC_SRV_PARAM"]:
    r = s.get(host + "/sap/bc/adt/ddic/tables/" + tbl.lower(),
              params={"sap-client": client, "sap-language": "IT"},
              headers={"Accept": "application/vnd.sap.adt.tables.v2+xml"},
              timeout=15)
    print(f"\n=== {tbl} (HTTP {r.status_code}) ===")
    if r.status_code == 200:
        fields = re.findall(r'fieldName="(\w+)"[^>]*dataElementName="([^"]*)"', r.text)
        if not fields:
            fields = re.findall(r'dd:fieldName="(\w+)"', r.text)
        for f in fields:
            print(f"  {f}")
        if not fields:
            print(r.text[:2000])
