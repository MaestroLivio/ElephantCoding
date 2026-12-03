#!/usr/bin/env python3
"""Generate the 90 ElephantCoding mission files from the didactic catalogue
plus compact, executable gameplay specifications.

The catalogue is the user's original production brief (data/missions/source_catalog.json).
This script adds: grids, spawn, routes, entities, executable reference programs,
three graded hints and two automatic tests per mission.

Run:  python3 tools/content/generate_missions.py
"""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "data"
MISSIONS = DATA / "missions"
WORLDS = DATA / "worlds"

HEADINGS = {"N": 0, "E": 1, "S": 2, "W": 3}
DELTA = {0: (0, 1), 1: (1, 0), 2: (0, -1), 3: (-1, 0)}

WORLD_DEFS = {
    "savana": {
        "code": "INF", "title": "Savana delle Impronte", "age": "4-6 anni",
        "language": "Pittogrammi e direzioni", "editor": "icons",
        "description": "Impronte, acacie e tamburi: i primi passi del pensiero computazionale.",
        "theme": {"sky": "#b1ccd8", "ground": "#829b71", "accent": "#6f9385", "prop": "acacia"},
        "lab": "Pista delle frecce",
    },
    "giardino": {
        "code": "P1", "title": "Giardino delle Frecce", "age": "6-7 anni",
        "language": "Sequenze iconiche", "editor": "icons",
        "description": "Siepi, serre e lanterne da raggiungere con sequenze ordinate.",
        "theme": {"sky": "#9bdeac", "ground": "#6bbf59", "accent": "#f4a261", "prop": "tree"},
        "lab": "Pista delle frecce",
    },
    "officina": {
        "code": "P2", "title": "Officina dei Fili", "age": "7-8 anni",
        "language": "Stringhe analogiche e perle", "editor": "beads",
        "description": "Fili, perle e mollette: si programma infilando istruzioni.",
        "theme": {"sky": "#c7b9ff", "ground": "#8d7bd6", "accent": "#ffb703", "prop": "gear"},
        "lab": "Atelier delle stringhe",
    },
    "borgo": {
        "code": "P3", "title": "Borgo dei Comandi", "age": "8-9 anni",
        "language": "Testo italiano, x2/x3, RIPETI", "editor": "text",
        "description": "Il primo linguaggio scritto: frasi comando chiare e verificabili.",
        "theme": {"sky": "#a8dadc", "ground": "#588157", "accent": "#e76f51", "prop": "house"},
        "lab": "Pista delle frecce",
    },
    "isola": {
        "code": "P4", "title": "Isola Cartesiana", "age": "9-10 anni",
        "language": "Coordinate e piano XY", "editor": "coordinates",
        "description": "Un'isola a quadretti dove ogni punto ha un nome: (x, y).",
        "theme": {"sky": "#90e0ef", "ground": "#00b4d8", "accent": "#ffb703", "prop": "palm"},
        "lab": "Museo delle coordinate",
    },
    "centro": {
        "code": "P5", "title": "Centro di Ricerca", "age": "10-11 anni",
        "language": "Variabili, SE, FINCHÉ", "editor": "pseudocode",
        "description": "Sensori, provette e quattro quadranti: le decisioni entrano nel codice.",
        "theme": {"sky": "#cdb4db", "ground": "#6d597a", "accent": "#ffafcc", "prop": "antenna"},
        "lab": "Serra dei dati",
    },
    "cittadella": {
        "code": "S1", "title": "Cittadella delle Funzioni", "age": "11-12 anni",
        "language": "Funzioni, parametri, booleani", "editor": "structured",
        "description": "Procedure riutilizzabili per far funzionare una cittadella modulare.",
        "theme": {"sky": "#bde0fe", "ground": "#457b9d", "accent": "#ffd166", "prop": "tower"},
        "lab": "Officina dei robot",
    },
    "arcipelago": {
        "code": "S2", "title": "Arcipelago degli Algoritmi", "age": "12-13 anni",
        "language": "Liste, matrici, dati", "editor": "data",
        "description": "Isole, rotte e magazzini: gli algoritmi lavorano sui dati.",
        "theme": {"sky": "#a8dadc", "ground": "#1d3557", "accent": "#f1faee", "prop": "boat"},
        "lab": "Porto delle strategie",
    },
    "metropoli": {
        "code": "S3", "title": "Metropoli dei Sistemi", "age": "13-14 anni",
        "language": "Stati, eventi, grafi", "editor": "systems",
        "description": "Una città di sistemi interconnessi: progettare, testare, spiegare.",
        "theme": {"sky": "#22223b", "ground": "#4a4e69", "accent": "#f2e9e4", "prop": "skyscraper"},
        "lab": "Sala dei sistemi",
    },
}

ENTITY_ACTIONS = {
    "RACCOGLI": ("collect", "Oggetto"),
    "PRENDI": ("collect", "Materiale"),
    "TOCCA": ("activate", "Meccanismo"),
    "ATTIVA": ("activate", "Dispositivo"),
    "APRI": ("activate", "Cancello"),
    "ACCENDI": ("activate", "Lanterna"),
    "SUONA": ("activate", "Campanello"),
    "DEPOSITA": ("target", "Deposito"),
    "LASCIA": ("target", "Consegna"),
    "FOTO": ("photo", "Reperto"),
    "SCANSIONA": ("photo", "Stazione"),
}

EVENT_ACTIONS = {"SALUTA", "PAUSA"}


def key(cell):
    return f"{cell[0]},{cell[1]}"


def entity_for(mid, action, cell, label=None):
    kind, default_label = ENTITY_ACTIONS[action]
    return {
        "id": f"{mid.lower()}-{kind}-{cell[0]}_{cell[1]}",
        "kind": kind,
        "cell": list(cell),
        "label": label or default_label,
        "glyph": {"collect": "*", "activate": "!", "target": "v", "photo": "o"}[kind],
        "required": True,
    }


def relative_program(route, actions, spawn, heading):
    """Generate an executable relative program (icons/beads/text)."""
    pos = list(spawn)
    h = HEADINGS[heading]
    lines = []
    for act in actions.get(key(pos), []):
        lines.append(act)
    for nxt in route:
        dx = nxt[0] - pos[0]
        dy = nxt[1] - pos[1]
        if dx and dy:
            raise ValueError(f"route segment not orthogonal: {pos} -> {nxt}")
        if dx > 0:
            want = HEADINGS["E"]
        elif dx < 0:
            want = HEADINGS["W"]
        elif dy > 0:
            want = HEADINGS["N"]
        else:
            want = HEADINGS["S"]
        turn = (want - h) % 4
        if turn == 1:
            lines.append("DESTRA")
        elif turn == 2:
            lines.append("DESTRA")
            lines.append("DESTRA")
        elif turn == 3:
            lines.append("SINISTRA")
        dist = abs(dx) + abs(dy)
        lines.append(f"AVANTI {dist}")
        h = want
        pos = list(nxt)
        for act in actions.get(key(pos), []):
            lines.append(act)
    return "\n".join(lines)


def coordinate_program(route, actions, spawn):
    pos = list(spawn)
    lines = []
    for act in actions.get(key(pos), []):
        lines.append(act)
    for nxt in route:
        lines.append(f"VAI A ({nxt[0]},{nxt[1]})")
        pos = list(nxt)
        for act in actions.get(key(pos), []):
            lines.append(act)
    return "\n".join(lines)


