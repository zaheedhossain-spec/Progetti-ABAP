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

# Get full search results with URIs
r = s.get(f"{host}/sap/bc/adt/repository/informationsystem/search",
          params={**params, "operation": "quickSearch", "query": "ZAFC_API*", "maxResults": "50",
                  "objectType": "TABL"},
          timeout=30)
print("Search response:")
# Find all objectReference entries
refs = re.findall(r'<objectReference[^>]*adtcore:uri="([^"]*)"[^>]*adtcore:name="([^"]*)"[^>]*/>', r.text)
if not refs:
    refs = re.findall(r'adtcore:uri="([^"]*)"[^>]*adtcore:name="([^"]*)"', r.text)
for uri, name in refs:
    print(f"  {name:40s} -> {uri}")
    # Try GET on the actual URI
    r2 = s.get(f"{host}{uri}", params=params, timeout=15)
    print(f"    GET: HTTP {r2.status_code}")

# Also try with structures endpoint
print("\n--- Try /structures/ endpoint ---")
for name in ["zafc_api_capabilities", "zafc_range_row"]:
    r = s.get(f"{host}/sap/bc/adt/ddic/structures/{name}", params=params, timeout=15)
    print(f"  /structures/{name}: HTTP {r.status_code}")
