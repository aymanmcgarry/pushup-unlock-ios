"""The monthly programs that are waiting, in next/programs.json. The app never mentions them.

python3 tools/programs.py          checks them, and fails when fewer than two are ready
python3 tools/programs.py --add    moves the next one into the app, for this month's update
"""
import json, re, sys
WAITING, CODE, CATALOG = "next/programs.json", "Core/Sources/Program.swift", "Shared/Localizable.xcstrings"
waiting, code, catalog = json.load(open(WAITING)), open(CODE).read(), json.load(open(CATALOG))
languages = set(next(iter(catalog["strings"].values()))["localizations"])

problems, seen = [], set(re.findall(r'Program\("([^"]+)", "', code))
for program in waiting:
    days = [week.split() for week in program["weeks"]]
    flat = [day for week in days for day in week]
    if [len(week) for week in days] != [7, 7, 7, 7] or not all(re.fullmatch("[PSLJUK][1-4]", day) for day in flat): problems.append(f"{program['id']}: needs four weeks of seven days")
    if sum(day[0] != "P" for day in flat) < 15: problems.append(f"{program['id']}: too few paid moves")
    if program["id"] in seen: problems.append(f"{program['id']}: used before")
    if not languages <= set(program["translations"]): problems.append(f"{program['id']}: a language is missing")
    seen.add(program["id"])

if "--add" in sys.argv and not problems and waiting:
    program = waiting.pop(0)
    weeks = ", ".join(json.dumps(week) for week in program["weeks"])
    entry = f'        Program({json.dumps(program["id"])}, {json.dumps(program["name"])}, {json.dumps(program["line"])},\n                {weeks}),\n'
    end = "    ]\n\n    static func with(id:"
    assert code.count(end) == 1
    open(CODE, "w").write(code.replace(end, entry + end))
    for place, text in enumerate([program["name"], program["line"]]):
        catalog["strings"][text] = {"extractionState": "manual", "localizations": {
            language: {"stringUnit": {"state": "translated", "value": words[place]}} for language, words in program["translations"].items() if language in languages}}
    catalog["strings"] = dict(sorted(catalog["strings"].items()))
    json.dump(catalog, open(CATALOG, "w"), ensure_ascii=False, indent=2)
    json.dump(waiting, open(WAITING, "w"), ensure_ascii=False, indent=2)
    print("ADDED", program["name"])

if len(waiting) < 2: problems.append(f"only {len(waiting)} programs are waiting. Write more: two months must always be ready")
print("\n".join("PROGRAMS " + problem for problem in problems) or f"PROGRAMS READY: {len(waiting)} waiting")
sys.exit(bool(problems))
