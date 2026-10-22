"""Check activation status of all objects - look for inactive ones."""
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

inactive = []
active = []
errors = []

# Check structures
structs = ["ZAFC_API_CAPABILITIES","ZAFC_API_JOB","ZAFC_API_JOBCREATE","ZAFC_API_JOBDEFINITION",
           "ZAFC_API_JOBPARAMETER","ZAFC_API_JOBPARAMETERDEFINE","ZAFC_API_JOBRESULT",
           "ZAFC_API_NOTIFICATION","ZAFC_QUERYRESULT"]
for name in structs:
    r = s.get(f"{HOST}/sap/bc/adt/ddic/structures/{name.lower()}", params=params, timeout=15)
    if r.status_code == 200:
        ver = re.search(r'adtcore:version="([^"]*)"', r.text)
        status = ver.group(1) if ver else "?"
        if status == "inactive":
            inactive.append(("STRU", name, status))
        else:
            active.append(("STRU", name, status))
    else:
        errors.append(("STRU", name, f"HTTP {r.status_code}"))

# Check tables
tables = ["ZAFC_CONN","ZAFC_DASHBOARD","ZAFC_LENTITY","ZAFC_LOG","ZAFC_PAPM_RUN",
          "ZAFC_PREDECESSOR","ZAFC_QUERY_DEF","ZAFC_QUERY_ESITI","ZAFC_QUERY_MAP",
          "ZAFC_SRV_JOBDEF","ZAFC_SRV_PARAM","ZAFC_STEP","ZAFC_STEP_CUST","ZAFC_TASK"]
for name in tables:
    r = s.get(f"{HOST}/sap/bc/adt/ddic/tables/{name.lower()}", params=params, timeout=15)
    if r.status_code == 200:
        ver = re.search(r'adtcore:version="([^"]*)"', r.text)
        status = ver.group(1) if ver else "?"
        if status == "inactive":
            inactive.append(("TABL", name, status))
        else:
            active.append(("TABL", name, status))
    else:
        errors.append(("TABL", name, f"HTTP {r.status_code}"))

# Check table types
tts = ["ZAFC_API_TT_JOBPARAMETER","ZAFC_LOG_T","ZAFC_PREDECESSOR_T","ZAFC_STEP_CUST_T","ZAFC_STEP_T","ZAFC_TASK_T"]
for name in tts:
    r = s.get(f"{HOST}/sap/bc/adt/ddic/tabletypes/{name.lower()}", params=params, timeout=15)
    if r.status_code == 200:
        ver = re.search(r'adtcore:version="([^"]*)"', r.text)
        status = ver.group(1) if ver else "?"
        if status == "inactive":
            inactive.append(("TTYP", name, status))
        else:
            active.append(("TTYP", name, status))
    else:
        errors.append(("TTYP", name, f"HTTP {r.status_code}"))

# Check the 15 missing objects we were going to create
missing_de = ["ZDE_TIMESTAMP","ZCOMPANY","ZDE_TAB_REFERENCE","ZAFC_JOB_PARAMETER_NAME","ZAFC_UUID","ZAFC_ORGANIZATIONAL_ID"]
for name in missing_de:
    r = s.get(f"{HOST}/sap/bc/adt/ddic/dataelements/{name.lower()}", params=params, timeout=15)
    if r.status_code == 200:
        ver = re.search(r'adtcore:version="([^"]*)"', r.text)
        status = ver.group(1) if ver else "?"
        if status == "inactive":
            inactive.append(("DTEL*", name, status))
        else:
            active.append(("DTEL*", name, status))
    else:
        errors.append(("DTEL*", name, f"HTTP {r.status_code}"))

missing_stru = ["ZAFC_RANGE_ROW","ZAFC_PAGING_PROPERTIES","ZAFC_S_ORG_CONTEXT",
                "ZAFC_JOB_PARAMETER_VALUE","ZAFC_SELECT_OPTION_PROXY","ZAFC_S_COLLECTION_FILTER"]
for name in missing_stru:
    r = s.get(f"{HOST}/sap/bc/adt/ddic/structures/{name.lower()}", params=params, timeout=15)
    if r.status_code == 200:
        ver = re.search(r'adtcore:version="([^"]*)"', r.text)
        status = ver.group(1) if ver else "?"
        if status == "inactive":
            inactive.append(("STRU*", name, status))
        else:
            active.append(("STRU*", name, status))
    else:
        errors.append(("STRU*", name, f"HTTP {r.status_code}"))

missing_tt = ["ZAFC_T_RANGE_ROW","ZAFC_T_FIELDNAME","ZAFC_T_JOB_PARAMETER_VALUE"]
for name in missing_tt:
    r = s.get(f"{HOST}/sap/bc/adt/ddic/tabletypes/{name.lower()}", params=params, timeout=15)
    if r.status_code == 200:
        ver = re.search(r'adtcore:version="([^"]*)"', r.text)
        status = ver.group(1) if ver else "?"
        if status == "inactive":
            inactive.append(("TTYP*", name, status))
        else:
            active.append(("TTYP*", name, status))
    else:
        errors.append(("TTYP*", name, f"HTTP {r.status_code}"))

# Check classes
r = s.get(f"{HOST}/sap/bc/adt/repository/informationsystem/search",
          params={**params, "operation": "quickSearch", "query": "ZAFC_*", "maxResults": "50", "objectType": "CLAS"},
          timeout=30)
classes = re.findall(r'adtcore:name="([^"]*)"', r.text)
for name in sorted(classes):
    r = s.get(f"{HOST}/sap/bc/adt/oo/classes/{name.lower()}", params=params, timeout=15)
    if r.status_code == 200:
        ver = re.search(r'adtcore:version="([^"]*)"', r.text)
        status = ver.group(1) if ver else "?"
        if status == "inactive":
            inactive.append(("CLAS", name, status))
        else:
            active.append(("CLAS", name, status))
    else:
        errors.append(("CLAS", name, f"HTTP {r.status_code}"))

# Check programs
progs = ["ZAFC_DASHBOARD","ZAFC_INSERT_TASK","ZAFC_PAR","ZAFC_TASK_CHECKER","ZAFC_TASK_RUNNER"]
for name in progs:
    r = s.get(f"{HOST}/sap/bc/adt/programs/programs/{name.lower()}", params=params, timeout=15)
    if r.status_code == 200:
        ver = re.search(r'adtcore:version="([^"]*)"', r.text)
        status = ver.group(1) if ver else "?"
        if status == "inactive":
            inactive.append(("PROG", name, status))
        else:
            active.append(("PROG", name, status))
    else:
        errors.append(("PROG", name, f"HTTP {r.status_code}"))

print(f"=== ATTIVI: {len(active)} ===")
for typ, name, st in active:
    print(f"  [OK] {typ:6s} {name}")

print(f"\n=== INATTIVI: {len(inactive)} ===")
for typ, name, st in inactive:
    print(f"  [!!] {typ:6s} {name}")

print(f"\n=== NON TROVATI / ERRORI: {len(errors)} ===")
for typ, name, st in errors:
    print(f"  [??] {typ:6s} {name} ({st})")