def make_hints(mid, title, route, action_cells, program, editor):
    if route:
        target = route[-1]
        if editor == "coordinates":
            h1 = f"Guarda la destinazione: si trova in ({target[0]}, {target[1]}). Ricorda che si scrive prima la X, poi la Y."
            h2 = "Esegui un passo alla volta e confronta la posizione nell'HUD con la destinazione."
            h3 = "Prova a costruire il percorso con una sequenza di VAI A, fermandoti sui punti intermedi."
        else:
            h1 = "Osserva la meta e la direzione in cui guarda Nilo: AVANTI è sempre rispetto al suo muso."
            h2 = "Ripeti il percorso con il passo-passo e cerca la prima istruzione in cui la traccia si allontana dalla meta."
            h3 = "Scomponi il percorso: prima raggiungi la prima svolta, poi conta le caselle e completa la sequenza."
    else:
        h1 = "Leggi l'obiettivo matematico e individua quali dati hai già nella scena."
        h2 = "Controlla una variabile alla volta: esegui, osserva il pannello e correggi la prima differenza."
        h3 = "Scrivi prima il caso più semplice, verificalo, poi aggiungi condizioni e cicli."
    return [
        {"level": 1, "text": h1},
        {"level": 2, "text": h2},
        {"level": 3, "text": h3},
    ]


def build(spec, catalog, world):
    mid = spec["id"]
    cat = catalog[mid]
    editor = spec.get("editor", world["editor"])
    grid = spec.get("grid", {"min_x": 0, "min_y": 0, "max_x": world.get("max_x", 9), "max_y": world.get("max_y", 7)})
    spawn = spec.get("spawn", [0, 0])
    heading = spec.get("heading", "E")
    route = [list(c) for c in spec.get("route", [])]
    raw_actions = spec.get("actions", {})
    actions = {k: (v if isinstance(v, list) else [v]) for k, v in raw_actions.items()}

    entities = []
    for k, acts in actions.items():
        x, y = [int(v) for v in k.split(",")]
        for act in acts:
            if act in ENTITY_ACTIONS:
                entities.append(entity_for(mid, act, [x, y], spec.get("entity_label")))
    entities.extend(spec.get("entities", []))

    if spec.get("program"):
        reference = spec["program"]
    elif editor == "coordinates":
        reference = coordinate_program(route, actions, spawn)
    else:
        reference = relative_program(route, actions, spawn, heading)

    goal = {}
    if route:
        goal["reach"] = route[-1]
    collected = [e["id"] for e in entities if e.get("required") and e["kind"] == "collect"]
    activated = [e["id"] for e in entities if e.get("required") and e["kind"] in ("activate", "target")]
    photos = [e["id"] for e in entities if e.get("required") and e["kind"] == "photo"]
    if collected:
        goal["collect_all"] = collected
    if activated:
        goal["activate_all"] = activated
    if photos:
        goal["photo_all"] = photos
    if spec.get("ordered_visits"):
        goal["visit_order"] = route
    if spec.get("trace_closed"):
        goal["trace_closed"] = True
    event_counts = {}
    for acts in actions.values():
        for act in acts:
            if act in EVENT_ACTIONS or act in ("SUONA", "ATTRAVERSA", "LASCIA", "SCANSIONA", "FOTO", "VERSA"):
                key_name = act.lower()
                event_counts[key_name] = event_counts.get(key_name, 0) + 1
    for k, v in spec.get("event_counts", {}).items():
        event_counts[k] = v
    if event_counts:
        goal["event_counts"] = event_counts
    if spec.get("vars"):
        goal["vars"] = spec["vars"]
    if spec.get("min_vars"):
        goal["min_vars"] = spec["min_vars"]
    goal.update(spec.get("goal_extra", {}))

    wrong = spec.get("wrong", "DESTRA")
    tests = [
        {"name": "reference_succeeds", "program": reference, "expect_success": True},
        {"name": "incomplete_fails", "program": wrong, "expect_success": False},
    ]
    for t in spec.get("tests", []):
        tests.append(t)

    hints = spec.get("hints") or make_hints(mid, cat["title"], route, list(actions), reference, editor)
    mission = {
        "schema_version": 1,
        "id": mid,
        "world": world["id"],
        "school_level": world["code"],
        "age_hint": world["age"],
        "title": cat["title"],
        "editor": editor,
        "narrative": cat["scene"],
        "coding_goal": cat["coding_goal"],
        "math_objective": cat["math_objective"],
        "success_text": cat["success_text"],
        "extension": cat["extension"],
        "design_reference": cat["design_reference"],
        "grid": grid,
        "spawn": {"cell": spawn, "heading": heading},
        "obstacles": spec.get("obstacles", []),
        "entities": entities,
        "initial_vars": spec.get("initial_vars", {}),
        "sensors": spec.get("sensors", {}),
        "timers": spec.get("timers", []),
        "allowed_ops": spec.get("allowed_ops", []),
        "reference_program": reference,
        "starter_program": spec.get("starter_program", ""),
        "goal": goal,
        "hints": hints,
        "tests": tests,
        "optional_extensions": [cat["extension"]],
        "accessibility_notes": "Comandi grandi, nessun timer obbligatorio, replay passo-passo, sottotitoli e narrazione facoltativa.",
        "completion_badges": spec.get("badges", ["missione_completata"]),
        "estimated_minutes": spec.get("minutes", 10),
        "tags": spec.get("tags", [world["code"].lower(), editor]),
        "narration_line": spec.get("narration", f"{cat['title']}. {cat['scene']}"),
        "scale_m": spec.get("scale_m", 1),
        "scene_theme": world["theme"],
    }
    if spec.get("max_steps"):
        mission["goal"]["max_steps_for_badge"] = spec["max_steps"]
    if mid in PILOT_VARIANTS:
        mission["variants"] = [PILOT_VARIANTS[mid]]
    return mission


# ---------------------------------------------------------------------------
# Mission gameplay specifications
# ---------------------------------------------------------------------------

SPECS = []


def add(**kw):
    SPECS.append(kw)


# --- INFANZIA --------------------------------------------------------------
add(id="INF-01", world="savana", route=[[1, 0]], entities=[{"id": "inf01-target", "kind": "target", "cell": [1, 0], "label": "Farfalla", "glyph": "~"}], target_note="farfalla")
add(id="INF-02", world="savana", route=[[1, 0], [2, 0]], entities=[{"id": "inf02-target", "kind": "target", "cell": [2, 0], "label": "Albero", "glyph": "T"}])
add(id="INF-03", world="savana", heading="N", route=[[0, 1], [1, 1]], entities=[{"id": "inf03-target", "kind": "target", "cell": [1, 1], "label": "Acacia", "glyph": "T"}])
add(id="INF-04", world="savana", route=[[0, 1], [0, 2]], actions={"0,2": "TOCCA"}, entity_label="Tamburo")
add(id="INF-05", world="savana", route=[[1, 0], [2, 0]], entities=[{"id": "inf05-target", "kind": "target", "cell": [2, 0], "label": "Isola", "glyph": "O"}], obstacles=[[1, 1], [2, 1], [3, 1]])
add(id="INF-06", world="savana", route=[[1, 0], [2, 0], [3, 0]], actions={"1,0": "RACCOGLI", "2,0": "RACCOGLI", "3,0": "RACCOGLI"}, entity_label="Fiore")
add(id="INF-07", world="savana", route=[[1, 0], [2, 0], [3, 0]], program="AVANTI 1\nPAUSA\nAVANTI 1\nPAUSA\nAVANTI 1", goal_extra={"reach": [3, 0], "event_counts": {"pausa": 2}})
add(id="INF-08", world="savana", spawn=[1, 0], route=[[1, 1]], actions={"1,1": "RACCOGLI"}, entity_label="Lucciola")
add(id="INF-09", world="savana", route=[[1, 0], [2, 0], [3, 0]], actions={"1,0": "TOCCA", "2,0": "TOCCA", "3,0": "TOCCA"}, entity_label="Pietra numerata")
add(id="INF-10", world="savana", heading="N", route=[[0, 1], [1, 1], [1, 2]], actions={"1,2": "SUONA"}, entity_label="Campanello")

