import requests
import os
import urllib3
import sys
from dotenv import load_dotenv

urllib3.disable_warnings()
load_dotenv(r"C:\Users\zhossain012\Desktop\Progetti\Test_claude\.env")

HOST = os.getenv("SAP_HOST")
CLIENT = os.getenv("SAP_CLIENT")
USER = os.getenv("SAP_USER")
PWD = os.getenv("SAP_PASSWORD")

TYPE_MAP = {
    "DOMA": ("DOMA/DD", "/sap/bc/adt/ddic/domains/{name}"),
    "DTEL": ("DTEL/DE", "/sap/bc/adt/ddic/dataelements/{name}"),
    "TABL": ("TABL/DT", "/sap/bc/adt/ddic/tables/{name}"),
    "TTYP": ("TTYP/DA", "/sap/bc/adt/ddic/tabletypes/{name}"),
    "ENQU": ("ENQU/DL", "/sap/bc/adt/enqueue/lockobjects/{name}"),
    "MSAG": ("MSAG/N", "/sap/bc/adt/messageclass/{name}"),
    "FUGR": ("FUGR/F", "/sap/bc/adt/functions/groups/{name}"),
    "CLAS": ("CLAS/OC", "/sap/bc/adt/oo/classes/{name}"),
    "PROG": ("PROG/P", "/sap/bc/adt/programs/programs/{name}"),
    "SICF": ("SICF/SB", "/sap/bc/adt/sicf/services/{name}"),
}

DOMAINS = [
    "ZAFC_COMBINED_STATUS", "ZAFC_D_ERROR_TYPE", "ZAFC_D_ID_TRANSAZIONE",
    "ZAFC_D_STATO_LOG", "ZAFC_D_STATO_TEC", "ZAFC_OPERATION_CODE",
    "ZAFC_REQUEST_STATUS_CODES4", "ZAFC_RESULT_TYPE", "ZAFC_STATUS_SOURCE_CODE",
    "ZAFC_STREAM_TYPE", "ZAFC_SUB_OPERATION", "ZAFC_TASK",
    "ZAFC_TASK_ID", "ZAFC_TASK_TYPE", "ZAFC_TECH_FEATURE_CODE_S4",
]

DATA_ELEMENTS = [
    "ZAFC_BTTYPE", "ZAFC_BUSINESS_STATUS", "ZAFC_COMBINED_STATUS",
    "ZAFC_COMBINED_STATUS_APPLOG", "ZAFC_COMBINED_STATUS_BI",
    "ZAFC_COMBINED_STATUS_BS_RESULT", "ZAFC_COMBINED_STATUS_INT_M",
    "ZAFC_COMBINED_STATUS_JOBLOG", "ZAFC_CONTEXT_ODATA", "ZAFC_CREATED_ON",
    "ZAFC_DATA", "ZAFC_DE_ADDITIONAL_PARAM", "ZAFC_DE_ERROR_TYPE",
    "ZAFC_DE_F_STEP_RECYC", "ZAFC_DE_F_UPDATE_IF17_00",
    "ZAFC_DE_F_UPDATE_TIME_CFG", "ZAFC_DE_F_UPDATE_TVARC",
    "ZAFC_DE_FILTER_EXPR", "ZAFC_DE_ID_TRANSAZIONE", "ZAFC_DE_LOG_ID",
    "ZAFC_DE_MESSAGE", "ZAFC_DE_PAPM_01", "ZAFC_DE_PARAMS",
    "ZAFC_DE_PERIODO", "ZAFC_DE_PRECGRP", "ZAFC_DE_SCRIPT_SQL",
    "ZAFC_DE_STATO_LOG", "ZAFC_DE_STATO_TEC", "ZAFC_DE_STEPID",
    "ZAFC_DE_STEP_1_M", "ZAFC_DE_STEP_3_M", "ZAFC_DE_STEP_6_M",
    "ZAFC_DE_STEP_12_M", "ZAFC_DE_STEP_ER_TYPE", "ZAFC_DE_STEP_GEN",
    "ZAFC_DE_STEP_NAME", "ZAFC_DE_STEP_PARAL_LV", "ZAFC_DE_STEP_POST_CHECK",
    "ZAFC_DE_STEP_PRE_CHECK", "ZAFC_DE_STEP_STATUS_MODE",
    "ZAFC_DE_STEP_TIMEOUT", "ZAFC_DE_STEP_TYPE", "ZAFC_DE_SYSTEM",
    "ZAFC_DE_TASKID", "ZAFC_JOB_PARAMETER_NAME", "ZAFC_MIME_TYP",
    "ZAFC_OPERATION_CODE", "ZAFC_ORA", "ZAFC_ORGANIZATIONAL_ID",
    "ZAFC_PROGRAM", "ZAFC_REQUEST_STATUS_CODES4", "ZAFC_RESULT_TYPE",
    "ZAFC_STATUS_SOURCE_CODE", "ZAFC_STREAM_TYPE", "ZAFC_SUB_OPERATION",
    "ZAFC_TASK_ID", "ZAFC_TASK_TYPE", "ZAFC_TASKC",
    "ZAFC_TECH_FEATURE_CODE_S4", "ZAFC_URL", "ZAFC_UUID",
]

