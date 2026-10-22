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

des = [
    "ZAFC_DE_DESCRIPTION", "ZAFC_DE_LONGDESCRIPTION", "ZAFC_DE_VENDORNAME",
    "ZAFC_DE_VENDORSYSTEM", "ZAFC_DE_SUPPORTSSTARTDATETIME",
    "ZAFC_DE_SUPPORTSTESTRUN", "ZAFC_DE_SUPPORTSERRORONLYRUN",
    "ZAFC_DE_NAME", "ZAFC_DE_TYPE", "ZAFC_DE_DATATYPE",
    "ZAFC_DE_MAPPINGTYPE", "ZAFC_DE_VALUE", "ZAFC_DE_ENUMVALUES",
    "ZAFC_DE_REQUIRED",
]

for de in des:
    r = s.get(host + "/sap/bc/adt/ddic/dataelements/" + de.lower(),
              params={"sap-client": client, "sap-language": "IT"}, timeout=15)
    if r.status_code == 200:
        desc = re.findall(r'adtcore:description="([^"]*)"', r.text)
        print(f"  OK     {de:45s} {desc[0] if desc else ''}")
    else:
        print(f"  MISS   {de}")