# --- PRIMARIA 1 ------------------------------------------------------------
add(id="P1-01", world="giardino", route=[[1, 0], [2, 0], [3, 0], [4, 0]], entities=[{"id": "p101-target", "kind": "target", "cell": [4, 0], "label": "Serra", "glyph": "H"}])
add(id="P1-02", world="giardino", route=[[1, 0], [2, 0], [3, 0], [4, 0], [5, 0]], entities=[{"id": "p102-target", "kind": "target", "cell": [5, 0], "label": "Riva", "glyph": "~"}])
add(id="P1-03", world="giardino", heading="N", route=[[1, 0]], actions={"1,0": "RACCOGLI"}, entity_label="Insegna")
add(id="P1-04", world="giardino", route=[[1, 0], [1, 1]], actions={"1,0": "PRENDI", "1,1": "DEPOSITA"}, entity_label="Semi", event_counts={"deposita": 1}, tests=[{"name": "activate_instead_of_deposit", "program": "AVANTI 1\nPRENDI\nSINISTRA\nAVANTI 1\nTOCCA", "expect_success": False}])
add(id="P1-05", world="giardino", route=[[1, 0], [2, 0], [3, 0], [4, 0], [5, 0], [6, 0], [7, 0], [8, 0]], entities=[{"id": "p105-target", "kind": "target", "cell": [8, 0], "label": "Traguardo", "glyph": "F"}])
add(id="P1-06", world="giardino", spawn=[0, 2], heading="N", route=[[0, 3], [1, 3], [1, 2]], entities=[{"id": "p106-target", "kind": "target", "cell": [1, 2], "label": "Fontana", "glyph": "O"}])
add(id="P1-07", world="giardino", route=[[1, 0], [2, 0], [3, 0]], actions={"1,0": "TOCCA", "2,0": "TOCCA", "3,0": "TOCCA"}, entity_label="Piastrella")
add(id="P1-08", world="giardino", route=[[1, 0], [2, 0], [3, 0], [4, 0], [5, 0]], actions={"5,0": "APRI"}, entities=[{"id": "p108-target", "kind": "target", "cell": [5, 0], "label": "Porta 9", "glyph": "9"}], obstacles=[[4, 1], [5, 1]], entity_label="Porta")
DEBUG_REFERENCE = "AVANTI 1\nSINISTRA\nAVANTI 1\nDESTRA\nAVANTI 1\nSINISTRA\nAVANTI 1"
P109_STARTER = DEBUG_REFERENCE.replace("SINISTRA", "DESTRA", 1)
add(id="P1-09", world="giardino", route=[[1, 0], [1, 1], [2, 1], [2, 2]],
    entities=[{"id": "p109-target", "kind": "target", "cell": [2, 2], "label": "Lanterna", "glyph": "L"}],
    program=DEBUG_REFERENCE, starter_program=P109_STARTER, wrong=P109_STARTER)
add(id="P1-10", world="giardino", route=[[1, 0], [2, 0], [3, 0], [4, 0], [5, 0], [6, 0]], actions={"2,0": "ACCENDI", "5,0": "ACCENDI"}, entities=[{"id": "p110-target", "kind": "target", "cell": [6, 0], "label": "Piazza", "glyph": "P"}], entity_label="Lanterna")

# --- PRIMARIA 2 ------------------------------------------------------------
add(id="P2-01", world="officina", route=[[1, 0], [2, 0], [3, 0], [4, 0]], entities=[{"id": "p201-target", "kind": "target", "cell": [4, 0], "label": "Banco", "glyph": "B"}])
MIRROR_GRID = {"min_x": 0, "min_y": 0, "max_x": 4, "max_y": 2}
MIRROR_SPAWN = [2, 0]
P202_ROUTE = [[2, 1], [3, 1], [4, 1]]
add(id="P2-02", world="officina", grid=MIRROR_GRID, spawn=MIRROR_SPAWN, heading="N",
    route=P202_ROUTE, ordered_visits=True,
    entities=[{"id": "p202-target", "kind": "target", "cell": [4, 1], "label": "Pista a L", "glyph": "L"}])
add(id="P2-03", world="officina", route=[[1, 0], [2, 0], [3, 0], [4, 0], [5, 0]], entities=[{"id": "p203-target", "kind": "target", "cell": [5, 0], "label": "Piattaforma", "glyph": "P"}], obstacles=[[0, 1], [1, 1], [2, 1]])
add(id="P2-04", world="officina", spawn=[0, 2], heading="N", route=[[0, 3], [1, 3], [1, 2]], entities=[{"id": "p204-target", "kind": "target", "cell": [1, 2], "label": "Filo", "glyph": "F"}])
P205_ROUTE = [[2 * MIRROR_SPAWN[0] - x, y] for x, y in P202_ROUTE]
add(id="P2-05", world="officina", grid=MIRROR_GRID, spawn=MIRROR_SPAWN, heading="N",
    route=P205_ROUTE, ordered_visits=True,
    entities=[{"id": "p205-target", "kind": "target", "cell": P205_ROUTE[-1], "label": "Meta speculare", "glyph": "S"}],
    wrong=relative_program(P202_ROUTE, {}, MIRROR_SPAWN, "N"),
    tests=[{"name": "equivalent_two_cell_instruction", "program": "AVANTI 1\nSINISTRA\nAVANTI 2", "expect_success": True}])
add(id="P2-06", world="officina", route=[[1, 0], [2, 0]], entities=[{"id": "p206-target", "kind": "target", "cell": [2, 0], "label": "Cassa", "glyph": "C"}], obstacles=[[3, 0], [3, 1], [4, 0]], tests=[{"name": "longer_route_also_succeeds", "program": "AVANTI 1\nSINISTRA\nDESTRA\nAVANTI 1", "expect_success": True}])
add(id="P2-07", world="officina", grid={"min_x": 0, "min_y": 0, "max_x": 12, "max_y": 5}, route=[[1, 0], [2, 0], [3, 0], [4, 0], [5, 0], [6, 0], [7, 0], [8, 0], [9, 0], [10, 0]], entities=[{"id": "p207-target", "kind": "target", "cell": [10, 0], "label": "Sensore", "glyph": "S"}])
P208_STARTER = DEBUG_REFERENCE.replace("DESTRA", "SINISTRA").rsplit("\n", 1)[0]
add(id="P2-08", world="officina", route=[[1, 0], [1, 1], [2, 1], [2, 2]],
    entities=[{"id": "p208-target", "kind": "target", "cell": [2, 2], "label": "Meta", "glyph": "M"}],
    program=DEBUG_REFERENCE, starter_program=P208_STARTER, wrong=P208_STARTER,
    tests=[
        {"name": "replacement_only_stops_short", "program": DEBUG_REFERENCE.rsplit("\n", 1)[0], "expect_success": False},
        {"name": "append_only_goes_wrong_way", "program": P208_STARTER + "\nAVANTI 1", "expect_success": False},
    ])
add(id="P2-09", world="officina", route=[[1, 0], [1, 1]], actions={"1,0": "TOCCA", "1,1": "SUONA"}, entity_label="Pozzo")
add(id="P2-10", world="officina", route=[[1, 0], [2, 0], [3, 0]], actions={"3,0": "TOCCA"}, entity_label="Fontana")

