"""Check activation status of all objects in ZDH_ORCHESTRATORE package."""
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

# Search all object types in the package
for obj_type, label in [("CLAS", "Classi"), ("PROG", "Programmi"), ("TABL", "Tabelle/Strutture"), 
                          ("TTYP", "Table Types"), ("DTEL", "Data Elements"), ("FUGR", "Function Groups"),
                          ("DOMA", "Domini")]:
    r = s.get(f"{HOST}/sap/bc/adt/repository/informationsystem/search",
              params={**params, "operation": "quickSearch", "query": "ZAFC_*", 
                      "maxResults": "100", "objectType": obj_type},
              timeout=30)
    matches = re.findall(r'adtcore:name="([^"]*)"', r.text)
    if matches:
        print(f"\n=== {label} ({obj_type}) — {len(matches)} trovati ===")
        for name in sorted(matches):
            print(f"  {name}")

# Also search ZDH_ prefix
for obj_type, label in [("CLAS", "Classi"), ("PROG", "Programmi"), ("TABL", "Tabelle"), ("DTEL", "DE"), ("TTYP", "TT")]:
    r = s.get(f"{HOST}/sap/bc/adt/repository/informationsystem/search",
              params={**params, "operation": "quickSearch", "query": "ZDH_*", 
                      "maxResults": "100", "objectType": obj_type},
              timeout=30)
    matches = re.findall(r'adtcore:name="([^"]*)"', r.text)
    if matches:
        print(f"\n=== {label} ZDH_ ({obj_type}) — {len(matches)} trovati ===")
        for name in sorted(matches):
            print(f"  {name}")
