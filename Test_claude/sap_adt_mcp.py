"""SAP ADT MCP Server - Collegamento Claude Code <-> SAP via ADT REST API."""

import os
import re
import urllib3
from typing import Any

import requests
from dotenv import load_dotenv
from fastmcp import FastMCP

load_dotenv()
urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)

mcp = FastMCP("sap-adt")

SAP_HOST = os.getenv("SAP_HOST", "").rstrip("/")
SAP_CLIENT = os.getenv("SAP_CLIENT", "100")
SAP_USER = os.getenv("SAP_USER", "")
SAP_PASSWORD = os.getenv("SAP_PASSWORD", "")
SAP_LANGUAGE = os.getenv("SAP_LANGUAGE", "IT")


def _session() -> requests.Session:
    s = requests.Session()
    s.auth = (SAP_USER, SAP_PASSWORD)
    s.verify = False
    s.headers.update({
        "sap-client": SAP_CLIENT,
        "sap-language": SAP_LANGUAGE,
        "X-sap-adt-sessiontype": "stateful",
        "X-CSRF-Token": "Fetch",
    })
    return s


def _fetch_csrf(session: requests.Session) -> str:
    resp = session.get(f"{SAP_HOST}/sap/bc/adt/discovery", timeout=30)
    resp.raise_for_status()
    token = resp.headers.get("X-CSRF-Token", "")
    session.headers["X-CSRF-Token"] = token
    return token


def _url(path: str) -> str:
    return f"{SAP_HOST}{path}"


def _lock_object(session: requests.Session, object_url: str) -> str:
    resp = session.post(
        _url(object_url),
        params={"_action": "LOCK", "accessMode": "MODIFY"},
        headers={"Content-Type": "application/vnd.sap.as+xml"},
        timeout=30,
    )
    resp.raise_for_status()
    match = re.search(r'<LOCK_HANDLE>(.*?)</LOCK_HANDLE>', resp.text)
    if not match:
        match = re.search(r'lockHandle="([^"]*)"', resp.text)
    if not match:
        raise RuntimeError(f"Lock handle non trovato nella risposta: {resp.text[:500]}")
    return match.group(1)


def _unlock_object(session: requests.Session, object_url: str, lock_handle: str) -> None:
    session.post(
        _url(object_url),
        params={"_action": "UNLOCK", "lockHandle": lock_handle},
        timeout=30,
    )


# --- TOOLS ---


@mcp.tool()
def test_connection() -> str:
    """Testa la connessione al sistema SAP ADT."""
    try:
        session = _session()
        resp = session.get(f"{SAP_HOST}/sap/bc/adt/discovery", timeout=30)
        resp.raise_for_status()
        return f"Connessione OK al sistema {SAP_HOST} (client {SAP_CLIENT}, user {SAP_USER})"
    except Exception as e:
        return f"Errore di connessione: {e}"


@mcp.tool()
def search_objects(query: str, object_type: str = "") -> str:
    """Cerca oggetti nel repository SAP.

    Args:
        query: Termine di ricerca (es. ZCL_*, ZFI_REPORT*)
        object_type: Filtro tipo oggetto (CLAS, PROG, FUGR, TABL, DTEL, DOMA, ecc.). Vuoto = tutti.
    """
    session = _session()
    params: dict[str, Any] = {"operation": "quickSearch", "query": query, "maxResults": "50"}
    if object_type:
        params["objectType"] = object_type
    resp = session.get(
        _url("/sap/bc/adt/repository/informationsystem/search"),
        params=params,
        timeout=30,
    )
    resp.raise_for_status()
    return resp.text


@mcp.tool()
def read_class_source(class_name: str) -> str:
    """Legge il sorgente di una classe ABAP.

    Args:
        class_name: Nome della classe (es. ZCL_MY_CLASS)
    """
    session = _session()
    name = class_name.upper()
    resp = session.get(
        _url(f"/sap/bc/adt/oo/classes/{name}/source/main"),
        headers={"Accept": "text/plain"},
        timeout=30,
    )
    resp.raise_for_status()
    return resp.text


