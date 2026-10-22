"""
Crea tutti gli oggetti DDIC mancanti per il pacchetto ZDH_ORCHESTRATORE.
Ordine: DE -> Strutture L1 -> TT L1 -> Strutture L2 -> TT L2 -> Strutture L3
CR: S4DK902082, Task: S4DK902083
"""
import requests
import os
import re
import urllib3
import time
from dotenv import load_dotenv

urllib3.disable_warnings()
load_dotenv(r"C:\Users\zhossain012\Desktop\Progetti\Test_claude\.env")

HOST = os.getenv("SAP_HOST")
CLIENT = os.getenv("SAP_CLIENT")
USER = os.getenv("SAP_USER")
PWD = os.getenv("SAP_PASSWORD")
TR = "S4DK902083"
PACKAGE = "ZDH_ORCHESTRATORE"

results = {}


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


def activate(session, name, adt_type, uri):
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
    msgs = re.findall(r'<txt>(.*?)</txt>', resp.text)
    ok_check = re.search(r'activationExecuted="true"', resp.text)
    err_msgs = [m for m in msgs if any(w in m.lower() for w in ["error", "non attiv", "errore", "interrotta"])]
    if err_msgs:
        print(f"  ACTIVATE FAIL: {' | '.join(msgs[:3])}")
        return False
    print(f"  ACTIVATE: OK")
    return True


def create_dtel(session, name, source_text, description):
    print(f"\n--- DE {name} ---")
    nl = name.lower()

    check = session.get(f"{HOST}/sap/bc/adt/ddic/dataelements/{nl}", timeout=15)
    if check.status_code == 200:
        print(f"  Esiste gia")
    else:
        xml = (
            f'<?xml version="1.0" encoding="utf-8"?>'
            f'<blue:blueSource xmlns:blue="http://www.sap.com/wbobj/blue" '
            f'xmlns:adtcore="http://www.sap.com/adt/core" '
            f'adtcore:type="DTEL/DE" adtcore:name="{name}" '
            f'adtcore:description="{description}" '
            f'adtcore:language="IT" adtcore:masterLanguage="IT" '
            f'adtcore:responsible="{USER}">'
            f'<adtcore:packageRef adtcore:name="{PACKAGE}"/>'
            f'</blue:blueSource>'
        )
        resp = session.post(
            f"{HOST}/sap/bc/adt/ddic/dataelements",
            params={"corrNr": TR},
            headers={"Content-Type": "application/vnd.sap.adt.dataelements.v2+xml", "x-transport": TR},
            data=xml.encode("utf-8"), timeout=30,
        )
        print(f"  CREATE: HTTP {resp.status_code}")
        if resp.status_code not in (200, 201):
            print(f"  {resp.text[:300]}")
            return False

    lock = session.post(f"{HOST}/sap/bc/adt/ddic/dataelements/{nl}",
                        params={"_action": "LOCK", "accessMode": "MODIFY", "corrNr": TR},
                        headers={"x-transport": TR}, timeout=15)
    if lock.status_code != 200:
        print(f"  LOCK FAIL: {lock.status_code} {lock.text[:200]}")
        return False
    lh = re.search(r'<LOCK_HANDLE>(.*?)</LOCK_HANDLE>', lock.text)
    lock_handle = lh.group(1) if lh else ""

    get_r = session.get(f"{HOST}/sap/bc/adt/ddic/dataelements/{nl}/source/main",
                        headers={"Accept": "text/plain"}, timeout=15)
    etag = get_r.headers.get("ETag", "")

    put = session.put(f"{HOST}/sap/bc/adt/ddic/dataelements/{nl}/source/main",
                      params={"lockHandle": lock_handle, "corrNr": TR},
                      headers={"Content-Type": "text/plain", "If-Match": etag, "x-transport": TR},
                      data=source_text.encode("utf-8"), timeout=30)
    print(f"  PUT: HTTP {put.status_code}")
    if put.status_code not in (200, 204):
        print(f"  {put.text[:300]}")

    session.post(f"{HOST}/sap/bc/adt/ddic/dataelements/{nl}",
                 params={"_action": "UNLOCK"}, timeout=15)

    ok = activate(session, name, "DTEL/DE", f"/sap/bc/adt/ddic/dataelements/{nl}")
    results[name] = ok
    return ok


