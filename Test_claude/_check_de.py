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
for de in ["IM_ABUKRS", "ZCOMPANY"]:
    r = s.get(host + "/sap/bc/adt/ddic/dataelements/" + de.lower(),
              params={"sap-client": client, "sap-language": "IT"}, timeout=15)
    print(f"{de}: HTTP {r.status_code}")
    if r.status_code == 200:
        import re
        desc = re.findall(r'adtcore:description="([^"]*)"', r.text)
        print(f"  Descrizione: {desc[0] if desc else 'N/A'}")
    else:
        print(f"  NON TROVATO")