# --- PRIMARIA 3 ------------------------------------------------------------
add(id="P3-01", world="borgo", route=[[1, 0], [2, 0], [3, 0]], entities=[{"id": "p301-target", "kind": "target", "cell": [3, 0], "label": "Fontana", "glyph": "F"}])
add(id="P3-02", world="borgo", heading="N", route=[[1, 0], [2, 0]], entities=[{"id": "p302-target", "kind": "target", "cell": [2, 0], "label": "Incrocio", "glyph": "I"}])
add(id="P3-03", world="borgo", route=[[1, 0], [2, 0], [3, 0], [4, 0], [5, 0], [6, 0]], entities=[{"id": "p303-target", "kind": "target", "cell": [6, 0], "label": "Corridoio", "glyph": "C"}], program="AVANTI 2 x3")
add(id="P3-04", world="borgo", heading="N", route=[[0, 2], [2, 2], [2, 0]], program="RIPETI x3 { AVANTI 2; DESTRA }", entities=[{"id": "p304-target", "kind": "target", "cell": [2, 0], "label": "Guardiano", "glyph": "G"}])
add(id="P3-05", world="borgo", route=[[2, 0], [4, 0], [6, 0]], actions={"2,0": "FOTO", "4,0": "FOTO", "6,0": "FOTO"}, program="RIPETI x3 { AVANTI 2; FOTO }", entity_label="Torre")
add(id="P3-06", world="borgo", heading="N", route=[], program="RIPETI x4 { AVANTI 3; DESTRA }", goal_extra={"reach": [0, 0], "trace_closed": True}, entities=[{"id": "p306-target", "kind": "target", "cell": [0, 0], "label": "Mulino", "glyph": "M"}], wrong="AVANTI 3")
add(id="P3-07", world="borgo", route=[[1, 0], [2, 0], [3, 0], [4, 0]], program="AVANTI 1 x4", entities=[{"id": "p307-target", "kind": "target", "cell": [4, 0], "label": "Corridoio", "glyph": "C"}])
add(id="P3-08", world="borgo", route=[[1, 0], [2, 0], [3, 0], [4, 0], [5, 0]], program="AVANTI (2+3)", entities=[{"id": "p308-target", "kind": "target", "cell": [5, 0], "label": "Mercato", "glyph": "M"}])
add(id="P3-09", world="borgo", heading="N", route=[[0, 2], [2, 2]], program="RIPETI x2 { AVANTI 2; DESTRA }", entities=[{"id": "p309-target", "kind": "target", "cell": [2, 2], "label": "Cantiere", "glyph": "C"}], starter_program="RIPETI x2 { AVANTI 2 DESTRA", wrong="RIPETI x2 { AVANTI 2 DESTRA", tests=[{"name": "syntax_error_fails", "program": "RIPETI x2 { AVANTI 2 DESTRA", "expect_success": False}])
add(id="P3-10", world="borgo", heading="N", route=[[2, 2]], actions={"2,2": "TOCCA"}, program="RIPETI x3 { AVANTI 2; DESTRA; SALUTA }\nDESTRA\nAVANTI 2\nTOCCA", entity_label="Porta", event_counts={"saluta": 3})

# --- PRIMARIA 4 ------------------------------------------------------------
add(id="P4-01", world="isola", grid={"min_x": 0, "min_y": 0, "max_x": 7, "max_y": 7}, route=[[2, 1]], program="VAI A (2,1)", entities=[{"id": "p401-target", "kind": "target", "cell": [2, 1], "label": "Bandiera", "glyph": "B"}])
add(id="P4-02", world="isola", route=[[3, 0], [3, 2]], program="MUOVI X +3\nMUOVI Y +2", entities=[{"id": "p402-target", "kind": "target", "cell": [3, 2], "label": "Raccolta", "glyph": "R"}], ordered_visits=True, tests=[{"name": "same_arrival_wrong_axis_order", "program": "MUOVI Y +2\nMUOVI X +3", "expect_success": False}])
add(id="P4-03", world="isola", route=[[4, 0], [4, 3]], program="MUOVI X +4\nMUOVI Y +3", entities=[{"id": "p403-target", "kind": "target", "cell": [4, 3], "label": "Punto", "glyph": "P"}], tests=[{"name": "y_then_x_also_succeeds", "program": "MUOVI Y +3\nMUOVI X +4", "expect_success": True}])
add(id="P4-04", world="isola", route=[[1, 1], [5, 1], [5, 3], [1, 3]], ordered_visits=True, entities=[{"id": "p404-target", "kind": "target", "cell": [1, 3], "label": "Vertice", "glyph": "V"}])
add(id="P4-05", world="isola", route=[], program="MUOVI X +4\nMUOVI Y +2\nMUOVI X -4\nMUOVI Y -2", goal_extra={"reach": [0, 0], "trace_closed": True, "visit_order": [[4, 0], [4, 2], [0, 2]]}, entities=[{"id": "p405-target", "kind": "target", "cell": [0, 0], "label": "Recinto", "glyph": "R"}], wrong="MUOVI X +4", tests=[{"name": "closed_but_not_target_rectangle", "program": "MUOVI X +2\nMUOVI Y +2\nMUOVI X -2\nMUOVI Y -2", "expect_success": False}])
add(id="P4-06", world="isola", route=[[2, 4], [4, 2]], ordered_visits=True, entities=[{"id": "p406-target", "kind": "target", "cell": [4, 2], "label": "Giardino", "glyph": "G"}])
add(id="P4-07", world="isola", route=[[1, 1], [3, 1], [3, 4], [5, 4]], ordered_visits=True, entities=[{"id": "p407-target", "kind": "target", "cell": [5, 4], "label": "Fermata D", "glyph": "D"}])
add(id="P4-08", world="isola", route=[[1, 0], [1, 1], [3, 1], [3, 0], [4, 0]], obstacles=[[2, 0]], entities=[{"id": "p408-target", "kind": "target", "cell": [4, 0], "label": "Uscita", "glyph": "U"}])
add(id="P4-09", world="isola", route=[[3, 0], [3, 2]], program="MUOVI X +3\nMUOVI Y +2", scale_m=2, entities=[{"id": "p409-target", "kind": "target", "cell": [3, 2], "label": "Serra", "glyph": "S"}])
add(id="P4-10", world="isola", spawn=[1, 1], route=[[1, 1], [5, 1], [4, 4], [2, 4]], program="TRACCIA (1,1)\nTRACCIA (5,1)\nTRACCIA (4,4)\nTRACCIA (2,4)\nCHIUDI", ordered_visits=True, goal_extra={"reach": [1, 1], "trace_closed": True}, entities=[{"id": "p410-target", "kind": "target", "cell": [1, 1], "label": "Museo", "glyph": "M"}], wrong="TRACCIA (1,1)\nTRACCIA (5,1)")

