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
params = {"sap-client": client, "sap-language": "IT"}

# Try existing ZAFC TTs from search
for tt in ["zafc_api_tt_jobparameter", "zafc_step_t", "zafc_task_t"]:
    r = s.get(f"{host}/sap/bc/adt/ddic/tabletypes/{tt}/source/main",
              params=params, headers={"Accept": "text/plain"}, timeout=15)
    print(f"{tt} source: HTTP {r.status_code}")
    if r.status_code == 200:
        print(r.text[:500])
    print()

# Try XML format
for tt in ["zafc_api_tt_jobparameter"]:
    r = s.get(f"{host}/sap/bc/adt/ddic/tabletypes/{tt}",
              params=params, timeout=15)
    print(f"{tt} metadata: HTTP {r.status_code}")
    print(r.text[:1000])
