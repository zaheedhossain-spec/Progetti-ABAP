import requests
import os
import re
import urllib3
from dotenv import load_dotenv

urllib3.disable_warnings()
load_dotenv(r"C:\Users\zhossain012\Desktop\Progetti\Test_claude\.env")

HOST = os.getenv("SAP_HOST")
CLIENT = os.getenv("SAP_CLIENT")
USER = os.getenv("SAP_USER")
PWD = os.getenv("SAP_PASSWORD")


def get_session():
    s = requests.Session()
    s.auth = (USER, PWD)
    s.verify = False
    s.params = {"sap-client": CLIENT, "sap-language": "IT"}
    return s


def check_de(session, name):
    r = session.get(f"{HOST}/sap/bc/adt/ddic/dataelements/{name.lower()}", timeout=15)
    return r.status_code == 200


def get_table_fields_from_xml(table_name):
    import xml.etree.ElementTree as ET
    path = rf"C:\Users\zhossain012\Desktop\Progetti\Intesa\Intesa_orchestratore\ZDH_ORCHESTRATORE\src\{table_name.lower()}.tabl.xml"
    try:
        tree = ET.parse(path)
        root = tree.getroot()
        ns = {"asx": "http://www.sap.com/abapxml"}
        fields = []
        for dd03p in root.findall(".//DD03P", ns):
            fname = dd03p.findtext("FIELDNAME", "", ns)
            rollname = dd03p.findtext("ROLLNAME", "", ns)
            if rollname:
                fields.append((fname, rollname))
        return fields
    except Exception as e:
        return [("ERROR", str(e))]


def main():
    session = get_session()

    problem_tables = [
        "ZAFC_TASK", "ZAFC_DASHBOARD", "ZAFC_LENTITY", "ZAFC_PAPM_RUN",
    ]

    missing_des = set()

    for tbl in problem_tables:
        print(f"\n=== {tbl} ===")
        fields = get_table_fields_from_xml(tbl)
        for fname, rollname in fields:
            exists = check_de(session, rollname)
            status = "OK" if exists else "MANCANTE"
            if not exists:
                missing_des.add(rollname)
            print(f"  {fname:25s} -> {rollname:35s} [{status}]")

    extra_types = ["ZDE_TIMESTAMP", "/NXI/P1_DTE_ENV_ID", "ZCOMPANY"]
    print("\n=== Tipi/DE extra referenziati nei programmi ===")
    for t in extra_types:
        exists = check_de(session, t)
        status = "OK" if exists else "MANCANTE"
        if not exists:
            missing_des.add(t)
        print(f"  {t:35s} [{status}]")

    structures = [
        "ZAFC_D_COMBLOB", "ZAFC_JOB_PARAMETER_VALUE", "ZAFC_PAGING_PROPERTIES",
        "ZAFC_PROXY_COMM_IN", "ZAFC_QUERY", "ZAFC_RANGE_ROW",
        "ZAFC_REQ_MASTER_DATA_FLAGS", "ZAFC_REQ_TASKSET_FLAGS",
        "ZAFC_SELECT_OPTION_PROXY", "ZAFC_S_COLLECTION_FILTER",
        "ZAFC_S_MESSAGE", "ZAFC_S_OBJ_STREAM_FILTER", "ZAFC_S_ORG_CONTEXT",
        "ZAFC_S_REPORT_JOB_TEMPLATE", "ZAFC_S_STATUS_DETAILS",
        "ZAFC_S_SYSTEM_ADMIN_DATA", "ZAFC_S_TASKLIST_KEY",
        "ZAFC_S_TECH_FEATURE_S4", "ZAFC_S_TECH_MESSAGE",
        "ZAFC_S_TECH_MESSAGE_HDR", "ZAFC_S_TECH_MESSAGE_MSG",
        "ZAFC_S_USERID_OR_EMAIL", "ZAFC_TASK_EXEC_S",
        "ZAFC_TASK_WITH_PARAMETERS", "ZAFC_TASK_WITHOUT_PARAMETERS",
        "ZAFC_TASK_WITHOUT_PARAMETERS_N",
    ]

    print(f"\n=== Check strutture via ADT (GET tabella) ===")
    for s_name in structures:
        r = session.get(f"{HOST}/sap/bc/adt/ddic/tables/{s_name.lower()}", timeout=15)
        status = "ESISTE" if r.status_code == 200 else f"HTTP {r.status_code}"
        print(f"  {s_name:40s} [{status}]")

    print(f"\n\n=== RIEPILOGO DATA ELEMENTS MANCANTI ({len(missing_des)}) ===")
    for de in sorted(missing_des):
        print(f"  - {de}")


if __name__ == "__main__":
    main()
