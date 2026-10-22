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

structures = [
    "ZAFC_RANGE_ROW",
    "ZAFC_JOB_PARAMETER_VALUE",
    "ZAFC_SELECT_OPTION_PROXY",
    "ZAFC_S_COLLECTION_FILTER",
    "ZAFC_API_CAPABILITIES",
    "ZAFC_API_JOBDEFINITION",
    "ZAFC_API_JOBPARAMETERDEFINE",
    "ZAFC_API_JOB",
    "ZAFC_API_JOBCREATE",
    "ZAFC_STEP_INFO",
    "ZAFC_DAEMON_PARAMS",
    "ZAFC_CHAIN_INFO",
    "ZAFC_SRV_JOB_PARAM",
    "ZAFC_STEP_CONFIG",
    "ZAFC_EXEC_RESULT",
    "ZAFC_API_ERROR",
    "ZAFC_STEP_PAIR",
    "ZAFC_TASK_KEY",
    "ZAFC_SCOPE",
]

data_elements = [
    "ZAFC_JOB_PARAMETER_NAME",
    "ZDE_TIMESTAMP",
    "ZCOMPANY",
    "ZDE_TAB_REFERENCE",
]

table_types = [
    "ZAFC_T_RANGE_ROW",
    "ZAFC_T_JOB_PARAMETER_VALUE",
    "ZAFC_T_STEP_INFO",
    "ZAFC_TT_STEP_PAIR",
    "ZAFC_T_SCOPE",
]

print("=== DATA ELEMENTS ===")
for name in data_elements:
    r = s.get(f"{host}/sap/bc/adt/ddic/dataelements/{name.lower()}", params=params, timeout=15)
    print(f"  {'OK' if r.status_code == 200 else 'MISS':5s} {name}")

print("\n=== STRUCTURES ===")
for name in structures:
    r = s.get(f"{host}/sap/bc/adt/ddic/tables/{name.lower()}", params=params, timeout=15)
    print(f"  {'OK' if r.status_code == 200 else 'MISS':5s} {name}")

print("\n=== TABLE TYPES ===")
for name in table_types:
    r = s.get(f"{host}/sap/bc/adt/ddic/tabletypes/{name.lower()}", params=params, timeout=15)
    print(f"  {'OK' if r.status_code == 200 else 'MISS':5s} {name}")

# Also search for objects in the package
print("\n=== SEARCH ZAFC_* in package ===")
r = s.get(f"{host}/sap/bc/adt/repository/informationsystem/search",
          params={**params, "operation": "quickSearch", "query": "ZAFC_*", "maxResults": "200",
                  "objectType": "TABL"},
          timeout=30)
count = len(re.findall(r'adtcore:name="ZAFC_', r.text))
print(f"  Found {count} TABL objects matching ZAFC_*")
names = re.findall(r'adtcore:name="(ZAFC_[^"]*)"', r.text)
for n in sorted(set(names)):
    print(f"    {n}")