# --- PRIMARIA 5 ------------------------------------------------------------
P5_GRID = {"min_x": -6, "min_y": -6, "max_x": 6, "max_y": 6}
add(id="P5-01", world="centro", grid=P5_GRID, route=[[-2, 3], [3, -1]], program="VAI A (-2,3)\nVAI A (3,-1)", ordered_visits=True, entities=[{"id": "p501-target", "kind": "target", "cell": [3, -1], "label": "Sensore", "glyph": "S"}])
add(id="P5-02", world="centro", grid=P5_GRID, spawn=[4, 1], route=[], program="MUOVI X -3\nMUOVI Y +2", goal_extra={"reach": [1, 3]}, entities=[{"id": "p502-target", "kind": "target", "cell": [1, 3], "label": "Vento", "glyph": "V"}])
add(id="P5-03", world="centro", grid=P5_GRID, route=[[1, 0], [2, 0], [3, 0], [4, 0]], actions={"1,0": "RACCOGLI", "2,0": "RACCOGLI", "3,0": "RACCOGLI", "4,0": "RACCOGLI"}, program="IMPOSTA casse = 0\nRIPETI x4 { AVANTI 1; RACCOGLI; casse = casse + 1 }", vars={"casse": 4}, entity_label="Cassa")
P504_PROGRAM = "SE acqua >= 2 ALLORA { APRI } ALTRIMENTI { ASPETTA }"
add(id="P5-04", world="centro", grid=P5_GRID, initial_vars={"acqua": 3}, sensors={"acqua": 3},
    program=P504_PROGRAM, entities=[{"id": "p504-gate", "kind": "activate", "cell": [0, 0],
                                   "label": "Porta", "glyph": "P", "required": True}],
    goal_extra={"activate_all": ["p504-gate"]}, wrong="ASPETTA",
    tests=[{"name": "water_at_threshold_opens", "program": P504_PROGRAM, "expect_success": True,
            "override": {"initial_vars": {"acqua": 2}, "sensors": {"acqua": 2}}},
           {"name": "water_below_threshold_does_not_open", "program": P504_PROGRAM, "expect_success": False,
            "override": {"initial_vars": {"acqua": 1}, "sensors": {"acqua": 1}}}])
P505_PROGRAM = "SE batteria > 20 ALLORA { AVANTI 1 } ALTRIMENTI { RICARICA }"
add(id="P5-05", world="centro", grid=P5_GRID, initial_vars={"batteria": 21}, sensors={"batteria": 21},
    program=P505_PROGRAM, goal_extra={"reach": [1, 0]},
    entities=[{"id": "p505-target", "kind": "target", "cell": [1, 0], "label": "Ponte", "glyph": "P"}],
    tests=[{"name": "threshold_recharges_without_crossing", "program": P505_PROGRAM, "expect_success": True,
            "override": {"initial_vars": {"batteria": 20}, "sensors": {"batteria": 20},
                         "goal": {"reach": [0, 0], "event_counts": {"ricarica": 1}}}}])
P506_PROGRAM = "FINCHÉ acqua < 5 { VERSA 1 }"
add(id="P5-06", world="centro", grid=P5_GRID, initial_vars={"acqua": 2}, sensors={"acqua": 2},
    program=P506_PROGRAM, vars={"acqua": 5}, wrong="VERSA 1",
    tests=[{"name": "already_full_stays_full", "program": P506_PROGRAM, "expect_success": True,
            "override": {"initial_vars": {"acqua": 5}, "sensors": {"acqua": 5}, "goal": {"vars": {"acqua": 5}}}}])
add(id="P5-07", world="centro", grid=P5_GRID, initial_vars={"elenco_punti": [[-1, 2], [2, 2], [2, -2], [-1, -2]]}, route=[[-1, 2], [2, 2], [2, -2], [-1, -2]], program="PER OGNI punto IN elenco_punti { VAI A punto; FOTO }", actions={"-1,2": "FOTO", "2,2": "FOTO", "2,-2": "FOTO", "-1,-2": "FOTO"}, ordered_visits=True, entity_label="Reperto")
add(id="P5-08", world="centro", grid=P5_GRID, route=[[1, 0], [2, 0], [3, 0]], actions={"1,0": "SCANSIONA", "2,0": "SCANSIONA", "3,0": "SCANSIONA"}, program="PROCEDURA controlla { AVANTI 1; SCANSIONA }\ncontrolla() x3", entity_label="Stazione")
add(id="P5-09", world="centro", grid=P5_GRID, route=[], program="IMPOSTA x = 0\nIMPOSTA y = 0\nRIPETI x3 { x = x + 1 }\nRIPETI x2 { y = y + 1 }\nVAI A (x,y)", vars={"x": 3, "y": 2}, goal_extra={"reach": [3, 2]}, starter_program="IMPOSTA x = 0\nIMPOSTA y = 0\nRIPETI x3 { x = x + 2 }\nRIPETI x2 { y = y + 2 }\nVAI A (x,y)", wrong="IMPOSTA x = 0\nIMPOSTA y = 0\nRIPETI x3 { x = x + 2 }\nRIPETI x2 { y = y + 2 }\nVAI A (x,y)", entities=[{"id": "p509-target", "kind": "target", "cell": [3, 2], "label": "Sensore", "glyph": "S"}])
add(id="P5-10", world="centro", grid=P5_GRID, route=[[1, 1], [-1, 1], [-1, -1]], actions={"1,1": "RACCOGLI", "-1,1": "RACCOGLI", "-1,-1": "RACCOGLI"}, program="IMPOSTA consegne = 0\nPROCEDURA consegna { RACCOGLI; consegne = consegne + 1 }\nVAI A (1,1); consegna()\nVAI A (-1,1); consegna()\nVAI A (-1,-1); consegna()", vars={"consegne": 3}, entity_label="Provvista")

