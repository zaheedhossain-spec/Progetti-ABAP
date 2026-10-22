import requests
import os
import urllib3
import re
from dotenv import load_dotenv

urllib3.disable_warnings()
load_dotenv(r"C:\Users\zhossain012\Desktop\Progetti\Test_claude\.env")

HOST = os.getenv("SAP_HOST")
CLIENT = os.getenv("SAP_CLIENT")
USER = os.getenv("SAP_USER")
PWD = os.getenv("SAP_PASSWORD")

FUNCTION_GROUPS = [
    "ZAFC_CONN", "ZAFC_LENTITY", "ZAFC_POSTACTIVITIES",
    "ZAFC_PREACTIVITIES", "ZAFC_PREDECESSOR", "ZAFC_QUERY",
    "ZAFC_QUERY_DEF", "ZAFC_QUERY_MAP", "ZAFC_SRV_JOBDEF",
    "ZAFC_SRV_PARAM", "ZAFC_STEP_CUST", "ZAFC_UTILS",
]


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


def activate_fugr(session, name):
    uri = f"/sap/bc/adt/functions/groups/{name.lower()}"
    xml = (
        '<?xml version="1.0" encoding="UTF-8"?>'
        '<adtcore:objectReferences xmlns:adtcore="http://www.sap.com/adt/core">'
        f'<adtcore:objectReference adtcore:uri="{uri}" '
        f'adtcore:name="{name}" adtcore:type="FUGR/F"/>'
        '</adtcore:objectReferences>'
    )

    resp = session.post(
        f"{HOST}/sap/bc/adt/activation",
        params={"method": "activate", "preauditRequested": "false"},
        headers={"Content-Type": "application/xml"},
        data=xml.encode("utf-8"),
        timeout=120,
    )

    txt = resp.text
    status_code = resp.status_code

    if status_code == 200 and "error" not in txt.lower() and "inactive" not in txt.lower():
        return "OK"

    msgs = re.findall(r'shortText="([^"]*)"', txt)
    if msgs:
        return f"HTTP {status_code} - {' | '.join(msgs)}"

    chk = re.findall(r'chkrun:status="([^"]*)"', txt)
    if chk:
        return f"HTTP {status_code} - status: {chk[0]} | {txt[:300]}"

    return f"HTTP {status_code} - {txt[:500]}"


def main():
    session = get_session()
    print("Sessione ADT aperta.\n")

    results = {}
    for fg in FUNCTION_GROUPS:
        print(f"Attivando {fg}...", end=" ")
        result = activate_fugr(session, fg)
        results[fg] = result
        print(result)

    ok = sum(1 for v in results.values() if v == "OK")
    print(f"\n--- Risultato: {ok}/{len(results)} Function Group attivati ---")

    log_path = r"C:\Users\zhossain012\Desktop\Progetti\Intesa\Intesa_orchestratore\activation_log.md"
    with open(log_path, "a", encoding="utf-8") as f:
        f.write(f"\n### Function Groups — RETRY con preauditRequested=false — {ok}/{len(results)}\n\n")
        f.write("| Oggetto | Risultato |\n|---------|----------|\n")
        for name, status in results.items():
            icon = "v" if status == "OK" else "x"
            f.write(f"| {name} | {icon} {status} |\n")

    for name, status in results.items():
        if status != "OK":
            print(f"\nDettaglio errore {name}: {status}")


if __name__ == "__main__":
    main()
