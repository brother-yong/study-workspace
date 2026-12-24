"""Build a study workspace from the bundled template and the student's interview answers.

Usage:
  python setup_workspace.py --answers answers.json --target "<workspace folder>"
  python setup_workspace.py --selftest

Never overwrites an existing file. Prints what it created and what it skipped.
"""
import argparse
import datetime
import json
import re
import shutil
import sys
import tempfile
from pathlib import Path

ASSETS = Path(__file__).resolve().parent.parent / "assets" / "workspace"
BAD_CHARS = re.compile(r'[\\/:*?"<>|]')


def clean(text):
    return " ".join(BAD_CHARS.sub(" ", text).split())


def folder_name(m):
    code, name = m.get("code", "").strip(), clean(m["name"])
    return f"{code} - {name}" if code else name


def label(m):
    return m.get("code", "").strip() or clean(m["name"])


def copy_tree(src, dst, created, skipped):
    for f in sorted(src.rglob("*")):
        out = dst / f.relative_to(src)
        if f.is_dir():
            out.mkdir(parents=True, exist_ok=True)
        elif out.exists():
            skipped.append(str(out))
        else:
            out.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(f, out)
            created.append(str(out))


def write_new(path, text, created, skipped):
    if path.exists():
        skipped.append(str(path))
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")
    created.append(str(path))


def fill(path, key, value):
    if path.exists():
        text = path.read_text(encoding="utf-8")
        if key in text:
            path.write_text(text.replace(key, value), encoding="utf-8")


def profile_text(a, today):
    g = lambda k: (str(a.get(k) or "").strip() or "not given")
    mods = "\n".join(f"- {folder_name(m)}" for m in a["modules"])
    return f"""# Student profile

Written by the study-workspace setup on {today}. Every role reads this file. Edit it when anything
changes; it is the only place personal details live.

| Item | Value |
|---|---|
| Name (how to address the student) | {g('name')} |
| University | {g('university')} |
| Course or major | {g('course')} |
| English variety | {str(a.get('language') or '').strip() or 'British English'} |
| Default referencing style | {g('citation_style')} |
| Cover page | {g('cover_page')} |
| Own writing samples | {g('writing_samples')} |
| Python command on this machine | {g('python')} |

## Modules this semester

{mods}

## Standing notes from the student

{g('notes')}
"""


def build(answers, target):
    if not answers.get("modules"):
        raise SystemExit("No modules given. Ask the student for at least one module.")
    target.mkdir(parents=True, exist_ok=True)
    today = datetime.date.today().strftime("%d %B %Y").lstrip("0")
    created, skipped = [], []

    copy_tree(ASSETS, target, created, skipped)
    write_new(target / ".claude" / "student-profile.md", profile_text(answers, today), created, skipped)

    template = target / "Modules" / "TEMPLATE"
    rows = []
    for m in answers["modules"]:
        mod_dir = target / "Modules" / folder_name(m)
        lab = label(m)
        if mod_dir.exists():
            skipped.append(str(mod_dir))
        else:
            copy_tree(template, mod_dir, created, skipped)
            expert = mod_dir / "TEMPLATE Module Expert.md"
            text = expert.read_text(encoding="utf-8").replace("TEMPLATE", lab, 1)
            (mod_dir / f"{lab} Module Expert.md").write_text(text, encoding="utf-8")
            expert.unlink()
        rows.append(f"| {folder_name(m)} | [[{lab} Lecture Notes]] | [[{lab} Module Expert]] |")

    fill(target / "Workflow.md", "{{MODULE_ROWS}}", "\n".join(rows))
    fill(target / "Tracker.md", "{{TODAY}}", today)

    print(f"Created {len(created)} files in {target}")
    for s in skipped:
        print(f"Skipped (already exists): {s}")
    return created, skipped


def selftest():
    with tempfile.TemporaryDirectory() as tmp:
        t = Path(tmp) / "ws"
        a = {"name": "Test", "modules": [{"code": "ABC1001", "name": "Intro: Testing"}, {"name": "No Code"}, {"name": "Stats / Data"}]}
        build(a, t)
        assert (t / ".claude" / "student-profile.md").exists()
        assert (t / "Modules" / "ABC1001 - Intro Testing" / "ABC1001 Module Expert.md").exists()
        assert (t / "Modules" / "Stats Data" / "Stats Data Module Expert.md").exists()
        assert (t / "Modules" / "No Code" / "Slides").is_dir()
        assert (t / "Modules" / "No Code" / "Assignment").is_dir()
        assert "| British English |" in (t / ".claude" / "student-profile.md").read_text(encoding="utf-8")
        assert not (t / "Modules" / "No Code" / "TEMPLATE Module Expert.md").exists()
        assert "{{MODULE_ROWS}}" not in (t / "Workflow.md").read_text(encoding="utf-8")
        _, skipped = build(a, t)  # second run must not overwrite anything
        assert skipped and all(Path(s).exists() for s in skipped)
    print("selftest OK")


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--answers")
    p.add_argument("--target")
    p.add_argument("--selftest", action="store_true")
    o = p.parse_args()
    if o.selftest:
        selftest()
    elif o.answers and o.target:
        build(json.loads(Path(o.answers).read_text(encoding="utf-8")), Path(o.target).resolve())
    else:
        p.error("give --answers and --target, or --selftest")
