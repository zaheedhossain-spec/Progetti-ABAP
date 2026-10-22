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

for de in ["ZAFC_DE_REFERENCEID", "ZAFC_DE_ID_TRANSAZIONE", "ZAFC_DE_JOBNAME", "ZAFC_DE_VERSION"]:
    r = s.get(host + "/sap/bc/adt/ddic/dataelements/" + de.lower(),
              params={"sap-client": client, "sap-language": "IT"}, timeout=15)
    desc = re.findall(r'adtcore:description="([^"]*)"', r.text) if r.status_code == 200 else []
    print(f"  DE {de}: HTTP {r.status_code} {desc[0] if desc else ''}")

r = s.get(host + "/sap/bc/adt/ddic/tabletypes/zafc_t_job_parameter_value",
          params={"sap-client": client, "sap-language": "IT"}, timeout=15)
print(f"  TT ZAFC_T_JOB_PARAMETER_VALUE: HTTP {r.status_code}")
if r.status_code == 200:
    desc = re.findall(r'adtcore:description="([^"]*)"', r.text)
    print(f"    -> {desc}")
