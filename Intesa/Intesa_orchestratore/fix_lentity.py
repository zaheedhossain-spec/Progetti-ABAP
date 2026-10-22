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
TR = "S4DK902083"


def get_session():
    s = requests.Session()
    s.auth = (USER, PWD)
    s.verify = False
    s.params = {"sap-client": CLIENT, "sap-language": "IT"}
    r = s.get(f"{HOST}/sap/bc/adt/discovery",
              headers={"x-csrf-token": "Fetch"}, timeout=15)
    r.raise_for_status()
    s.headers["x-csrf-token"] = r.headers.get("x-csrf-token", "")
    s.headers["X-sap-adt-sessiontype"] = "stateful"
    return s


def create_dtel_zcompany(session):
    print("=== Creazione ZCOMPANY (Data Element) ===")
    check = session.get(f"{HOST}/sap/bc/adt/ddic/dataelements/zcompany", timeout=15)
    if check.status_code == 200:
        print("ZCOMPANY esiste gia!")
        return True

    xml = """<?xml version="1.0" encoding="utf-8"?>
<blue:blueSource xmlns:blue="http://www.sap.com/wbobj/blue"
                 xmlns:adtcore="http://www.sap.com/adt/core"
                 adtcore:type="DTEL/DE"
                 adtcore:name="ZCOMPANY"
                 adtcore:description="Company"
                 adtcore:language="IT"
                 adtcore:masterLanguage="IT"
                 adtcore:masterSystem=""
                 adtcore:responsible="Z.HOSSAIN">
</blue:blueSource>"""

    resp = session.post(
        f"{HOST}/sap/bc/adt/ddic/dataelements",
        params={"corrNr": TR},
        headers={
            "Content-Type": "application/vnd.sap.adt.dataelements.v2+xml",
            "x-transport": TR,
        },
        data=xml.encode("utf-8"),
        timeout=30,
    )
    print(f"POST create DTEL: HTTP {resp.status_code}")
    if resp.status_code in (200, 201):
        print("ZCOMPANY creato. Ora imposto dominio BUKRS...")
        return set_dtel_domain(session)
    else:
        print(f"Errore: {resp.text[:500]}")
        return False


def set_dtel_domain(session):
    resp = session.get(f"{HOST}/sap/bc/adt/ddic/dataelements/zcompany", timeout=15)
    if resp.status_code != 200:
        print(f"GET ZCOMPANY fallito: {resp.status_code}")
        return False

    source = resp.text
    print(f"GET ZCOMPANY OK, lunghezza: {len(source)}")
    etag = resp.headers.get("ETag", "")

    lock_resp = session.post(
        f"{HOST}/sap/bc/adt/ddic/dataelements/zcompany",
        params={"_action": "LOCK", "accessMode": "MODIFY", "corrNr": TR},
        headers={"x-transport": TR},
        timeout=15,
    )
    print(f"LOCK: HTTP {lock_resp.status_code}")
    if lock_resp.status_code != 200:
        print(f"Lock fallito: {lock_resp.text[:300]}")
        return False

    lock_handle = ""
    lh_match = re.search(r'<LOCK_HANDLE>(.*?)</LOCK_HANDLE>', lock_resp.text)
    if lh_match:
        lock_handle = lh_match.group(1)
    print(f"lockHandle: {lock_handle}")

    if "domainName" in source:
        source = re.sub(r'domainName="[^"]*"', 'domainName="BUKRS"', source)
    print("Source aggiornato con dominio BUKRS")

    put_resp = session.put(
        f"{HOST}/sap/bc/adt/ddic/dataelements/zcompany",
        params={"lockHandle": lock_handle, "corrNr": TR},
        headers={
            "Content-Type": resp.headers.get("Content-Type", "application/vnd.sap.adt.dataelements.v2+xml"),
            "If-Match": etag,
            "x-transport": TR,
        },
        data=source.encode("utf-8"),
        timeout=30,
    )
    print(f"PUT: HTTP {put_resp.status_code}")
    if put_resp.status_code not in (200, 204):
        print(f"Put fallito: {put_resp.text[:500]}")

    unlock_resp = session.post(
        f"{HOST}/sap/bc/adt/ddic/dataelements/zcompany",
        params={"_action": "UNLOCK"},
        timeout=15,
    )
    print(f"UNLOCK: HTTP {unlock_resp.status_code}")

    activate_resp = session.post(
        f"{HOST}/sap/bc/adt/activation",
        params={"method": "activate", "preauditRequested": "false"},
        headers={"Content-Type": "application/xml"},
        data=('<?xml version="1.0" encoding="UTF-8"?>'
              '<adtcore:objectReferences xmlns:adtcore="http://www.sap.com/adt/core">'
              '<adtcore:objectReference adtcore:uri="/sap/bc/adt/ddic/dataelements/zcompany" '
              'adtcore:name="ZCOMPANY" adtcore:type="DTEL/DE"/>'
              '</adtcore:objectReferences>').encode("utf-8"),
        timeout=30,
    )
    print(f"ACTIVATE: HTTP {activate_resp.status_code}")
    return True