def create_structure(session, name, source_text, description):
    print(f"\n--- STRU {name} ---")
    nl = name.lower()

    check = session.get(f"{HOST}/sap/bc/adt/ddic/structures/{nl}", timeout=15)
    if check.status_code == 200:
        print(f"  Esiste gia")
    else:
        xml = (
            f'<?xml version="1.0" encoding="utf-8"?>'
            f'<blue:blueSource xmlns:blue="http://www.sap.com/wbobj/blue" '
            f'xmlns:adtcore="http://www.sap.com/adt/core" '
            f'adtcore:type="TABL/DS" adtcore:name="{name}" '
            f'adtcore:description="{description}" '
            f'adtcore:language="IT" adtcore:masterLanguage="IT" '
            f'adtcore:responsible="{USER}">'
            f'<adtcore:packageRef adtcore:name="{PACKAGE}"/>'
            f'</blue:blueSource>'
        )
        resp = session.post(
            f"{HOST}/sap/bc/adt/ddic/structures",
            params={"corrNr": TR},
            headers={"Content-Type": "application/vnd.sap.adt.structures.v2+xml", "x-transport": TR},
            data=xml.encode("utf-8"), timeout=30,
        )
        print(f"  CREATE: HTTP {resp.status_code}")
        if resp.status_code not in (200, 201):
            print(f"  {resp.text[:300]}")
            return False

    lock = session.post(f"{HOST}/sap/bc/adt/ddic/structures/{nl}",
                        params={"_action": "LOCK", "accessMode": "MODIFY", "corrNr": TR},
                        headers={"x-transport": TR}, timeout=15)
    if lock.status_code != 200:
        print(f"  LOCK FAIL: {lock.status_code} {lock.text[:200]}")
        return False
    lh = re.search(r'<LOCK_HANDLE>(.*?)</LOCK_HANDLE>', lock.text)
    lock_handle = lh.group(1) if lh else ""

    get_r = session.get(f"{HOST}/sap/bc/adt/ddic/structures/{nl}/source/main",
                        headers={"Accept": "text/plain"}, timeout=15)
    etag = get_r.headers.get("ETag", "")

    put = session.put(f"{HOST}/sap/bc/adt/ddic/structures/{nl}/source/main",
                      params={"lockHandle": lock_handle, "corrNr": TR},
                      headers={"Content-Type": "text/plain", "If-Match": etag, "x-transport": TR},
                      data=source_text.encode("utf-8"), timeout=30)
    print(f"  PUT: HTTP {put.status_code}")
    if put.status_code not in (200, 204):
        print(f"  {put.text[:300]}")

    session.post(f"{HOST}/sap/bc/adt/ddic/structures/{nl}",
                 params={"_action": "UNLOCK"}, timeout=15)

    ok = activate(session, name, "TABL/DS", f"/sap/bc/adt/ddic/structures/{nl}")
    results[name] = ok
    return ok


def create_tabletype(session, name, row_type, description, row_kind="S", data_type="STRU"):
    print(f"\n--- TT {name} ---")
    nl = name.lower()

    check = session.get(f"{HOST}/sap/bc/adt/ddic/tabletypes/{nl}", timeout=15)
    if check.status_code == 200:
        print(f"  Esiste gia")
    else:
        xml = (
            f'<?xml version="1.0" encoding="utf-8"?>'
            f'<ttyp:tableType '
            f'xmlns:ttyp="http://www.sap.com/dictionary/tabletype" '
            f'xmlns:adtcore="http://www.sap.com/adt/core" '
            f'adtcore:type="TTYP/DA" adtcore:name="{name}" '
            f'adtcore:description="{description}" '
            f'adtcore:language="IT" adtcore:masterLanguage="IT" '
            f'adtcore:responsible="{USER}">'
            f'<adtcore:packageRef adtcore:name="{PACKAGE}"/>'
            f'<ttyp:rowType>'
            f'<ttyp:typeKind>dictionaryType</ttyp:typeKind>'
            f'<ttyp:typeName>{row_type}</ttyp:typeName>'
            f'<ttyp:builtInType>'
            f'<ttyp:dataType>{data_type}</ttyp:dataType>'
            f'<ttyp:length>000000</ttyp:length>'
            f'<ttyp:decimals>000000</ttyp:decimals>'
            f'</ttyp:builtInType>'
            f'<ttyp:rangeType/>'
            f'</ttyp:rowType>'
            f'<ttyp:initialRowCount>00000</ttyp:initialRowCount>'
            f'<ttyp:accessType>standard</ttyp:accessType>'
            f'<ttyp:primaryKey ttyp:isVisible="true" ttyp:isEditable="true">'
            f'<ttyp:definition>standard</ttyp:definition>'
            f'<ttyp:kind>nonUnique</ttyp:kind>'
            f'<ttyp:components ttyp:isVisible="false"/>'
            f'<ttyp:alias/>'
            f'</ttyp:primaryKey>'
            f'<ttyp:secondaryKeys ttyp:isVisible="true" ttyp:isEditable="true">'
            f'<ttyp:allowed>notSpecified</ttyp:allowed>'
            f'</ttyp:secondaryKeys>'
            f'</ttyp:tableType>'
        )
        resp = session.post(
            f"{HOST}/sap/bc/adt/ddic/tabletypes",
            params={"corrNr": TR},
            headers={"Content-Type": "application/vnd.sap.adt.tabletypes.v2+xml", "x-transport": TR},
            data=xml.encode("utf-8"), timeout=30,
        )
        print(f"  CREATE: HTTP {resp.status_code}")
        if resp.status_code not in (200, 201):
            print(f"  {resp.text[:400]}")
            return False

    ok = activate(session, name, "TTYP/DA", f"/sap/bc/adt/ddic/tabletypes/{nl}")
    results[name] = ok
    return ok