TABLES = [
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

TABLE_TYPES = [
    "ZAFC_LOG_T", "ZAFC_PREDECESSOR_T", "ZAFC_STEP_CUST_T",
    "ZAFC_STEP_T", "ZAFC_TASK_T", "ZAFC_T_FIELDNAME",
    "ZAFC_T_JOB_PARAMETER_VALUE", "ZAFC_T_MESSAGE",
    "ZAFC_T_OBJ_STREAM_FILTER", "ZAFC_T_RANGE_ROW",
    "ZAFC_T_REPORT_JOB_TEMPLATE", "ZAFC_T_SELECT_OPTION_PROXY",
    "ZAFC_T_TASK_WITH_PARAMETERS", "ZAFC_T_TASKLIST_KEY",
    "ZAFC_T_TECH_FEATURE_S4", "ZAFC_T_USERID_OR_EMAIL", "ZAFC_T_UUID",
]

LOCK_OBJECTS = [
    "EZAFC_CONN_S", "EZAFC_LENTITYS", "EZAFC_PREDECESSORS", "EZAFC_STEP_CUSTS",
]

FUNCTION_GROUPS = [
    "ZAFC_CONN", "ZAFC_LENTITY", "ZAFC_POSTACTIVITIES",
    "ZAFC_PREACTIVITIES", "ZAFC_PREDECESSOR", "ZAFC_QUERY",
    "ZAFC_QUERY_DEF", "ZAFC_QUERY_MAP", "ZAFC_SRV_JOBDEF",
    "ZAFC_SRV_PARAM", "ZAFC_STEP_CUST", "ZAFC_UTILS",
]

CLASSES = [
    "ZCL_AFC_DB", "ZCL_AFC_NOTIFICATION", "ZCL_AFC_QUERY",
    "ZCL_AFC_REST_API_HANDLER", "ZCL_AFC_STEP", "ZCL_AFC_STEP_EXECUTOR",
    "ZCL_AFC_TASK_CHECKER", "ZCL_AFC_TASK_RUNNER",
]

PROGRAMS = [
    "ZAFC2PAPMRUN", "ZAFC_DASHBOARD", "ZAFC_INSERT_TASK",
    "ZAFC_PAR", "ZAFC_TASK_CHECKER", "ZAFC_TASK_RUNNER",
]

MESSAGE_CLASSES = ["ZAFC_MSG"]


def get_session():
    s = requests.Session()
    s.auth = (USER, PWD)
    s.verify = False
    s.params = {"sap-client": CLIENT, "sap-language": "IT"}
    r = s.get(f"{HOST}/sap/bc/adt/discovery", timeout=15)
    r.raise_for_status()
    token = r.headers.get("x-csrf-token")
    if token:
        s.headers["x-csrf-token"] = token
    else:
        r2 = s.get(f"{HOST}/sap/bc/adt/discovery",
                    headers={"x-csrf-token": "Fetch"}, timeout=15)
        s.headers["x-csrf-token"] = r2.headers.get("x-csrf-token", "")
    return s


def activate_batch(session, obj_type, names):
    info = TYPE_MAP.get(obj_type)
    if not info:
        return {n: f"SKIP - tipo {obj_type} non mappato" for n in names}

    adt_type, uri_tmpl = info
    results = {}

    for name in names:
        uri = uri_tmpl.format(name=name.lower())
        xml = (
            '<?xml version="1.0" encoding="UTF-8"?>'
            '<adtcore:objectReferences xmlns:adtcore="http://www.sap.com/adt/core">'
            f'<adtcore:objectReference adtcore:uri="{uri}" '
            f'adtcore:name="{name}" adtcore:type="{adt_type}"/>'
            '</adtcore:objectReferences>'
        )
        try:
            resp = session.post(
                f"{HOST}/sap/bc/adt/activation",
                params={"method": "activate", "preauditRequested": "true"},
                headers={"Content-Type": "application/xml"},
                data=xml.encode("utf-8"),
                timeout=60,
            )
            if resp.status_code == 200:
                txt = resp.text
                if "inactive" in txt.lower() or "error" in txt.lower():
                    results[name] = f"WARNING - {extract_messages(txt)}"
                else:
                    results[name] = "OK"
            else:
                results[name] = f"HTTP {resp.status_code} - {resp.text[:200]}"
        except Exception as e:
            results[name] = f"ERROR - {e}"

    return results


def extract_messages(xml_text):
    import re
    msgs = re.findall(r'shortText="([^"]*)"', xml_text)
    if msgs:
        return " | ".join(msgs)
    if len(xml_text) > 300:
        return xml_text[:300] + "..."
    return xml_text


def main():
    log_path = r"C:\Users\zhossain012\Desktop\Progetti\Intesa\Intesa_orchestratore\activation_log.md"
    session = get_session()
    print("Sessione ADT aperta.")

    phases = [
        ("DOMA", "Domini", DOMAINS),
        ("DTEL", "Data Elements", DATA_ELEMENTS),
        ("TABL", "Tabelle/Strutture", TABLES),
        ("TTYP", "Table Types", TABLE_TYPES),
        ("ENQU", "Lock Objects", LOCK_OBJECTS),
        ("MSAG", "Message Classes", MESSAGE_CLASSES),
        ("FUGR", "Function Groups", FUNCTION_GROUPS),
        ("CLAS", "Classi", CLASSES),
        ("PROG", "Programmi", PROGRAMS),
    ]

    all_results = []

    for obj_type, label, names in phases:
        print(f"\n--- Attivazione {label} ({len(names)}) ---")
        results = activate_batch(session, obj_type, names)
        ok = sum(1 for v in results.values() if v == "OK")
        fail = len(results) - ok
        print(f"  OK: {ok} | Errori: {fail}")

        section = f"\n### {label} ({obj_type}) — {ok}/{len(results)} attivati\n\n"
        section += "| Oggetto | Risultato |\n|---------|----------|\n"
        for name, status in results.items():
            icon = "v" if status == "OK" else "x"
            section += f"| {name} | {icon} {status} |\n"
        all_results.append(section)

        for name, status in results.items():
            if status != "OK":
                print(f"  FAIL: {name} -> {status[:100]}")

    with open(log_path, "a", encoding="utf-8") as f:
        for section in all_results:
            f.write(section)
        f.write("\n---\n*Generato automaticamente da activate_all.py*\n")

    print(f"\nLog salvato in: {log_path}")


if __name__ == "__main__":
    main()
