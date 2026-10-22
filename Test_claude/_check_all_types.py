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

types_to_check = [
    "ZDE_TIMESTAMP", "ZCOMPANY", "ZAFC_DATA_F", "ZAFC_ORA_F",
    "ZAFC_DE_STEP_DESCR", "ZDESCR_STAT_TECN", "ZDESCR_STAT_LOG",
    "ZAFC_DE_REFERENCEID", "ZAFC_DE_JOBNAME", "ZAFC_DE_VERSION",
    "ZAFC_QUERY_ID", "ZAFC_DE_ID_RUN", "ZAFC_DE_FUNC_MAP",
    "ZAFC_API_JOBDEFINITION", "ZAFC_API_JOBPARAMETERDEFINE",
    "ZAFC_API_CAPABILITIES", "ZAFC_API_JOB", "ZAFC_API_JOBCREATE",
    "ZDE_TAB_REFERENCE", "ZCL_EMAIL_MANAGER",
    "ZTB_FLOW_DEF", "ZAFC_QUERY_ESITI", "ZAFC_QUERYRESULT",
]

endpoints = [
    ("DTEL", "/sap/bc/adt/ddic/dataelements/"),
    ("TABL", "/sap/bc/adt/ddic/tables/"),
    ("CLAS", "/sap/bc/adt/oo/classes/"),
    ("DOMA", "/sap/bc/adt/ddic/domains/"),
    ("TTYP", "/sap/bc/adt/ddic/tabletypes/"),
]

missing = []
found = []

for t in types_to_check:
    name_lower = t.lower()
    obj_found = False
    for otype, ep in endpoints:
        r = s.get(host + ep + name_lower,
                  params={"sap-client": client, "sap-language": "IT"}, timeout=15)
        if r.status_code == 200:
            desc = re.findall(r'adtcore:description="([^"]*)"', r.text)
            d = desc[0] if desc else ""
            print(f"  ESISTE   {t:40s} [{otype}] {d}")
            found.append((t, otype, d))
            obj_found = True
            break
    if not obj_found:
        print(f"  MANCANTE {t}")
        missing.append(t)

print(f"\n=== MANCANTI: {len(missing)} ===")
for m in missing:
    print(f"  - {m}")
print(f"\n=== ESISTENTI: {len(found)} ===")
for f in found:
    print(f"  - {f[0]} ({f[1]}) {f[2]}")