def main():
    session = get_session()
    print("=== Sessione stateful aperta ===\n")

    # ========== PHASE 1: Data Elements ==========
    print("=" * 50)
    print("FASE 1: DATA ELEMENTS")
    print("=" * 50)

    create_dtel(session, "ZDE_TIMESTAMP",
                "@EndUserText.label : 'Timestamp'\n"
                "@AbapCatalog.dataMaintenance : #ALLOWED\n"
                "define type zde_timestamp : timestampl\n",
                "Timestamp")

    create_dtel(session, "ZCOMPANY",
                "@EndUserText.label : 'Company'\n"
                "@AbapCatalog.dataMaintenance : #ALLOWED\n"
                "define type zcompany : bukrs\n",
                "Company")

    create_dtel(session, "ZDE_TAB_REFERENCE",
                "@EndUserText.label : 'Table Reference'\n"
                "@AbapCatalog.dataMaintenance : #ALLOWED\n"
                "define type zde_tab_reference : abap.char( 30 )\n",
                "Table Reference")

    create_dtel(session, "ZAFC_JOB_PARAMETER_NAME",
                "@EndUserText.label : 'Nome del parametro job'\n"
                "@AbapCatalog.dataMaintenance : #ALLOWED\n"
                "define type zafc_job_parameter_name : abap.char( 38 )\n",
                "Nome del parametro job")

    create_dtel(session, "ZAFC_UUID",
                "@EndUserText.label : 'UUID'\n"
                "@AbapCatalog.dataMaintenance : #ALLOWED\n"
                "define type zafc_uuid : sysuuid_x16\n",
                "UUID")

    create_dtel(session, "ZAFC_ORGANIZATIONAL_ID",
                "@EndUserText.label : 'Valore organizzazione'\n"
                "@AbapCatalog.dataMaintenance : #ALLOWED\n"
                "define type zafc_organizational_id : abap.char( 20 )\n",
                "Valore organizzazione")

    # ========== PHASE 2: Structures Level 1 ==========
    print("\n" + "=" * 50)
    print("FASE 2: STRUTTURE LIVELLO 1")
    print("=" * 50)

    create_structure(session, "ZAFC_RANGE_ROW",
                     "@EndUserText.label : 'fcco range row'\n"
                     "@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE\n"
                     "define structure zafc_range_row {\n"
                     "  sign   : tvarv_sign;\n"
                     "  option : tvarv_opti;\n"
                     "  low    : rvari_val_255;\n"
                     "  high   : rvari_val_255;\n"
                     "}\n",
                     "fcco range row")

    create_structure(session, "ZAFC_PAGING_PROPERTIES",
                     "@EndUserText.label : 'Paging Properties'\n"
                     "@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE\n"
                     "define structure zafc_paging_properties {\n"
                     "  skip : int4;\n"
                     "  top  : int4;\n"
                     "}\n",
                     "Paging Properties")

    create_structure(session, "ZAFC_S_ORG_CONTEXT",
                     "@EndUserText.label : 'Context on Company, Bukrs and Werks'\n"
                     "@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE\n"
                     "define structure zafc_s_org_context {\n"
                     "  bukrs : zafc_organizational_id;\n"
                     "  kokrs : zafc_organizational_id;\n"
                     "  werks : zafc_organizational_id;\n"
                     "  cgrop : zafc_organizational_id;\n"
                     "  cunit : zafc_organizational_id;\n"
                     "}\n",
                     "Context on Company, Bukrs and Werks")

    # ========== PHASE 3: Table Types Level 1 ==========
    print("\n" + "=" * 50)
    print("FASE 3: TABLE TYPES LIVELLO 1")
    print("=" * 50)

    create_tabletype(session, "ZAFC_T_RANGE_ROW",
                     "ZAFC_RANGE_ROW", "Itab for ZAFC_RANGE_ROW")

    create_tabletype(session, "ZAFC_T_FIELDNAME",
                     "FIELDNAME", "Itab of Fieldnames",
                     row_kind="E", data_type="CHAR")

    # ========== PHASE 4: Structures Level 2 ==========
    print("\n" + "=" * 50)
    print("FASE 4: STRUTTURE LIVELLO 2")
    print("=" * 50)

    create_structure(session, "ZAFC_JOB_PARAMETER_VALUE",
                     "@EndUserText.label : 'Type ty_job_parameter value'\n"
                     "@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE\n"
                     "define structure zafc_job_parameter_value {\n"
                     "  kind    : rsscr_kind;\n"
                     "  name    : zafc_job_parameter_name;\n"
                     "  t_value : zafc_t_range_row;\n"
                     "}\n",
                     "Type ty_job_parameter value")

    # ========== PHASE 5: Table Types Level 2 ==========
    print("\n" + "=" * 50)
    print("FASE 5: TABLE TYPES LIVELLO 2")
    print("=" * 50)

    create_tabletype(session, "ZAFC_T_JOB_PARAMETER_VALUE",
                     "ZAFC_JOB_PARAMETER_VALUE",
                     "itab for ZAFC_JOB_PARAMETER_VALUE")

    # ========== PHASE 6: Structures Level 3 ==========
    print("\n" + "=" * 50)
    print("FASE 6: STRUTTURE LIVELLO 3")
    print("=" * 50)

    create_structure(session, "ZAFC_SELECT_OPTION_PROXY",
                     "@EndUserText.label : 'Ty Selection options proxy'\n"
                     "@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE\n"
                     "define structure zafc_select_option_proxy {\n"
                     "  org_context : zafc_s_org_context;\n"
                     "  parameters  : zafc_t_job_parameter_value;\n"
                     "  execuuid    : zafc_uuid;\n"
                     "}\n",
                     "Ty Selection options proxy")

    create_structure(session, "ZAFC_S_COLLECTION_FILTER",
                     "@EndUserText.label : 'Collection Filter attributes'\n"
                     "@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE\n"
                     "define structure zafc_s_collection_filter {\n"
                     "  from_timestamp       : timestampl;\n"
                     "  to_timestamp         : timestampl;\n"
                     "  user_key             : abap.string( 0 );\n"
                     "  requested_components : zafc_t_fieldname;\n"
                     "  log_level            : abap.string( 0 );\n"
                     "  paging_properties    : zafc_paging_properties;\n"
                     "  order_by             : abap_sortorder_tab;\n"
                     "  count_results_only   : boole_d;\n"
                     "  filter_properties    : zafc_t_job_parameter_value;\n"
                     "  filter_string        : abap.char( 255 );\n"
                     "}\n",
                     "Collection Filter attributes")

    # ========== SUMMARY ==========
    print("\n\n" + "=" * 60)
    print("RIEPILOGO CREAZIONE")
    print("=" * 60)
    ok = sum(1 for v in results.values() if v)
    fail = len(results) - ok
    for name, status in results.items():
        icon = "OK" if status else "FAIL"
        print(f"  [{icon:4s}] {name}")
    print(f"\nTotale: {ok}/{len(results)} OK, {fail} FAIL")

    log_path = r"C:\Users\zhossain012\Desktop\Progetti\Intesa\Intesa_orchestratore\activation_log.md"
    with open(log_path, "a", encoding="utf-8") as f:
        f.write(f"\n\n## Fase 2: Creazione oggetti DDIC mancanti\n\n")
        f.write(f"Risultato: {ok}/{len(results)} OK\n\n")
        f.write("| # | Oggetto | Tipo | Risultato |\n|---|---------|------|----------|\n")
        i = 1
        for name, status in results.items():
            typ = "DE" if name in ["ZDE_TIMESTAMP", "ZCOMPANY", "ZDE_TAB_REFERENCE",
                                    "ZAFC_JOB_PARAMETER_NAME", "ZAFC_UUID",
                                    "ZAFC_ORGANIZATIONAL_ID"] else (
                "TT" if name.startswith("ZAFC_T_") else "STRU")
            f.write(f"| {i} | {name} | {typ} | {'OK' if status else 'FAIL'} |\n")
            i += 1


if __name__ == "__main__":
    main()
