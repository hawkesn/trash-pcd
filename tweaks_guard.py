#!/usr/bin/env python3
"""Fail when an upstream op touches anything our tweaks/*.sql name.

Profilarr gives no signal when an upstream op changes a value a tweak sets: an unguarded tweak silently
wins, a value-guarded one silently stops applying. This guard is the signal. The sync-upstream workflow
runs it before `gh repo sync`; exit 1 fails the job (GitHub emails the failure) and the sync does not run.

  tweaks_guard.py --tweaks tweaks --base HEAD --head FETCH_HEAD        # ops added or changed upstream
  tweaks_guard.py --tweaks tweaks --ops <dir of op .sql files>         # same check on a directory

Entities are the string literals of the tweak files (profile names, CF names). An op statement touches
one when it carries that literal. A statement on quality_profile_custom_formats that is pinned to named
CFs counts only when one of those CFs is an entity and its profile is one the tweaks name, so adding an
unrelated CF to a profile we tweak, or re-scoring a CF we tweak on a profile we do not, does not fail the job. An op statement on radarr_/sonarr_quality_definitions that names a definition set a
tweak edits (the size ceilings) also counts. Literals that are schema words, quality names, or long text (regexes, descriptions)
are not entities. After reviewing a failure, sync by hand (`gh repo sync`); the ops are then no longer
newer than the fork's head and the next run is green.
"""
import argparse
import re
import subprocess
import sys
from pathlib import Path

QPCF = "quality_profile_custom_formats"
NOT_ENTITIES = {
    "radarr", "sonarr", "all", "any", "simple", "must", "only", "not", "original", "bluray", "bluray_raw",
    "br-disk", "bluray-1080p remux", "bluray-1080p", "bluray-2160p remux", "bluray-2160p", "bluray-480p",
    "bluray-576p", "bluray-720p", "cam", "dvd", "dvd-r", "dvdscr", "hdtv-1080p", "hdtv-2160p", "hdtv-480p",
    "hdtv-720p", "regional", "raw-hd", "remux-1080p", "remux-2160p", "sdtv", "telecine", "telesync",
    "unknown", "webdl-1080p", "webdl-2160p", "webdl-480p", "webdl-720p", "webrip-1080p", "webrip-2160p",
    "webrip-480p", "webrip-720p", "workprint", "web 480p", "web 720p", "web 1080p", "web 2160p",
    "remux 1080p", "release_title", "release_group", "source", "resolution", "language", "edition",
    "indexer_flag", "quality_modifier", "release_type",
}
LITERAL = re.compile(r"'((?:[^']|'')*)'")


def split_statements(sql):
    """Statements of an SQL text, comments removed, split on ';' outside quotes."""
    out, cur, i, q = [], [], 0, False
    while i < len(sql):
        c = sql[i]
        if q:
            cur.append(c)
            if c == "'":
                if sql[i + 1:i + 2] == "'":
                    cur.append("'")
                    i += 1
                else:
                    q = False
        elif c == "'":
            q = True
            cur.append(c)
        elif c == "-" and sql[i + 1:i + 2] == "-":
            while i < len(sql) and sql[i] != "\n":
                i += 1
            continue
        elif c == ";":
            out.append("".join(cur).strip())
            cur = []
        else:
            cur.append(c)
        i += 1
    out.append("".join(cur).strip())
    return [s for s in out if s]


def literals(stmt):
    return [m.replace("''", "'") for m in LITERAL.findall(stmt)]


def target_table(stmt):
    m = re.match(r"(?:INSERT(?:\s+OR\s+\w+)?\s+INTO|UPDATE|DELETE\s+FROM)\s+\"?(\w+)", stmt, re.I)
    return m.group(1).lower() if m else None


def entity_literals(stmt):
    """Literals of a tweak statement that can be entity names. A statement that defines a CF, regex or profile
    carries free text after the name (patterns, descriptions); only the name and any `name = '...'` source count."""
    lits = literals(stmt)
    if target_table(stmt) in ("regular_expressions", "custom_formats", "quality_profiles") and lits:
        sources = [m.replace("''", "'") for m in re.findall(r"\bname\s*=\s*'((?:[^']|'')*)'", stmt)]
        return [lits[0]] + sources
    return lits


def entities(tweak_texts):
    """Entity names from the text of every tweak file."""
    found = set()
    for text in tweak_texts:
        for stmt in split_statements(text):
            for lit in entity_literals(stmt):
                if (not lit or len(lit) > 100 or "\\" in lit or "(?" in lit or lit.lstrip("-").isdigit()
                        or lit.lower() in NOT_ENTITIES):
                    continue
                found.add(lit)
    return found


def _csv(s):
    parts, cur, q = [], [], False
    for c in s:
        if c == "'":
            q = not q
        if c == "," and not q:
            parts.append("".join(cur).strip())
            cur = []
        else:
            cur.append(c)
    parts.append("".join(cur).strip())
    return parts