def fix_table_lentity(session):
    print("\n=== Fix ZAFC_LENTITY ===")

    resp = session.get(f"{HOST}/sap/bc/adt/ddic/tables/zafc_lentity",
                       headers={"Accept": "application/vnd.sap.adt.tables.v2+xml"},
                       timeout=15)
    if resp.status_code != 200:
        print(f"GET tabella fallito: {resp.status_code}")
        return False

    source = resp.text
    etag = resp.headers.get("ETag", "")
    content_type = resp.headers.get("Content-Type", "application/vnd.sap.adt.tables.v2+xml")
    print(f"GET ZAFC_LENTITY OK (len={len(source)})")

    lock_resp = session.post(
        f"{HOST}/sap/bc/adt/ddic/tables/zafc_lentity",
        params={"_action": "LOCK", "accessMode": "MODIFY", "corrNr": TR},
        headers={"x-transport": TR},
        timeout=15,
    )
    print(f"LOCK: HTTP {lock_resp.status_code}")
    if lock_resp.status_code != 200:
        print(f"Lock fallito: {lock_resp.text[:300]}")
        return False

    lock_handle = ""
    lh_match = re.search(r'<LOCK_HANDLE>(.*?)</LOCK_HANDLE>', lock_resp.text)
    if lh_match:
        lock_handle = lh_match.group(1)

    modified = source
    changes = []

    if 'ZLENTITY' in modified:
        old = modified
        modified = re.sub(
            r'(fieldName="ZLENTITY"[^>]*dataElementName=")BUKRS(")',
            r'\g<1>IM_ABUKRS\2',
            modified
        )
        if modified != old:
            changes.append("ZLENTITY: BUKRS -> IM_ABUKRS")

    if 'ZCOMPANYBR' in modified:
        old = modified
        modified = re.sub(
            r'(fieldName="ZCOMPANYBR"[^>]*dataElementName=")BUKRS(")',
            r'\g<1>ZCOMPANY\2',
            modified
        )
        if modified != old:
            changes.append("ZCOMPANYBR: BUKRS -> ZCOMPANY")

    if not changes:
        print("Nessuna modifica necessaria nel XML (forse formato diverso)")
        print("Provo con ricerca piu ampia...")
        print(f"Snippet ZLENTITY: {[m.start() for m in re.finditer('ZLENTITY', modified)]}")
        idx = modified.find('ZLENTITY')
        if idx >= 0:
            print(f"Contesto ZLENTITY: ...{modified[max(0,idx-50):idx+150]}...")

    print(f"Modifiche: {changes}")

    put_resp = session.put(
        f"{HOST}/sap/bc/adt/ddic/tables/zafc_lentity",
        params={"lockHandle": lock_handle, "corrNr": TR},
        headers={
            "Content-Type": content_type,
            "If-Match": etag,
            "x-transport": TR,
        },
        data=modified.encode("utf-8"),
        timeout=30,
    )
    print(f"PUT: HTTP {put_resp.status_code}")
    if put_resp.status_code not in (200, 204):
        print(f"Errore PUT: {put_resp.text[:500]}")

    unlock_resp = session.post(
        f"{HOST}/sap/bc/adt/ddic/tables/zafc_lentity",
        params={"_action": "UNLOCK"},
        timeout=15,
    )
    print(f"UNLOCK: HTTP {unlock_resp.status_code}")

    if put_resp.status_code in (200, 204):
        act_resp = session.post(
            f"{HOST}/sap/bc/adt/activation",
            params={"method": "activate", "preauditRequested": "false"},
            headers={"Content-Type": "application/xml"},
            data=('<?xml version="1.0" encoding="UTF-8"?>'
                  '<adtcore:objectReferences xmlns:adtcore="http://www.sap.com/adt/core">'
                  '<adtcore:objectReference adtcore:uri="/sap/bc/adt/ddic/tables/zafc_lentity" '
                  'adtcore:name="ZAFC_LENTITY" adtcore:type="TABL/DT"/>'
                  '</adtcore:objectReferences>').encode("utf-8"),
            timeout=30,
        )
        print(f"ACTIVATE: HTTP {act_resp.status_code}")

    return True


def main():
    session = get_session()
    print("Sessione stateful aperta.\n")
    create_dtel_zcompany(session)
    fix_table_lentity(session)
    print("\nDone.")


if __name__ == "__main__":
    main()
