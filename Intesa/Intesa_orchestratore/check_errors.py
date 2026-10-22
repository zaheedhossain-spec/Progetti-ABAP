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
    r = s.get(f"{HOST}/sap/bc/adt/discovery",
              headers={"x-csrf-token": "Fetch"}, timeout=15)
    r.raise_for_status()
    s.headers["x-csrf-token"] = r.headers.get("x-csrf-token", "")
    return s


def activate_and_report(session, name, adt_type, uri):
    resp = session.post(
        f"{HOST}/sap/bc/adt/activation",
        params={"method": "activate", "preauditRequested": "false"},
        headers={"Content-Type": "application/xml"},
        data=(
            '<?xml version="1.0" encoding="UTF-8"?>'
            '<adtcore:objectReferences xmlns:adtcore="http://www.sap.com/adt/core">'
            f'<adtcore:objectReference adtcore:uri="{uri}" '
            f'adtcore:name="{name}" adtcore:type="{adt_type}"/>'
            '</adtcore:objectReferences>'
        ).encode("utf-8"),
        timeout=60,
    )

    txt = resp.text
    msgs = re.findall(r'<shortText>(.*?)</shortText>', txt, re.DOTALL)
    txts = re.findall(r'<txt>(.*?)</txt>', txt)
    types = re.findall(r'type="([EWI])"', txt)

    print(f"\n=== {name} ({adt_type}) ===")
    print(f"HTTP: {resp.status_code}")

    if txts:
        for i, t in enumerate(txts):
            typ = types[i] if i < len(types) else "?"
            print(f"  [{typ}] {t}")
    elif msgs:
        for m in msgs:
            print(f"  MSG: {m.strip()}")
    else:
        activated = "activationExecuted=\"true\"" in txt
        print(f"  Attivato: {activated}")
        if not activated:
            print(f"  Raw: {txt[:500]}")


def main():
    session = get_session()

    all_tables = [
        "ZAFC_CONN", "ZAFC_D_COMBLOB", "ZAFC_DASHBOARD",
        "ZAFC_JOB_PARAMETER_VALUE", "ZAFC_LENTITY", "ZAFC_LOG",
        "ZAFC_PAGING_PROPERTIES", "ZAFC_PAPM_RUN", "ZAFC_PREDECESSOR",
        "ZAFC_PROXY_COMM_IN", "ZAFC_QUERY", "ZAFC_RANGE_ROW",
        "ZAFC_REQ_MASTER_DATA_FLAGS", "ZAFC_REQ_TASKSET_FLAGS",
        "ZAFC_SELECT_OPTION_PROXY", "ZAFC_STEP", "ZAFC_STEP_CUST",
        "ZAFC_S_COLLECTION_FILTER", "ZAFC_S_MESSAGE", "ZAFC_S_OBJ_STREAM_FILTER",
        "ZAFC_S_ORG_CONTEXT", "ZAFC_S_REPORT_JOB_TEMPLATE",
        "ZAFC_S_STATUS_DETAILS", "ZAFC_S_SYSTEM_ADMIN_DATA",
        "ZAFC_S_TASKLIST_KEY", "ZAFC_S_TECH_FEATURE_S4",
        "ZAFC_S_TECH_MESSAGE", "ZAFC_S_TECH_MESSAGE_HDR",
        "ZAFC_S_TECH_MESSAGE_MSG", "ZAFC_S_USERID_OR_EMAIL",
        "ZAFC_TASK", "ZAFC_TASK_EXEC_S", "ZAFC_TASK_WITH_PARAMETERS",
        "ZAFC_TASK_WITHOUT_PARAMETERS", "ZAFC_TASK_WITHOUT_PARAMETERS_N",
    ]

    print("========== TABELLE ==========")
    for t in all_tables:
        activate_and_report(session, t, "TABL/DT",
                          f"/sap/bc/adt/ddic/tables/{t.lower()}")

    print("\n\n========== CLASSI ==========")
    classes = [
        "ZCL_AFC_DB", "ZCL_AFC_NOTIFICATION", "ZCL_AFC_QUERY",
        "ZCL_AFC_REST_API_HANDLER", "ZCL_AFC_STEP", "ZCL_AFC_STEP_EXECUTOR",
        "ZCL_AFC_TASK_CHECKER", "ZCL_AFC_TASK_RUNNER",
    ]
    for c in classes:
        activate_and_report(session, c, "CLAS/OC",
                          f"/sap/bc/adt/oo/classes/{c.lower()}")

    print("\n\n========== PROGRAMMI ==========")
    programs = [
        "ZAFC2PAPMRUN", "ZAFC_DASHBOARD", "ZAFC_INSERT_TASK",
        "ZAFC_PAR", "ZAFC_TASK_CHECKER", "ZAFC_TASK_RUNNER",
    ]
    for p in programs:
        activate_and_report(session, p, "PROG/P",
                          f"/sap/bc/adt/programs/programs/{p.lower()}")

    print("\n\n========== FUNCTION GROUPS ==========")
    fugrs = [
        "ZAFC_CONN", "ZAFC_LENTITY", "ZAFC_POSTACTIVITIES",
        "ZAFC_PREACTIVITIES", "ZAFC_PREDECESSOR", "ZAFC_QUERY",
        "ZAFC_QUERY_DEF", "ZAFC_QUERY_MAP", "ZAFC_SRV_JOBDEF",
        "ZAFC_SRV_PARAM", "ZAFC_STEP_CUST", "ZAFC_UTILS",
    ]
    for f in fugrs:
        activate_and_report(session, f, "FUGR/F",
                          f"/sap/bc/adt/functions/groups/{f.lower()}")


if __name__ == "__main__":
    main()
