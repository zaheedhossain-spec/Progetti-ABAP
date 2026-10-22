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


def check_inactive(session):
    print("=== Oggetti inattivi per Z.HOSSAIN ===\n")
    resp = session.get(
        f"{HOST}/sap/bc/adt/activation/inactiveObjects",
        params={"user": "Z.HOSSAIN"},
        timeout=30,
    )
    print(f"HTTP {resp.status_code}")
    if resp.status_code == 200:
        entries = re.findall(
            r'adtcore:name="([^"]*)"[^>]*adtcore:type="([^"]*)"',
            resp.text
        )
        if entries:
            print(f"\nTrovati {len(entries)} oggetti inattivi:\n")
            by_type = {}
            for name, typ in entries:
                by_type.setdefault(typ, []).append(name)
            for typ in sorted(by_type):
                print(f"  {typ}:")
                for name in sorted(by_type[typ]):
                    print(f"    - {name}")
        else:
            uris = re.findall(r'adtcore:uri="([^"]*)"', resp.text)
            names2 = re.findall(r'adtcore:name="([^"]*)"', resp.text)
            if names2:
                print(f"\nOggetti trovati (nomi): {names2}")
            elif uris:
                print(f"\nURI trovati: {uris[:20]}")
            else:
                print("\nNessun oggetto inattivo trovato (o formato inatteso)")
                print(f"Risposta: {resp.text[:2000]}")
    else:
        print(f"Errore: {resp.text[:500]}")


def try_activate_with_details(session, name, obj_type, adt_type, uri):
    resp = session.post(
        f"{HOST}/sap/bc/adt/activation",
        params={"method": "activate", "preauditRequested": "true"},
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
    msgs = re.findall(r'shortText="([^"]*)"', resp.text)
    status = re.findall(r'chkrun:status="([^"]*)"', resp.text)
    inactive = re.findall(r'adtcore:name="([^"]*)"', resp.text)
    return {
        "http": resp.status_code,
        "messages": msgs,
        "status": status,
        "inactive_refs": inactive,
        "raw": resp.text[:1000],
    }


def main():
    session = get_session()
    check_inactive(session)

    print("\n\n=== Test attivazione dettagliata per oggetti chiave ===\n")
    tests = [
        ("ZAFC_TASK", "TABL", "TABL/DT", "/sap/bc/adt/ddic/tables/zafc_task"),
        ("ZAFC_STEP", "TABL", "TABL/DT", "/sap/bc/adt/ddic/tables/zafc_step"),
        ("ZAFC_LOG", "TABL", "TABL/DT", "/sap/bc/adt/ddic/tables/zafc_log"),
        ("ZAFC_CONN", "TABL", "TABL/DT", "/sap/bc/adt/ddic/tables/zafc_conn"),
        ("ZCL_AFC_DB", "CLAS", "CLAS/OC", "/sap/bc/adt/oo/classes/zcl_afc_db"),
        ("ZAFC_DASHBOARD", "PROG", "PROG/P", "/sap/bc/adt/programs/programs/zafc_dashboard"),
    ]

    for name, obj_type, adt_type, uri in tests:
        print(f"--- {name} ({obj_type}) ---")
        result = try_activate_with_details(session, name, obj_type, adt_type, uri)
        print(f"  HTTP: {result['http']}")
        if result['messages']:
            print(f"  Messaggi: {result['messages']}")
        if result['status']:
            print(f"  Status: {result['status']}")
        if result['inactive_refs']:
            print(f"  Inactive refs: {result['inactive_refs'][:10]}")
        if not result['messages'] and not result['inactive_refs']:
            print(f"  Raw: {result['raw'][:300]}")
        print()


if __name__ == "__main__":
    main()
