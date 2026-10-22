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

checks = [
    ("DE", "ZAFC_JOB_PARAMETER_NAME", "/sap/bc/adt/ddic/dataelements/zafc_job_parameter_name"),
    ("DE", "RSSCR_KIND", "/sap/bc/adt/ddic/dataelements/rsscr_kind"),
    ("TT", "ZAFC_T_RANGE_ROW", "/sap/bc/adt/ddic/tabletypes/zafc_t_range_row"),
    ("TABL", "ZAFC_JOB_PARAMETER_VALUE", "/sap/bc/adt/ddic/tables/zafc_job_parameter_value"),
    ("TT", "ZAFC_T_JOB_PARAMETER_VALUE", "/sap/bc/adt/ddic/tabletypes/zafc_t_job_parameter_value"),
    ("TABL", "ZAFC_API_JOBCREATE", "/sap/bc/adt/ddic/tables/zafc_api_jobcreate"),
    ("TABL", "ZAFC_SELECT_OPTION_PROXY", "/sap/bc/adt/ddic/tables/zafc_select_option_proxy"),
    ("TABL", "ZAFC_S_COLLECTION_FILTER", "/sap/bc/adt/ddic/tables/zafc_s_collection_filter"),
    ("DE", "ZDESCR_STAT_TECN", "/sap/bc/adt/ddic/dataelements/zdescr_stat_tecn"),
    ("DE", "ZDESCR_STAT_LOG", "/sap/bc/adt/ddic/dataelements/zdescr_stat_log"),
]

for typ, name, uri in checks:
    r = s.get(host + uri, params={"sap-client": client, "sap-language": "IT"}, timeout=15)
    desc = ""
    if r.status_code == 200:
        d = re.findall(r'adtcore:description="([^"]*)"', r.text)
        desc = d[0] if d else ""
    status = "OK" if r.status_code == 200 else "MISSING"
    print(f"  {status:8s} {typ:5s} {name:40s} {desc}")
