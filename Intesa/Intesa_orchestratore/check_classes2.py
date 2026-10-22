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

# Search classes from src new folder names
import glob
src = r"C:\Users\zhossain012\Desktop\Progetti\Intesa\Intesa_orchestratore\src new"
class_files = glob.glob(os.path.join(src, "*.clas.abap"))
class_names = sorted(set(os.path.basename(f).split(".")[0].upper() for f in class_files))
print(f"Classi nel src new: {len(class_names)}")

for name in class_names:
    r2 = s.get(f"{HOST}/sap/bc/adt/oo/classes/{name.lower()}", params=params, timeout=15)
    if r2.status_code == 200:
        ver = re.search(r'adtcore:version="([^"]*)"', r2.text)
        status = ver.group(1) if ver else "?"
        flag = "[OK]" if status == "active" else "[!!]"
        print(f"  {flag} {name} — {status}")
    else:
        print(f"  [??] {name} — HTTP {r2.status_code}")