@mcp.tool()
def read_class_includes(class_name: str, include_type: str = "definitions") -> str:
    """Legge un include specifico di una classe ABAP.

    Args:
        class_name: Nome della classe (es. ZCL_MY_CLASS)
        include_type: Tipo di include (definitions, implementations, macros, testclasses)
    """
    session = _session()
    name = class_name.upper()
    resp = session.get(
        _url(f"/sap/bc/adt/oo/classes/{name}/includes/{include_type}"),
        headers={"Accept": "text/plain"},
        timeout=30,
    )
    resp.raise_for_status()
    return resp.text


@mcp.tool()
def write_class_source(class_name: str, source_code: str, transport: str = "") -> str:
    """Scrive/aggiorna il sorgente di una classe ABAP (main source).
    Esegue lock -> write -> unlock.

    Args:
        class_name: Nome della classe (es. ZCL_MY_CLASS)
        source_code: Codice sorgente ABAP completo della classe
        transport: Numero del transport request (es. DEVK900123). Obbligatorio se non $TMP.
    """
    session = _session()
    _fetch_csrf(session)
    name = class_name.upper()
    object_url = f"/sap/bc/adt/oo/classes/{name}"

    lock_handle = _lock_object(session, object_url)
    try:
        headers: dict[str, str] = {"Content-Type": "text/plain; charset=utf-8"}
        if transport:
            headers["x-transport"] = transport
        resp = session.put(
            _url(f"{object_url}/source/main"),
            params={"lockHandle": lock_handle},
            headers=headers,
            data=source_code.encode("utf-8"),
            timeout=60,
        )
        resp.raise_for_status()
    finally:
        _unlock_object(session, object_url, lock_handle)

    return f"Classe {name} scritta con successo."


@mcp.tool()
def create_class(class_name: str, description: str, package: str = "$TMP",
                 transport: str = "", superclass: str = "", interfaces: str = "") -> str:
    """Crea una nuova classe ABAP.

    Args:
        class_name: Nome della classe (es. ZCL_MY_CLASS)
        description: Descrizione della classe
        package: Package di destinazione (default $TMP per locale)
        transport: Transport request (obbligatorio se package != $TMP)
        superclass: Superclasse opzionale (es. CL_ABAP_BEHAVIOR_HANDLER)
        interfaces: Interfacce separate da virgola (es. IF_OO_ADT_CLASSRUN,IF_AMDP_MARKER_HDB)
    """
    session = _session()
    _fetch_csrf(session)
    name = class_name.upper()

    iface_xml = ""
    if interfaces:
        for iface in interfaces.split(","):
            iface_xml += f'<class:include adtcore:name="{iface.strip().upper()}" class:includeType="interfaces"/>\n'

    super_xml = ""
    if superclass:
        super_xml = f'class:superClass adtcore:name="{superclass.upper()}"'

    xml_body = f"""<?xml version="1.0" encoding="UTF-8"?>
<class:abapClass xmlns:class="http://www.sap.com/adt/oo/classes"
    xmlns:adtcore="http://www.sap.com/adt/core"
    adtcore:description="{description}"
    adtcore:name="{name}"
    adtcore:type="CLAS/OC"
    adtcore:language="EN"
    class:final="true"
    class:visibility="public"
    {super_xml}>
    <adtcore:packageRef adtcore:name="{package}"/>
    {iface_xml}
</class:abapClass>"""

    headers: dict[str, str] = {"Content-Type": "application/vnd.sap.adt.oo.classes.v4+xml; charset=utf-8"}
    if transport:
        headers["x-transport"] = transport

    resp = session.post(
        _url("/sap/bc/adt/oo/classes"),
        headers=headers,
        params={"corrNr": transport} if transport else {},
        data=xml_body.encode("utf-8"),
        timeout=30,
    )
    resp.raise_for_status()
    return f"Classe {name} creata nel package {package}."