# --- SECONDARIA 1 ----------------------------------------------------------
add(id="S1-01", world="cittadella", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, route=[[2, 0], [4, 0], [6, 0]], actions={"2,0": "ATTIVA", "4,0": "ATTIVA", "6,0": "ATTIVA"}, program="PROCEDURA apri(x) { VAI A (x,0); ATTIVA }\napri(2)\napri(4)\napri(6)", entity_label="Cancello")
add(id="S1-02", world="cittadella", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, initial_vars={"badge_valido": True, "batteria": 40}, sensors={"batteria": 40}, program="SE badge_valido E batteria >= 30 ALLORA { APRI } ALTRIMENTI { SEGNALA }", entities=[{"id": "s102-gate", "kind": "activate", "cell": [0, 0], "label": "Porta", "glyph": "P", "required": True}], goal_extra={"activate_all": ["s102-gate"]}, wrong="SE badge_valido O batteria >= 30 ALLORA { SEGNALA } ALTRIMENTI { APRI }")
add(id="S1-03", world="cittadella", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, heading="N", route=[], program="PROCEDURA sali(n) { RIPETI n VOLTE { AVANTI 1 } }\nsali(2) x4", goal_extra={"reach": [0, 8]}, entities=[{"id": "s103-target", "kind": "target", "cell": [0, 8], "label": "Torre", "glyph": "T"}])
add(id="S1-04", world="cittadella", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, sensors={"cancello_aperto": False}, timers=[{"var": "cancello_aperto", "every": 1, "mode": "toggle"}], program="FINCHÉ NON cancello_aperto { ASPETTA 1 }\nATTRAVERSA", goal_extra={"event_counts": {"attraversa": 1}}, wrong="DESTRA")
add(id="S1-05", world="cittadella", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, program="FUNZIONE area(b, h) { RITORNA b * h }\nIMPOSTA a1 = area(2,3)\nIMPOSTA a2 = area(4,5)\nIMPOSTA a3 = area(6,2)", vars={"a1": 6, "a2": 20, "a3": 12}, wrong="IMPOSTA a1 = 6")
add(id="S1-06", world="cittadella", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, initial_vars={"x1": 2, "y1": 3, "x2": -4, "y2": 2, "x3": -1, "y3": -5, "x4": 6, "y4": -1}, program="""IMPOSTA q1 = 0
IMPOSTA q2 = 0
IMPOSTA q3 = 0
IMPOSTA q4 = 0
SE x1 > 0 E y1 > 0 ALLORA { q1 = 1 }
SE x2 < 0 E y2 > 0 ALLORA { q2 = 2 }
SE x3 < 0 E y3 < 0 ALLORA { q3 = 3 }
SE x4 > 0 E y4 < 0 ALLORA { q4 = 4 }""", vars={"q1": 1, "q2": 2, "q3": 3, "q4": 4}, wrong="IMPOSTA q1 = 1")
add(id="S1-07", world="cittadella", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, initial_vars={"misure": [-1, 101, 50]}, program="""IMPOSTA validi = 0
IMPOSTA errori = 0
PER OGNI v IN misure { SE v >= 0 E v <= 100 ALLORA { validi = validi + 1 } ALTRIMENTI { errori = errori + 1 } }""", vars={"validi": 1, "errori": 2}, wrong="IMPOSTA validi = 3")
add(id="S1-08", world="cittadella", grid={"min_x": 0, "min_y": 0, "max_x": 4, "max_y": 4}, entities=[{"id": f"s108-{x}_{y}", "kind": "activate", "cell": [x, y], "label": "Cella", "glyph": "C"} for y in range(5) for x in range(5)], program="PER y DA 0 A 4 { PER x DA 0 A 4 { VAI A (x,y); ATTIVA } }", goal_extra={"activate_all": [f"s108-{x}_{y}" for y in range(5) for x in range(5)]}, wrong="VAI A (0,0)\nATTIVA")
add(id="S1-09", world="cittadella", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, program="FUNZIONE distanzaX(a, b) { RITORNA ASS(b - a) }\nIMPOSTA d1 = distanzaX(-2,3)\nIMPOSTA d2 = distanzaX(0,0)\nIMPOSTA d3 = distanzaX(5,2)\nIMPOSTA d4 = distanzaX(-4,-1)\nIMPOSTA d5 = distanzaX(6,6)", vars={"d1": 5, "d2": 0, "d3": 3, "d4": 3, "d5": 0}, starter_program="FUNZIONE distanzaX(a, b) { RITORNA b - a }\nIMPOSTA d1 = distanzaX(-2,3)\nIMPOSTA d2 = distanzaX(0,0)\nIMPOSTA d3 = distanzaX(5,2)\nIMPOSTA d4 = distanzaX(-4,-1)\nIMPOSTA d5 = distanzaX(6,6)", wrong="FUNZIONE distanzaX(a, b) { RITORNA b - a }\nIMPOSTA d1 = distanzaX(-2,3)\nIMPOSTA d2 = distanzaX(0,0)\nIMPOSTA d3 = distanzaX(5,2)\nIMPOSTA d4 = distanzaX(-4,-1)\nIMPOSTA d5 = distanzaX(6,6)")
add(id="S1-10", world="cittadella", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, entities=[{"id": f"s110-{x}_{y}", "kind": "activate", "cell": [x, y], "label": "Settore", "glyph": "S"} for x, y in [(1, 1), (5, 1), (5, 5), (1, 5)]], program="""IMPOSTA allarmi = 0
PROCEDURA visita(x, y) { VAI A (x,y); ATTIVA }
visita(1,1)
visita(5,1)
visita(5,5)
visita(1,5)""", goal_extra={"activate_all": [f"s110-{x}_{y}" for x, y in [(1, 1), (5, 1), (5, 5), (1, 5)]], "vars": {"allarmi": 0}}, wrong="visita(1,1)")

# --- SECONDARIA 2 ----------------------------------------------------------
add(id="S2-01", world="arcipelago", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, initial_vars={"consegne": [[1, 1], [3, 1], [5, 1], [5, 3], [3, 3], [1, 3]]}, route=[[1, 1], [3, 1], [5, 1], [5, 3], [3, 3], [1, 3]], ordered_visits=True, program="PER OGNI punto IN consegne { VAI A punto; LASCIA }", actions={"1,1": "LASCIA", "3,1": "LASCIA", "5,1": "LASCIA", "5,3": "LASCIA", "3,3": "LASCIA", "1,3": "LASCIA"}, entity_label="Consegna")
S202_PROGRAM = "IMPOSTA somma = 0\nPER OGNI v IN letture { somma = somma + v }\nIMPOSTA media = somma / LUNGHEZZA(letture)"
add(id="S2-02", world="arcipelago", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8},
    initial_vars={"letture": [8, 10, 12, 9, 11]}, program=S202_PROGRAM, vars={"media": 10},
    wrong="IMPOSTA media = 0",
    tests=[{"name": "different_sample_size", "program": S202_PROGRAM, "expect_success": True,
            "override": {"initial_vars": {"letture": [2, 4]}, "goal": {"vars": {"media": 3}}}}])
add(id="S2-03", world="arcipelago", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, initial_vars={"punti": [[1, 2], [3, 1], [4, 3]]}, program="IMPOSTA scalati = []\nPER OGNI p IN punti { AGGIUNGI(scalati, [p.x * 2, p.y * 2]) }", vars={"scalati": [[2, 4], [6, 2], [8, 6]]}, wrong="IMPOSTA scalati = []")
S204_PROGRAM = """IMPOSTA minimo = lunghezze[0]
IMPOSTA indice = 0
PER i DA 0 A LUNGHEZZA(lunghezze) - 1 { SE lunghezze[i] < minimo ALLORA { minimo = lunghezze[i]; indice = i } }"""
add(id="S2-04", world="arcipelago", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8},
    initial_vars={"lunghezze": [7, 4, 9, 3, 6]}, program=S204_PROGRAM,
    vars={"minimo": 3, "indice": 3}, wrong="IMPOSTA minimo = 7",
    tests=[{"name": "first_minimum_on_tie", "program": S204_PROGRAM, "expect_success": True,
            "override": {"initial_vars": {"lunghezze": [9, 2, 5, 2]}, "goal": {"vars": {"minimo": 2, "indice": 1}}}}])


def wall_matrix(width, height, obstacles):
    """Row y (bottom to top), then column x; True means blocked."""
    blocked = {tuple(cell) for cell in obstacles}
    return [[(x, y) in blocked for x in range(width)] for y in range(height)]


DIRECTIONS = [[1, 0], [-1, 0], [0, 1], [0, -1]]
IS_FREE = """FUNZIONE libera(x, y) {
  SE y < 0 O y >= LUNGHEZZA(muri) ALLORA { RITORNA FALSO }
  SE x < 0 O x >= LUNGHEZZA(muri[y]) ALLORA { RITORNA FALSO }
  RITORNA NON muri[y][x]
}"""
S205_OBSTACLES = [[2, 0], [4, 1], [1, 3], [3, 3]]
S205_PROGRAM = IS_FREE + """
IMPOSTA sopra_libera = libera(sonda.x, sonda.y + 1)
IMPOSTA sotto_libera = libera(sonda.x, sonda.y - 1)
IMPOSTA numero_vicini = 0
PER OGNI delta IN direzioni {
  SE libera(sonda.x + delta.x, sonda.y + delta.y) ALLORA { numero_vicini = numero_vicini + 1 }
}"""


def matrix_inputs(obstacles, probe):
    return {"muri": wall_matrix(6, 6, obstacles), "sonda": probe, "direzioni": DIRECTIONS}


add(id="S2-05", world="arcipelago", grid={"min_x": 0, "min_y": 0, "max_x": 5, "max_y": 5},
    obstacles=S205_OBSTACLES, initial_vars=matrix_inputs(S205_OBSTACLES, [2, 1]),
    entities=[{"id": "s205-probe", "kind": "target", "cell": [2, 1], "label": "Cella da osservare", "glyph": "?"}],
    program=S205_PROGRAM, vars={"sopra_libera": True, "sotto_libera": False, "numero_vicini": 3},
    wrong=S205_PROGRAM.replace("muri[y][x]", "muri[x][y]"),
    tests=[{"name": "matrix_edge_probe", "program": S205_PROGRAM, "expect_success": True, "override": {
        "initial_vars": matrix_inputs(S205_OBSTACLES, [0, 0]),
        "goal": {"vars": {"sopra_libera": True, "sotto_libera": False, "numero_vicini": 2}},
        "entities": [],
    }}])
