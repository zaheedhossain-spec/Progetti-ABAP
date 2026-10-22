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

# Sub-deps of ZAFC_SELECT_OPTION_PROXY
checks = [
    ("STRU", "ZAFC_S_ORG_CONTEXT", "/sap/bc/adt/ddic/structures/zafc_s_org_context"),
    ("DE", "ZAFC_UUID", "/sap/bc/adt/ddic/dataelements/zafc_uuid"),
    # Sub-deps of ZAFC_S_COLLECTION_FILTER
    ("TT", "ZAFC_T_FIELDNAME", "/sap/bc/adt/ddic/tabletypes/zafc_t_fieldname"),
    ("STRU", "ZAFC_PAGING_PROPERTIES", "/sap/bc/adt/ddic/structures/zafc_paging_properties"),
    ("TT", "ABAP_SORTORDER_TAB", "/sap/bc/adt/ddic/tabletypes/abap_sortorder_tab"),
    ("DE", "TIMESTAMPL", "/sap/bc/adt/ddic/dataelements/timestampl"),
    ("DE", "BOOLE_D", "/sap/bc/adt/ddic/dataelements/boole_d"),
    # Sub-deps of ZAFC_RANGE_ROW
    ("DE", "TVARV_SIGN", "/sap/bc/adt/ddic/dataelements/tvarv_sign"),
    ("DE", "TVARV_OPTI", "/sap/bc/adt/ddic/dataelements/tvarv_opti"),
    ("DE", "RVARI_VAL_255", "/sap/bc/adt/ddic/dataelements/rvari_val_255"),
    ("DE", "RSSCR_KIND", "/sap/bc/adt/ddic/dataelements/rsscr_kind"),
]

for typ, name, uri in checks:
    r = s.get(f"{host}{uri}", params=params, timeout=15)
    status = "OK" if r.status_code == 200 else "MISS"
    print(f"  {status:5s} {typ:5s} {name}")
