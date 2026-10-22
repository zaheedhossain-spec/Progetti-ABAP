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

# Search for ALL structures in the package
r = s.get(f"{host}/sap/bc/adt/repository/informationsystem/search",
          params={**params, "operation": "quickSearch", "query": "ZAFC_*", "maxResults": "200",
                  "objectType": "TABL"},
          timeout=30)
tabl_names = sorted(set(re.findall(r'adtcore:name="(ZAFC_[^"]*)"', r.text)))
tabl_uris = dict(re.findall(r'adtcore:uri="([^"]*)"[^>]*adtcore:name="(ZAFC_[^"]*)"', r.text))
tabl_uris = {v: k for k, v in tabl_uris.items()}
print(f"=== TABL objects found via search: {len(tabl_names)} ===")
for n in tabl_names:
    uri = tabl_uris.get(n, "?")
    is_struct = "/structures/" in uri
    print(f"  {'STRU' if is_struct else 'TABL':5s} {n:45s} {uri}")

# Check all structures that SHOULD exist from repo
repo_structures = [
    "ZAFC_RANGE_ROW", "ZAFC_JOB_PARAMETER_VALUE",
    "ZAFC_SELECT_OPTION_PROXY", "ZAFC_S_COLLECTION_FILTER",
    "ZAFC_STEP_INFO", "ZAFC_DAEMON_PARAMS",
    "ZAFC_CHAIN_INFO", "ZAFC_SRV_JOB_PARAM",
    "ZAFC_STEP_CONFIG", "ZAFC_EXEC_RESULT",
    "ZAFC_API_ERROR", "ZAFC_STEP_PAIR",
    "ZAFC_TASK_KEY", "ZAFC_SCOPE",
]

print(f"\n=== Structures from repo NOT found via search ===")
for name in repo_structures:
    if name not in tabl_names:
        # Also try structures endpoint directly
        r = s.get(f"{host}/sap/bc/adt/ddic/structures/{name.lower()}", params=params, timeout=15)
        r2 = s.get(f"{host}/sap/bc/adt/ddic/tables/{name.lower()}", params=params, timeout=15)
        print(f"  MISSING  {name:40s} /structures/={r.status_code} /tables/={r2.status_code}")

# Check DEs
print(f"\n=== Data Elements ===")
des_to_check = [
    "ZDE_TIMESTAMP", "ZCOMPANY", "ZDE_TAB_REFERENCE", "ZAFC_JOB_PARAMETER_NAME",
]
for name in des_to_check:
    r = s.get(f"{host}/sap/bc/adt/ddic/dataelements/{name.lower()}", params=params, timeout=15)
    print(f"  {'OK' if r.status_code == 200 else 'MISS':5s} {name}")

# Check TTs
print(f"\n=== Table Types ===")
tts = ["ZAFC_T_RANGE_ROW", "ZAFC_T_JOB_PARAMETER_VALUE", "ZAFC_T_STEP_INFO",
       "ZAFC_TT_STEP_PAIR", "ZAFC_T_SCOPE", "ZAFC_T_STEP_CONFIG"]
for name in tts:
    r = s.get(f"{host}/sap/bc/adt/ddic/tabletypes/{name.lower()}", params=params, timeout=15)
    print(f"  {'OK' if r.status_code == 200 else 'MISS':5s} {name}")

# Now try to READ source of existing structures to see if they have content
print(f"\n=== Source check for existing API structures ===")
for name in ["zafc_api_capabilities", "zafc_api_job", "zafc_api_jobcreate"]:
    r = s.get(f"{host}/sap/bc/adt/ddic/structures/{name}/source/main",
              params=params, headers={"Accept": "text/plain"}, timeout=15)
    print(f"  {name}: HTTP {r.status_code}")
    if r.status_code == 200:
        lines = r.text.strip().split("\n")
        print(f"    {len(lines)} lines")
        for line in lines[:5]:
            print(f"    | {line}")