def _keyed(stmt, column):
    """Literals compared to `column` with = or IN, and literals at its position in INSERT ... VALUES / SELECT."""
    names = set()
    for m in re.finditer(r"\"?%s\"?\s*=\s*'((?:[^']|\'\')*)'" % column, stmt, re.I):
        names.add(m.group(1).replace("''", "'"))
    for m in re.finditer(r"\"?%s\"?\s+IN\s*\(([^)]*)\)" % column, stmt, re.I):
        names.update(literals(m.group(1)))
    ins = re.match(r"INSERT(?:\s+OR\s+\w+)?\s+INTO\s+\"?\w+\"?\s*\(([^)]*)\)\s*(VALUES|SELECT)\s*(.*)$", stmt, re.I | re.S)
    if ins:
        cols = [c.strip().strip('"').lower() for c in ins.group(1).split(",")]
        if column in cols:
            pos = cols.index(column)
            if ins.group(2).upper() == "VALUES":
                rows = re.findall(r"\(([^()]*(?:'[^']*'[^()]*)*)\)", ins.group(3))
            else:
                rows = [re.split(r"\bFROM\b|\bWHERE\b", ins.group(3), maxsplit=1, flags=re.I)[0]]
            for row in rows:
                vals = _csv(row)
                if pos < len(vals) and vals[pos].startswith("'"):
                    names.add(vals[pos][1:-1].replace("''", "'"))
    return names


def refs(stmt):
    """(profile names, CF names) a statement is pinned to by column; either set may be empty."""
    profiles = _keyed(stmt, "quality_profile_name")
    if "quality_profiles" in stmt.lower():
        profiles |= _keyed(stmt, "name")
    return profiles, _keyed(stmt, "custom_format_name")


def tweak_profiles(tweak_texts):
    found = set()
    for text in tweak_texts:
        for stmt in split_statements(text):
            found |= refs(stmt)[0]
    return found


def definition_sets(tweak_texts):
    """{(table, set name)} for the quality-definition sets the tweaks edit (e.g. radarr_quality_definitions, 'Radarr')."""
    found = set()
    for text in tweak_texts:
        for stmt in split_statements(text):
            table = target_table(stmt)
            if table and table.endswith("_quality_definitions"):
                found |= {(table, n) for n in _keyed(stmt, "name")}
    return found


def touching(op_sql, ents, profiles=None, definitions=frozenset()):
    """Entities an op text touches, as a sorted list of (entity, statement excerpt). `profiles` are the
    profiles the tweaks name (None = unknown: every profile counts)."""
    hits = {}
    for stmt in split_statements(op_sql):
        table = target_table(stmt)
        if table and table.endswith("_quality_definitions"):
            for name in sorted(_keyed(stmt, "name")):
                if (table, name) in definitions:
                    hits.setdefault(f"{name} ({table})", " ".join(stmt.split())[:160])
        lits = {x for x in literals(stmt) if x in ents}
        if not lits:
            continue
        if target_table(stmt) == QPCF:
            p, c = refs(stmt)
            if c:
                lits &= c
                if p and profiles is not None and not p & profiles:
                    lits = set()
            elif p:
                lits &= p
        for name in lits:
            hits.setdefault(name, " ".join(stmt.split())[:160])
    return sorted(hits.items())


def check(tweak_texts, op_texts):
    """{op file name: [(entity, excerpt), ...]} for every op that touches an entity."""
    ents = entities(tweak_texts)
    profiles = tweak_profiles(tweak_texts)
    definitions = definition_sets(tweak_texts)
    report = {}
    for name, text in op_texts.items():
        hit = touching(text, ents, profiles, definitions)
        if hit:
            report[name] = hit
    return report


def git(*args):
    return subprocess.run(["git", *args], check=True, capture_output=True, text=True).stdout


def upstream_ops(base, head):
    """{path: text} of op files added or changed on `head` since the merge base with `base`. A deleted or
    renamed op cannot be read, so it is returned with the text None and counts as a hit."""
    mb = git("merge-base", base, head).strip()
    out = {}
    for line in git("diff", "--name-status", "--no-renames", mb, head, "--", "ops").splitlines():
        status, path = line.split("\t", 1)
        out[path] = None if status.startswith("D") else git("show", f"{head}:{path}")
    return out


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--tweaks", default="tweaks", type=Path)
    ap.add_argument("--base", help="fork head ref")
    ap.add_argument("--head", help="upstream ref")
    ap.add_argument("--ops", type=Path, help="directory of op .sql files (instead of --base/--head)")
    a = ap.parse_args(argv)
    files = sorted(a.tweaks.glob("*.sql"))
    # Profilarr orders tweaks by /^(\d+)\./ (a dot, not a dash). Any other name gets no order and runs in
    # directory order, so a tweak that needs an earlier one can fail the whole cache build.
    badnames = [p.name for p in files if not re.match(r"\d+\.", p.name)]
    if badnames:
        print(f"BAD TWEAK NAME (must be NNNN.name.sql): {', '.join(badnames)}")
        return 1
    tweak_texts = [p.read_text() for p in files]
    if a.ops:
        ops = {p.name: p.read_text() for p in sorted(a.ops.glob("*.sql"))}
    elif a.base and a.head:
        ops = upstream_ops(a.base, a.head)
    else:
        ap.error("give --ops, or --base and --head")
    unreadable = sorted(n for n, t in ops.items() if t is None)
    report = check(tweak_texts, {n: t for n, t in ops.items() if t is not None})
    print(f"{len(tweak_texts)} tweak files, {len(entities(tweak_texts))} entities, {len(ops)} upstream ops to check")
    for name in unreadable:
        print(f"TOUCHES {name}: deleted upstream, cannot inspect")
    for name, hits in report.items():
        for ent, excerpt in hits:
            print(f"TOUCHES {name}: {ent!r} in: {excerpt}")
    if unreadable or report:
        print("Upstream changed something a tweak names. Review, adjust tweaks/ if needed, then sync by hand.")
        return 1
    print("No upstream op touches a tweak entity.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