S206_PROGRAM = "SE carica_percentuale < 70 ALLORA { RICARICA } ALTRIMENTI { SEGNALA }"
add(id="S2-06", world="arcipelago", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8},
    initial_vars={"carica_percentuale": 60}, sensors={"carica_percentuale": 60},
    program=S206_PROGRAM, goal_extra={"event_counts": {"ricarica": 1}},
    wrong="SE carica_percentuale < 70 ALLORA { SEGNALA } ALTRIMENTI { RICARICA }",
    tests=[{"name": "at_threshold_reports", "program": S206_PROGRAM, "expect_success": True,
            "override": {"initial_vars": {"carica_percentuale": 70}, "sensors": {"carica_percentuale": 70},
                         "goal": {"event_counts": {"segnala": 1}}}}])
S207_PROGRAM = """IMPOSTA limite = LUNGHEZZA(pesi) - 2
SE limite >= 0 ALLORA {
  PER i DA 0 A limite {
    PER j DA 0 A limite { SE pesi[j] > pesi[j + 1] ALLORA { SCAMBIA(pesi, j, j + 1) } }
  }
}"""
add(id="S2-07", world="arcipelago", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8},
    initial_vars={"pesi": [5, 2, 4, 1, 3]}, program=S207_PROGRAM, vars={"pesi": [1, 2, 3, 4, 5]},
    wrong="IMPOSTA pesi = [5,2,4,1,3]",
    tests=[{"name": "different_length_preserves_duplicates", "program": S207_PROGRAM, "expect_success": True,
            "override": {"initial_vars": {"pesi": [4, 1, 1]}, "goal": {"vars": {"pesi": [1, 1, 4]}}}}])
add(id="S2-08", world="arcipelago", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, initial_vars={"rotte": [["A", 8, 4], ["B", 6, 7], ["C", 9, 3]], "scelta": "C"}, program="""IMPOSTA scelta = "Nessuna"
IMPOSTA migliore = 999
PER OGNI r IN rotte { SE r[2] <= 5 E r[1] < migliore ALLORA { migliore = r[1]; scelta = r[0] } }""", vars={"scelta": "A", "migliore": 8}, wrong="IMPOSTA scelta = \"B\"")
S209_PROGRAM = """IMPOSTA somma = 0
IMPOSTA conteggio = 0
PER OGNI d IN distanze { SE d != NULLO ALLORA { somma = somma + d; conteggio = conteggio + 1 } }
IMPOSTA media = NULLO
SE conteggio > 0 ALLORA { media = somma / conteggio }"""
add(id="S2-09", world="arcipelago", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8},
    initial_vars={"distanze": [4, 0, None, 6]}, program=S209_PROGRAM,
    vars={"media": 3.3333333, "conteggio": 3}, wrong="IMPOSTA media = 2.5",
    tests=[{"name": "all_values_missing", "program": S209_PROGRAM, "expect_success": True,
            "override": {"initial_vars": {"distanze": [None, None]}, "goal": {"vars": {"media": None, "conteggio": 0}}}}])
add(id="S2-10", world="arcipelago", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, initial_vars={"navi": [["N1", 3, 20], ["N2", 4, 25], ["N3", 2, 15]]}, program="""IMPOSTA consegne = 0
IMPOSTA energia = 0
PER OGNI n IN navi { consegne = consegne + n[1]; energia = energia + n[2] }
IMPOSTA test_ok = VERO""", vars={"consegne": 9, "energia": 60, "test_ok": True}, wrong="IMPOSTA consegne = 0")

# --- SECONDARIA 3 ----------------------------------------------------------
add(id="S3-01", world="metropoli", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, program="""IMPOSTA stato = "CHIUSO"
SE stato == "CHIUSO" ALLORA { stato = "IN_MOVIMENTO" }
SE stato == "IN_MOVIMENTO" ALLORA { stato = "APERTO" }""", vars={"stato": "APERTO"}, wrong="IMPOSTA stato = \"CHIUSO\"")
add(id="S3-02", world="metropoli", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, program="""IMPOSTA passaggi = 0
IMPOSTA collisioni = 0
PER t DA 1 A 10 { SE t % 2 == 0 ALLORA { passaggi = passaggi + 1 } ALTRIMENTI { collisioni = collisioni + 0 } }""", vars={"passaggi": 5, "collisioni": 0}, wrong="IMPOSTA passaggi = 0")
add(id="S3-03", world="metropoli", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, initial_vars={"archi": [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 6], [0, 6], [2, 6]]}, program="""IMPOSTA nodi = 7
IMPOSTA numero_archi = LUNGHEZZA(archi)
IMPOSTA somma_gradi = 0
PER OGNI a IN archi { somma_gradi = somma_gradi + 2 }""", vars={"nodi": 7, "numero_archi": 8, "somma_gradi": 16}, wrong="IMPOSTA nodi = 8")
BFS_SEARCH = IS_FREE + """
IMPOSTA coda = [0]
IMPOSTA visitati = [partenza]
IMPOSTA padri = [-1]
IMPOSTA arrivo = -1
FINCHÉ NON VUOTA(coda) E arrivo < 0 {
  IMPOSTA indice = ESTRAI(coda)
  IMPOSTA cella = visitati[indice]
  SE cella == meta ALLORA { arrivo = indice } ALTRIMENTI {
    PER OGNI delta IN direzioni {
      IMPOSTA vicino = [cella.x + delta.x, cella.y + delta.y]
      SE libera(vicino.x, vicino.y) E NON CONTIENE(visitati, vicino) ALLORA {
        AGGIUNGI(coda, LUNGHEZZA(visitati))
        AGGIUNGI(visitati, vicino)
        AGGIUNGI(padri, indice)
      }
    }
  }
}
IMPOSTA inverso = []
IMPOSTA distanza = -1
FINCHÉ arrivo >= 0 {
  AGGIUNGI(inverso, visitati[arrivo])
  distanza = distanza + 1
  arrivo = padri[arrivo]
}"""
BFS_PROGRAM = BFS_SEARCH + """
IMPOSTA passo = LUNGHEZZA(inverso) - 2
FINCHÉ passo >= 0 {
  VAI A inverso[passo]
  passo = passo - 1
}"""


def bfs_map(obstacles, meta, distance, *, required_cells=None):
    goal = {"reach": meta if distance >= 0 else [0, 0], "vars": {"distanza": distance}}
    if required_cells:
        goal["visit_order"] = required_cells
    return {
        "grid": {"min_x": 0, "min_y": 0, "max_x": 3, "max_y": 3},
        "obstacles": obstacles,
        "initial_vars": {"muri": wall_matrix(4, 4, obstacles), "partenza": [0, 0],
                         "meta": meta, "direzioni": DIRECTIONS},
        "entities": [{"id": "s304-target", "kind": "target", "cell": meta, "label": "Uscita", "glyph": "U"}],
        "goal": goal,
    }


