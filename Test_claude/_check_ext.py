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

# Check external classes
for c in ["ZCL_EMAIL_MANAGER", "ZCL_CUSTOMIZING_MANAGER"]:
    r = s.get(host + "/sap/bc/adt/oo/classes/" + c.lower(),
              params={"sap-client": client, "sap-language": "IT"}, timeout=15)
    print(f"Classe {c}: HTTP {r.status_code}")

# Check external tables
for t in ["ZTB_FLOW_DEF"]:
    r = s.get(host + "/sap/bc/adt/ddic/tables/" + t.lower(),
              params={"sap-client": client, "sap-language": "IT"}, timeout=15)
    print(f"Tabella {t}: HTTP {r.status_code}")

# Check ZDE_TAB_REFERENCE as DE
r = s.get(host + "/sap/bc/adt/ddic/dataelements/zde_tab_reference",
          params={"sap-client": client, "sap-language": "IT"}, timeout=15)
print(f"DE ZDE_TAB_REFERENCE: HTTP {r.status_code}")

# Check if TIMESTAMPL domain exists
r = s.get(host + "/sap/bc/adt/ddic/domains/timestampl",
          params={"sap-client": client, "sap-language": "IT"}, timeout=15)
print(f"Dominio TIMESTAMPL: HTTP {r.status_code}")

# Check TZNTSTMPS
r = s.get(host + "/sap/bc/adt/ddic/dataelements/tzntstmps",
          params={"sap-client": client, "sap-language": "IT"}, timeout=15)
print(f"DE TZNTSTMPS: HTTP {r.status_code}")
if r.status_code == 200:
    desc = re.findall(r'adtcore:description="([^"]*)"', r.text)
    print(f"  -> {desc}")

r = s.get(host + "/sap/bc/adt/ddic/dataelements/timestampl",
          params={"sap-client": client, "sap-language": "IT"}, timeout=15)
print(f"DE TIMESTAMPL: HTTP {r.status_code}")
if r.status_code == 200:
    desc = re.findall(r'adtcore:description="([^"]*)"', r.text)
    print(f"  -> {desc}")
