import requests, os, urllib3
from dotenv import load_dotenv
urllib3.disable_warnings()
load_dotenv()
host = os.getenv("SAP_HOST")
client = os.getenv("SAP_CLIENT")
user = os.getenv("SAP_USER")
pwd = os.getenv("SAP_PASSWORD")
url = host + "/sap/bc/adt/discovery?sap-client=" + client
r = requests.get(url, auth=(user, pwd), verify=False, timeout=15)
print(r.status_code)