BFS_BASE = bfs_map([[1, 0], [2, 1]], [3, 1], 6)
BFS_DETOUR = bfs_map([[1, 0], [1, 1], [1, 2]], [3, 0], 9, required_cells=[[1, 3]])
BFS_UNREACHABLE = bfs_map([[1, 0], [0, 1]], [3, 1], -1)
add(id="S3-04", world="metropoli", program=BFS_PROGRAM, wrong=BFS_SEARCH,
    goal_extra=BFS_BASE["goal"], **{k: v for k, v in BFS_BASE.items() if k != "goal"},
    tests=[
        {"name": "alternate_shortest_path", "program": BFS_PROGRAM, "expect_success": True,
         "override": {**BFS_BASE, "initial_vars": {**BFS_BASE["initial_vars"], "direzioni": list(reversed(DIRECTIONS))}}},
        {"name": "detour_through_gap", "program": BFS_PROGRAM, "expect_success": True, "override": BFS_DETOUR},
        {"name": "blocked_direct_route", "program": "IMPOSTA distanza = 9\nVAI A (3,0)",
         "expect_success": False, "override": BFS_DETOUR},
        {"name": "unreachable_stays_at_start", "program": BFS_PROGRAM, "expect_success": True, "override": BFS_UNREACHABLE},
    ])
add(id="S3-05", world="metropoli", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, initial_vars={"oggetti": [["A", 5, 2, 4], ["B", 3, 1, 2], ["C", 2, 3, 5]]}, program="""IMPOSTA scelta = "Nessuno"
IMPOSTA migliore = -999
PER OGNI o IN oggetti { IMPOSTA punteggio = 2 * o[1] - o[2] - o[3]; SE punteggio > migliore ALLORA { migliore = punteggio; scelta = o[0] } }""", vars={"scelta": "A", "migliore": 4}, wrong="IMPOSTA scelta = \"B\"")
add(id="S3-06", world="metropoli", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, program="""IMPOSTA consegne = 3
IMPOSTA collisioni = 0
IMPOSTA turni = 6""", vars={"consegne": 3, "collisioni": 0}, wrong="IMPOSTA collisioni = 1")
add(id="S3-07", world="metropoli", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, program="""IMPOSTA nodi10 = 10 * 10
IMPOSTA nodi20 = 20 * 20
IMPOSTA nodi40 = 40 * 40""", vars={"nodi10": 100, "nodi20": 400, "nodi40": 1600}, wrong="IMPOSTA nodi10 = 10")
add(id="S3-08", world="metropoli", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, program="""IMPOSTA test_superati = 0
RIPETI x8 { test_superati = test_superati + 1 }""", vars={"test_superati": 8}, wrong="IMPOSTA test_superati = 0")
# Repeatedly remove modules with no dependencies among the surviving modules.
# A nonempty fixed point has a directed cycle; it can also contain modules
# that merely depend on a cycle, so report a Boolean, not a count.
CYCLE_PROGRAM = """IMPOSTA restanti = []
SE NON VUOTA(dipendenze) ALLORA {
  PER i DA 0 A LUNGHEZZA(dipendenze) - 1 { AGGIUNGI(restanti, i) }
}
IMPOSTA cambiato = VERO
FINCHÉ cambiato E NON VUOTA(restanti) {
  IMPOSTA prossimi = []
  PER OGNI modulo IN restanti {
    IMPOSTA bloccato = FALSO
    PER OGNI richiesto IN dipendenze[modulo] {
      PER OGNI candidato IN restanti {
        SE candidato == richiesto ALLORA { bloccato = VERO }
      }
    }
    SE bloccato ALLORA { AGGIUNGI(prossimi, modulo) }
  }
  cambiato = LUNGHEZZA(prossimi) < LUNGHEZZA(restanti)
  restanti = prossimi
}
IMPOSTA ciclo_presente = NON VUOTA(restanti)"""


def cycle_fixture(name, dipendenze, expected, program=CYCLE_PROGRAM, succeeds=True):
    return {"name": name, "program": program, "expect_success": succeeds,
            "override": {"initial_vars": {"dipendenze": dipendenze},
                         "goal": {"vars": {"ciclo_presente": expected}}}}


add(id="S3-09", world="metropoli", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8},
    initial_vars={"dipendenze": [[1, 2], [2], []]}, program=CYCLE_PROGRAM,
    vars={"ciclo_presente": False}, wrong="IMPOSTA ciclo_presente = VERO",
    tests=[
        cycle_fixture("self_cycle", [[0]], True),
        cycle_fixture("two_module_cycle", [[1], [0]], True),
        cycle_fixture("three_module_cycle", [[1], [2], [0]], True),
        cycle_fixture("disconnected_cycle_with_acyclic_branch", [[1], [], [3], [4], [2]], True),
        cycle_fixture("three_module_cycle_false_negative", [[1], [2], [0]], True, "IMPOSTA ciclo_presente = FALSO", False),
    ])
add(id="S3-10", world="metropoli", grid={"min_x": 0, "min_y": 0, "max_x": 8, "max_y": 8}, program="""IMPOSTA consegne = 3
IMPOSTA collisioni = 0
IMPOSTA test_superati = 10
IMPOSTA energia = 12""", vars={"consegne": 3, "collisioni": 0, "test_superati": 10}, min_vars={"energia": 0}, wrong="IMPOSTA consegne = 2")


def practice(title, instruction, target, starter, reference, alternative):
    return {
        "id": "pratica",
        "title": title,
        "narrative": instruction,
        "coding_goal": instruction,
        "narration_line": instruction,
        "success_text": "Hai raggiunto la nuova meta. Confronta il percorso con quello di partenza.",
        "extension": "",
        "goal": {"reach": target},
        "entities": [{"id": "pratica-meta", "kind": "target", "cell": target, "label": "Nuova meta", "glyph": "M"}],
        "starter_program": starter,
        "reference_program": reference,
        "tests": [
            {"name": "partial_program_fails", "program": starter, "expect_success": False},
            {"name": "another_solution_succeeds", "program": alternative, "expect_success": True},
        ],
    }


PILOT_VARIANTS = {
    "P1-01": practice("Tre passi nel giardino",
                      "La meta è vicina. Completa la sequenza perché Nilo percorra tre celle.",
                      [3, 0], "AVANTI\nAVANTI", "AVANTI 3", "AVANTI 2\nAVANTI"),
    "P4-01": practice("L'altra coppia",
                      "La nuova meta è in (1, 2). Parti con il primo spostamento e aggiungi quello che manca.",
                      [1, 2], "MUOVI X +1", "MUOVI X +1\nMUOVI Y +2", "VAI A (1,2)"),
}


def main():
    catalog = json.loads((MISSIONS / "source_catalog.json").read_text(encoding="utf-8"))
    by_id = {s["id"]: s for s in SPECS}
    assert len(by_id) == 90, f"expected 90 specs, got {len(by_id)}"
    assert set(by_id) == set(catalog), (set(catalog) - set(by_id), set(by_id) - set(catalog))
    WORLDS.mkdir(parents=True, exist_ok=True)
    # write worlds
    for wid, w in WORLD_DEFS.items():
        info = dict(w)
        info["id"] = wid
        info["max_x"] = 9
        info["max_y"] = 7
        info["mission_ids"] = [m["id"] for m in SPECS if m["world"] == wid]
        (WORLDS / f"{wid}.json").write_text(json.dumps(info, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    # clean generated missions (keep source_catalog.json)
    for p in MISSIONS.glob("*.*"):
        if p.name != "source_catalog.json":
            p.unlink()
    for spec in SPECS:
        world = WORLD_DEFS[spec["world"]]
        mission = build(spec, catalog, {**world, "id": spec["world"]})
        (MISSIONS / f"{mission['id']}.json").write_text(
            json.dumps(mission, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
        )
    print(f"generated {len(SPECS)} missions in {MISSIONS}")


if __name__ == "__main__":
    main()
