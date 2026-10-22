import requests, os, urllib3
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
    r = s.get(host + f"/sap/bc/adt/ddic/tables/{tbl.lower()}/source/main",
              params={"sap-client": client, "sap-language": "IT"},
              headers={"Accept": "text/plain"},
              timeout=15)
    print(f"\n=== {tbl} (HTTP {r.status_code}) ===")
    print(r.text[:2000])