@mcp.tool()
def read_program_source(program_name: str) -> str:
    """Legge il sorgente di un programma/report ABAP.

    Args:
        program_name: Nome del programma (es. ZFI_CLOSE_ITEMS)
    """
    session = _session()
    name = program_name.upper()
    resp = session.get(
        _url(f"/sap/bc/adt/programs/programs/{name}/source/main"),
        headers={"Accept": "text/plain"},
        timeout=30,
    )
    resp.raise_for_status()
    return resp.text


@mcp.tool()
def write_program_source(program_name: str, source_code: str, transport: str = "") -> str:
    """Scrive/aggiorna il sorgente di un programma ABAP.
    Esegue lock -> write -> unlock.

    Args:
        program_name: Nome del programma (es. ZFI_CLOSE_ITEMS)
        source_code: Codice sorgente ABAP completo
        transport: Numero del transport request. Obbligatorio se non $TMP.
    """
    session = _session()
    _fetch_csrf(session)
    name = program_name.upper()
    object_url = f"/sap/bc/adt/programs/programs/{name}"

    lock_handle = _lock_object(session, object_url)
    try:
        headers: dict[str, str] = {"Content-Type": "text/plain; charset=utf-8"}
        if transport:
            headers["x-transport"] = transport
        resp = session.put(
            _url(f"{object_url}/source/main"),
            params={"lockHandle": lock_handle},
            headers=headers,
            data=source_code.encode("utf-8"),
            timeout=60,
        )
        resp.raise_for_status()
    finally:
        _unlock_object(session, object_url, lock_handle)

    return f"Programma {name} scritto con successo."


@mcp.tool()
def check_syntax(object_name: str, object_type: str = "CLAS") -> str:
    """Esegue il controllo sintattico su un oggetto ABAP.

    Args:
        object_name: Nome dell'oggetto (es. ZCL_MY_CLASS o ZFI_REPORT)
        object_type: Tipo (CLAS o PROG)
    """
    session = _session()
    _fetch_csrf(session)
    name = object_name.upper()

    if object_type.upper() == "CLAS":
        uri = f"/sap/bc/adt/oo/classes/{name}"
    else:
        uri = f"/sap/bc/adt/programs/programs/{name}"

    xml_body = f"""<?xml version="1.0" encoding="UTF-8"?>
<chkrun:checkRunRequest xmlns:chkrun="http://www.sap.com/adt/checkruns"
    xmlns:adtcore="http://www.sap.com/adt/core">
    <chkrun:checkItem>
        <adtcore:objectReference adtcore:uri="{uri}" adtcore:name="{name}"/>
    </chkrun:checkItem>
</chkrun:checkRunRequest>"""

    resp = session.post(
        _url("/sap/bc/adt/checkruns"),
        headers={"Content-Type": "application/vnd.sap.adt.checkruns+xml"},
        data=xml_body.encode("utf-8"),
        timeout=60,
    )
    resp.raise_for_status()

    if "checkMessageList" not in resp.text or "<msg" not in resp.text:
        return f"Syntax check OK per {name} — nessun errore."
    return resp.text


