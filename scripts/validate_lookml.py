"""Offline LookML checks, since a Looker instance is not free.

Parses every view, the model and the dashboard, then checks:
- each view has exactly one primary key
- every ${field} reference inside a view points to a field that exists
- every explore names a view that exists
- every dashboard field, pivot, filter and listen target exists
Exits 1 with a list of problems if anything fails.
"""
import re
import sys
from pathlib import Path

import lkml
import yaml

ROOT = Path(__file__).resolve().parents[1] / "lookml"
TIMEFRAME_REF = re.compile(r"\$\{(\w+)\}")


def field_names(view):
    names = set()
    for d in view.get("dimensions", []) + view.get("measures", []):
        names.add(d["name"])
    for g in view.get("dimension_groups", []):
        for tf in g.get("timeframes", ["date"]):
            names.add(f"{g['name']}_{tf}")
    return names


def load_views(root=ROOT):
    views = {}
    for f in sorted((root / "views").glob("*.view.lkml")):
        for v in lkml.load(f.read_text())["views"]:
            views[v["name"]] = v
    return views


def check(root=ROOT):
    problems = []
    views = load_views(root)
    fields = {name: field_names(v) for name, v in views.items()}

    for name, v in views.items():
        dims = v.get("dimensions", [])
        pks = [d["name"] for d in dims if d.get("primary_key") == "yes"]
        if len(pks) != 1:
            problems.append(f"view {name}: expected 1 primary key, found {len(pks)}")
        raw = {d["name"] for d in dims + v.get("measures", [])}
        raw |= {g["name"] for g in v.get("dimension_groups", [])}
        for item in dims + v.get("measures", []) + v.get("dimension_groups", []):
            for ref in TIMEFRAME_REF.findall(item.get("sql", "")):
                if ref != "TABLE" and ref not in raw and ref not in fields[name]:
                    problems.append(f"{name}.{item['name']}: unknown ref ${{{ref}}}")

    model = lkml.load((root / "experiment.model.lkml").read_text())
    for e in model.get("explores", []):
        base = e.get("from", e["name"])
        if base not in views:
            problems.append(f"explore {e['name']}: no view {base}")

    def known(ref):
        view, _, fld = ref.partition(".")
        return view in fields and fld in fields[view]

    for f in (root / "dashboards").glob("*.dashboard.lookml"):
        for dash in yaml.safe_load(f.read_text()):
            for flt in dash.get("filters", []):
                if not known(flt["field"]):
                    problems.append(f"dashboard filter {flt['name']}: unknown {flt['field']}")
            for el in dash.get("elements", []):
                refs = el.get("fields", []) + el.get("pivots", [])
                refs += list(el.get("listen", {}).values())
                for ref in refs:
                    if not known(ref):
                        problems.append(f"tile {el['name']}: unknown field {ref}")
    return problems


if __name__ == "__main__":
    found = check()
    for p in found:
        print("FAIL", p)
    print("LookML OK" if not found else f"{len(found)} problem(s)")
    sys.exit(1 if found else 0)
