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
import re

des_to_check = [
    "ZDE_TIMESTAMP",
    "ZCOMPANY",
    "/NXI/P1_DTE_RUN_ID",
    "/NXI/P1_DTE_RUN_STATE",
    "/NXI/P1_DTE_ENV_ID",
    "IM_ABUKRS",
]

for de in des_to_check:
    url_name = de.lower().replace("/", "%2f") if "/" in de else de.lower()
    r = s.get(host + "/sap/bc/adt/ddic/dataelements/" + url_name,
              params={"sap-client": client, "sap-language": "IT"}, timeout=15)
    if r.status_code == 200:
        desc = re.findall(r'adtcore:description="([^"]*)"', r.text)
        d = desc[0] if desc else "N/A"
        print(f"  ESISTE   {de:35s} -> {d}")
    else:
        print(f"  MANCANTE {de:35s} (HTTP {r.status_code})")