@mcp.tool()
def activate_object(object_name: str, object_type: str = "CLAS") -> str:
    """Attiva un oggetto ABAP.

    Args:
        object_name: Nome dell'oggetto
        object_type: Tipo (CLAS, PROG, FUGR, TABL, ecc.)
    """
    session = _session()
    _fetch_csrf(session)
    name = object_name.upper()

    if object_type.upper() == "CLAS":
        uri = f"/sap/bc/adt/oo/classes/{name}"
        adt_type = "CLAS/OC"
    elif object_type.upper() == "PROG":
        uri = f"/sap/bc/adt/programs/programs/{name}"
        adt_type = "PROG/P"
    else:
        uri = f"/sap/bc/adt/repository/informationsystem/search?query={name}"
        adt_type = object_type.upper()

    xml_body = f"""<?xml version="1.0" encoding="UTF-8"?>
<adtcore:objectReferences xmlns:adtcore="http://www.sap.com/adt/core">
    <adtcore:objectReference adtcore:uri="{uri}" adtcore:name="{name}" adtcore:type="{adt_type}"/>
</adtcore:objectReferences>"""

    resp = session.post(
        _url("/sap/bc/adt/activation"),
        params={"method": "activate", "preauditRequested": "true"},
        headers={"Content-Type": "application/xml"},
        data=xml_body.encode("utf-8"),
        timeout=60,
    )
    resp.raise_for_status()

    if "inactive" in resp.text.lower() or "error" in resp.text.lower():
        return f"Attivazione di {name} ha restituito warning/errori:\n{resp.text}"
    return f"Oggetto {name} attivato con successo."


@mcp.tool()
def execute_sql(query: str) -> str:
    """Esegue una query SQL SELECT sul database HANA via ADT.
    Solo SELECT consentiti per sicurezza.

    Args:
        query: Query SQL SELECT (es. SELECT * FROM VBAK WHERE VBELN = '0000000001')
    """
    if not query.strip().upper().startswith("SELECT"):
        return "Errore: solo query SELECT sono consentite."

    session = _session()
    _fetch_csrf(session)

    xml_body = f"""<?xml version="1.0" encoding="UTF-8"?>
<dataPreview:request xmlns:dataPreview="http://www.sap.com/adt/dataPreview">
    <dataPreview:sqlStatement>{query}</dataPreview:sqlStatement>
</dataPreview:request>"""

    resp = session.post(
        _url("/sap/bc/adt/datapreview/freestyle"),
        headers={"Content-Type": "application/xml", "Accept": "application/xml"},
        data=xml_body.encode("utf-8"),
        timeout=120,
    )
    resp.raise_for_status()
    return resp.text


@mcp.tool()
def get_transport_requests(user: str = "", status: str = "D") -> str:
    """Lista le richieste di trasporto.

    Args:
        user: Filtra per utente (default: utente corrente)
        status: D=modificabile, R=rilasciata (default D)
    """
    session = _session()
    target_user = user.upper() if user else SAP_USER.upper()

    resp = session.get(
        _url("/sap/bc/adt/cts/transportrequests"),
        params={"user": target_user, "status": status},
        headers={"Accept": "application/atom+xml"},
        timeout=30,
    )
    resp.raise_for_status()
    return resp.text


@mcp.tool()
def read_function_module(function_group: str, function_module: str) -> str:
    """Legge il sorgente di un function module.

    Args:
        function_group: Nome del function group (es. ZFGR_MY_GROUP)
        function_module: Nome del function module (es. Z_MY_FUNC)
    """
    session = _session()
    fg = function_group.upper()
    fm = function_module.upper()
    resp = session.get(
        _url(f"/sap/bc/adt/functions/groups/{fg}/fmodules/{fm}/source/main"),
        headers={"Accept": "text/plain"},
        timeout=30,
    )
    resp.raise_for_status()
    return resp.text


@mcp.tool()
def read_table_definition(table_name: str) -> str:
    """Legge la definizione/struttura di una tabella o struttura SAP.

    Args:
        table_name: Nome della tabella (es. VBAK, MARA, ZMM_CUSTOM_TAB)
    """
    session = _session()
    name = table_name.upper()
    resp = session.get(
        _url(f"/sap/bc/adt/ddic/tables/{name}"),
        headers={"Accept": "application/vnd.sap.adt.ddic.tables.v2+xml"},
        timeout=30,
    )
    resp.raise_for_status()
    return resp.text


if __name__ == "__main__":
    mcp.run(transport="stdio")
