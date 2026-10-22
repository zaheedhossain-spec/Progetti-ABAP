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
params = {"sap-client": client, "sap-language": "IT"}

r = s.get(f"{host}/sap/bc/adt/ddic/tabletypes/zafc_api_tt_jobparameter",
          params=params, timeout=15)
print(f"Full metadata XML:\n{r.text}\n")
