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
# Search for ZCOMPANY in repository
r = s.get(host + "/sap/bc/adt/repository/informationsystem/search",
          params={"sap-client": client, "sap-language": "IT",
                  "operation": "quickSearch", "query": "ZCOMPANY*",
                  "maxResults": "20"},
          timeout=15)
print("Search ZCOMPANY*:", r.status_code)
print(r.text[:2000])
