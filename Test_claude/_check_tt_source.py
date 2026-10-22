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

# Search for active ZAFC table types
r = s.get(f"{host}/sap/bc/adt/repository/informationsystem/search",
          params={**params, "operation": "quickSearch", "query": "ZAFC_*", "maxResults": "50",
                  "objectType": "TTYP"},
          timeout=30)
print("TTYP search:", r.status_code)
print(r.text[:2000])

# Try to read source of a known active TT
for tt in ["zafc_t_step", "zafc_t_conn"]:
    r = s.get(f"{host}/sap/bc/adt/ddic/tabletypes/{tt}/source/main",
              params=params, headers={"Accept": "text/plain"}, timeout=15)
    print(f"\n{tt} source: HTTP {r.status_code}")
    if r.status_code == 200:
        print(r.text[:500])
