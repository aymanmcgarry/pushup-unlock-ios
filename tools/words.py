"""Checks the translations.

python3 tools/words.py                  every sentence in the code has a translation, with the same blanks to fill in
python3 tools/words.py --built build    the same, using the compiler's own list, and every language is inside the app
python3 tools/words.py --only de,ja     takes every other language out, for a release branch
"""
import ast, glob, json, re, sys

NUMBERS = re.compile(r"^(\$0\.count|.*\.count|.*Count|.*minutes|inARow|.*sets|.*setSize|amount|count|size|done|day|days|minutes|number|move\.amount|index \+ 1|week \+ 1|.*mostSingleApps|.*\.index \+ 1|session\.left|.*\.amount|choice)$")
SKIP = re.compile(r"accessibilityIdentifier|systemImage|Image\(|URL\(|arguments|forKey|ofType|named|resource|custom\(|identifier:|keep\(|= \"|^\s*///|^\s*//|case regular|Program\(\"")

def literals(line):
    out, i = [], 0
    while (i := line.find('"', i)) >= 0:
        j, depth, text, args = i + 1, 0, "", []
        while line[j] != '"' or depth:
            if line.startswith("\\(", j) and not depth: depth, start = 1, j + 2; j += 2; continue
            if depth:
                depth += {"(": 1, ")": -1}.get(line[j], 0)
                if not depth: args.append(line[start:j]); text += "%lld" if NUMBERS.match(args[-1]) else "%@"
            elif line.startswith("\\n", j): text += "\n"; j += 1
            elif line[j] == "\\": text += line[j + 1]; j += 1
            else: text += line[j]
            j += 1
        out.append((text, args)); i = j + 1
    return out

CATALOG = json.load(open("Shared/Localizable.xcstrings"))["strings"]
LANGUAGES = sorted({language for entry in CATALOG.values() for language in entry["localizations"]})
# Same in every language, or never read by people.
NOT_SENTENCES = re.compile(r"^(Palms Down|Lexend-\w+|en|de|ar|ar-001|voice|SIMULATOR_MODEL_IDENTIFIER|iPad|legs-first|hold-steady|quick-feet|floor-work|all-six|long-days|buy|camera|bell|hourglass|demo|follow|needs-camera|content|hours|lock|save-hours|mark|miss|nose|oneMinute|programs|checkmark|xmark|figure-pushUps|\w+-%(@|lld)|lock-icon|https://\S+|\S+@jobcatcherapp\.com|mailto|subject|CFBundle\w+|Palms Down\.csv|u\{FEFF\}|%@ %@ \(%@\), iOS %@|[a-z]+(\.[a-z0-9]+)+)$")

def blanks(text):
    found = re.findall(r"%(?:(\d)\$)?(lld|@)", text)
    return sorted((int(place) if place else n, kind) for n, (place, kind) in enumerate(found, 1))

FORMS = {"zero", "one", "two", "few", "many", "other"} # Arabic has a word form for each

def readings(entry, count):
    """Every way one translation can read. A form may leave the number out: "one minute"."""
    if "variations" in entry:
        forms = entry["variations"]["plural"]
        if set(forms) != FORMS: yield ""
        for form in forms.values():
            said = form["stringUnit"]["value"]
            yield said if "%lld" in said or count != 1 else said + "%lld"
        return
    said = entry.get("stringUnit", {}).get("value", "")
    for name, piece in entry.get("substitutions", {}).items():
        forms = piece["variations"]["plural"]
        if set(forms) != FORMS or f"%#@{name}@" not in said or any(blanks(form["stringUnit"]["value"].replace("%arg", "")) for form in forms.values()): yield ""
        said = said.replace(f"%#@{name}@", f"%{piece['argNum']}$lld")
    yield said

def in_code():
    for f in glob.glob("App/**/*.swift", recursive=True) + glob.glob("Core/Sources/*.swift") + glob.glob("Extensions/**/*.swift", recursive=True):
        if "Pretend" in f: continue
        for line in open(f):
            for text, _ in literals(line) if not line.lstrip().startswith("//") else []:
                if re.search("[A-Za-z]{2}", text.replace("%lld", "")) and not NOT_SENTENCES.match(text): yield text

def in_build(folder):
    for f in glob.glob(folder + "/**/PalmsDown.build/**/*.stringsdata", recursive=True):
        if "Tests.build" in f or "Pretend" in f: continue
        for table in json.load(open(f)).get("tables", {}).values():
            for entry in table: yield entry["key"]

if __name__ == "__main__":
    if "--only" in sys.argv:
        keep = {"en", *sys.argv[2].split(",")}
        for path in ["Shared/Localizable.xcstrings", "App/InfoPlist.xcstrings"]:
            catalog = json.load(open(path))
            for entry in catalog["strings"].values(): entry["localizations"] = {k: v for k, v in entry["localizations"].items() if k in keep}
            json.dump(catalog, open(path, "w"), ensure_ascii=False, indent=2)
        sys.exit()
    problems = []
    built = sys.argv[2] if "--built" in sys.argv else None
    used = {t for t in (in_build(built) if built else in_code()) if re.search("[A-Za-z]", re.sub("%(lld|@)", "", t)) and not NOT_SENTENCES.match(t)}
    if len(used) < 150: problems.append(f"only {len(used)} sentences found, so this check is not looking in the right place")
    problems += [f"not translated: {t!r}" for t in sorted(used - CATALOG.keys())]
    # A sentence handed over as plain text stays English in every language.
    for f in glob.glob("App/**/*.swift", recursive=True):
        problems += [f"stays English: {line.strip()}" for line in open(f) if re.search(r'(\bsay\(|unit: )"[A-Za-z]', line)]
    problems += [f"no longer used: {t!r}" for t in sorted(CATALOG.keys() - used)]
    for text, entry in CATALOG.items():
        for language in LANGUAGES:
            for said in readings(entry["localizations"].get(language, {}), len([b for b in blanks(text) if b[1] == "lld"])):
                if not said or blanks(said) != blanks(text): problems.append(f"{language} is missing or has other blanks: {text!r}")
                # Saudi iPhones write other digits, so a number typed into a sentence would not match the rest.
                if language == "ar" and re.search("[0-9]", re.sub(r"%\d\$|© 2018|1\.1", "", said)): problems.append(f"ar has a typed number: {text!r}")
    if built:
        app = glob.glob(built + "/Build/Products/Debug-iphonesimulator/PalmsDown.app")[0]
        for place in [app, *glob.glob(app + "/PlugIns/Monitor.appex"), *glob.glob(app + "/PlugIns/Shield*.appex")]:
            problems += [f"{language} is not inside {place}" for language in LANGUAGES if not glob.glob(f"{place}/{language}.lproj/Localizable.strings*")]
    print("\n".join("TRANSLATION " + p for p in problems) or f"TRANSLATIONS COMPLETE: {len(used)} sentences in {len(LANGUAGES)} languages")
    sys.exit(bool(problems))
