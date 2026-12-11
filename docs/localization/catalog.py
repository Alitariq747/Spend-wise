#!/usr/bin/env python3
"""Fill and check a language in the String Catalogs (11.4b, D50; per language from 11.5a).

  python3 docs/localization/catalog.py export ar OUT.json   keys still without Arabic, with context
  python3 docs/localization/catalog.py merge ar FILE.json   write translations (state Needs Review)
  python3 docs/localization/catalog.py check ar             the checks every draft must pass
  python3 docs/localization/catalog.py mark ar              add the right-to-left mark where a string needs it
  python3 docs/localization/catalog.py dump de OUT.json     every translated key with context, for an outside reviewer (D51)
  python3 docs/localization/catalog.py dump de OUT.json --store   the store set only (store-set.json)
  python3 docs/localization/catalog.py approve de           mark the language Translated, after its last review (D51)

A merge file maps each English key to one of:
  "text"                                    a plain translation
  ["phrase 1", "phrase 2"]                  Siri phrases (AppShortcuts)
  {"forms": {"zero": …, "one": …, "two": …, "few": …, "many": …, "other": …}}
                                            plural forms, when the count is the string's only argument
                                            (the language's own forms: Arabic six, German one and other)
  {"format": "… %#@n@ …", "subs": {"n": {"arg": 2, "spec": "lld", "forms": {…}}}}
                                            plural forms for one argument among several; forms use %arg
and "__dont_translate__" to a list of keys. Catalogs are written as Xcode writes them.
"""
import json, os, re, subprocess, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
CATALOGS = ["SpendSnap/Localizable.xcstrings", "SpendWiseWidgets/Localizable.xcstrings",
            "SpendSnap/AppShortcuts.xcstrings", "SpendSnap/InfoPlist.xcstrings"]
PLURAL_FORMS = {"ar": ["zero", "one", "two", "few", "many", "other"], "de": ["one", "other"]}

def plural_forms(lang):
    return set(PLURAL_FORMS[lang])
SPEC = re.compile(r"%(?:(\d+)\$)?(#@\w+@|lld|ld|d|@|f|\.\d+f|%)")
LATIN_OK = {"SpendWise", "Pro", "iCloud", "Siri", "iPhone", "PDF", "CSV", "Face", "ID", "Touch", "App", "Store",
            "lld", "arg", "applicationName", "card", "text", "Rs", "Wi", "Fi", "TV", "PKR", "iOS", "HBL", "Netflix", "Visa"}
# Flags looked at and kept, with why: (language, key) → reason.
ACCEPTED = {("ar", "Get Pro"): "1.33 × on a full-width button in Insights; Apple keeps Pro Latin",
            ("ar", "Target"): "1.42 × as the label under the goal form's amount, centred with the full width free",
            ("ar", "of %@"): "1.34 × as من أصل (glossary rule 9), under a card tile's and the widgets' bars: seen fitting in 11.5d's screenshots"}
# German width flags (11.5b), each looked up where it is drawn. Over 1.5 × is the rule in German, so the
# flag asks where a string sits, not whether it is too long.
for _reason, _keys in {
    "only spoken (an icon button's title, a VoiceOver label or hint, a symbol's name) or laid out by iOS (Shortcuts)": [
        "Add Expense", "Add category", "Add goal", "Add income", "Budget Left", "Close", "Decimal point", "Edit card",
        "Edit category", "Edit goal", "Entry type", "Grid", "Map", "Opens the bill", "Paw print", "Pie chart", "Pills",
        "Rising chart", "Settings", "Stroller", "Tag", "Tools", "Card Due Date"],
    "has room: a full-width button or field, a Settings row, an alert, a menu, a title, a legend or a sentence": [
        "Add a note", "Add bill", "Add card", "Add expense", "Added", "Back Tap", "Bills & Cards", "Bills & alerts",
        "By week", "Cancel", "Couldn't Save", "Delete Bill", "Delete bill", "Edit", "Edit budget", "Even pace", "Export",
        "Export Data", "Mark as Unpaid", "Mark as paid", "Mark as unpaid", "Net", "No budget set.", "Not set",
        "Paid in full", "Pause", "Pause bill", "Privacy Policy", "Restoring...", "Resume bill", "See all", "Sign in",
        "Skip", "Spent", "Spent %@", "Spent so far", "Target", "Terms of Use", "Try Again", "Unlock", "Weekly",
        "figure.income", "iCloud Sync", "spent"],
    "tight (a chip, pill, tile, widget caption or tab): seen fitting in 11.5c's screenshots, or (seeded category names, "
    "the Lock Screen widget) no wider than a string seen fitting in the same place; the tabs measured in 11.5a": [
        "Add a date", "Bills", "Closes %@", "Due day", "Gift", "Health", "No budget set", "Other", "Paid", "Utilities",
        "category.other", "tab.home", "tab.insights"],
}.items():
    ACCEPTED.update({("de", _k): _reason for _k in _keys})

RTL = {"ar"}
# Plural forms that may spell their count as a word (إدخالًا واحدًا, معاملتين); every other form shows the number (11.5d).
WORD_FORMS = {"zero", "one", "two"}
# Names that must not wrap, so they take a no-break space (glossary rule 11 in German, 12 in Arabic).
NO_BREAK = {"de": ["Face ID", "Touch ID", "iOS 17", "iOS 26"], "ar": ["iOS 17", "iOS 26"]}
# A short string (a tab, button, chip or pill) wider than this × the English is flagged to look at.
# German runs about 30% longer than English as a rule, so it is flagged from 1.5 (11.5a).
MAX_WIDTH = {"ar": 1.3, "de": 1.5}
# Second-person forms a German string must not use: Apple's German says "du" (11.5a).
FORMAL_DE = re.compile(r"\b(Sie|Ihr|Ihre|Ihren|Ihrem|Ihrer|Ihres|Ihnen)\b")
RLM = "\u200f"
LEADS_LATIN = re.compile(r"(%|\$\{|[A-Za-z$])")

def needs_mark(lang, text):
    """A right-to-left string that starts with a placeholder or a Latin word lays out left to right
    ("Groceries، نقدًا" reads backwards), unless it starts with a right-to-left mark, as Apple's own do."""
    return lang in RTL and bool(LEADS_LATIN.match(text))

def marked(lang, text):
    return RLM + text if needs_mark(lang, text) else text

def load(path):
    return json.load(open(os.path.join(ROOT, path), encoding="utf-8"))

def save(path, data):
    s = json.dumps(data, indent=2, ensure_ascii=False, separators=(",", " : "), sort_keys=True)
    s = re.sub(r"^( *)(.*)\{\}", lambda m: f"{m.group(1)}{m.group(2)}{{\n\n{m.group(1)}}}", s, flags=re.M)
    open(os.path.join(ROOT, path), "w", encoding="utf-8").write(s)

def english(key, entry):
    en = entry.get("localizations", {}).get("en", {})
    if "stringUnit" in en:
        return en["stringUnit"]["value"]
    if "stringSet" in en:
        return en["stringSet"]["values"]
    if "variations" in en:
        return {k: v["stringUnit"]["value"] for k, v in en["variations"]["plural"].items()}
    return key

def specs(text, subs=None):
    """Each argument as (number, type), sorted, repeats kept: '%2$lld' and '%lld' both count. A substitution
    ('%#@days@') takes its number and type from `subs`, so a language may put it anywhere (11.5b); one that
    `subs` doesn't declare is (0, 'undeclared …'), so it never matches (11.5d)."""
    norm = lambda spec: "lld" if spec in ("lld", "ld", "d") else spec
    out, n = [], 0
    for pos, spec in SPEC.findall(text):
        if spec == "%":
            continue
        n += 1
        if spec.startswith("#@"):
            s = (subs or {}).get(spec[2:-1])
            out.append((s["argNum"], norm(s["formatSpecifier"])) if s else (0, f"undeclared {spec}"))
            continue
        out.append((int(pos) if pos else n, norm(spec)))
    return sorted(out)

def unit(value):
    return {"stringUnit": {"state": "needs_review", "value": value}}

def localization(value, lang):
    if isinstance(value, str):
        return unit(marked(lang, value))
    if isinstance(value, list):
        return {"stringSet": {"state": "needs_review", "values": value}}
    if "forms" in value:
        return {"variations": {"plural": {f: unit(marked(lang, v)) for f, v in value["forms"].items()}}}
    loc = unit(marked(lang, value["format"]))
    loc["substitutions"] = {name: {"argNum": s["arg"], "formatSpecifier": s["spec"],
                                   "variations": {"plural": {f: unit(v) for f, v in s["forms"].items()}}}
                            for name, s in value["subs"].items()}
    return loc

def usage(key):
    """Swift files that hold the key's longest literal piece."""
    piece = max(re.split(r"%(?:\d+\$)?(?:lld|ld|d|@|f)|\$\{\w+\}|\^\[|\]\(inflect: true\)", key), key=len).strip()
    if len(piece) < 3:
        return []
    r = subprocess.run(["grep", "-rlF", "--include=*.swift", piece, "SpendSnap", "SpendWiseWidgets"],
                       cwd=ROOT, capture_output=True, text=True)
    return sorted(r.stdout.split())[:4]

def export(lang, out):
    rows = []
    for path in CATALOGS:
        for key, e in load(path)["strings"].items():
            if e.get("shouldTranslate") is False or lang in e.get("localizations", {}):
                continue
            en = english(key, e)
            rows.append({"catalog": path.split("/")[0] + "/" + os.path.basename(path), "key": key,
                         **({"en": en} if en != key else {}), **({"comment": e["comment"]} if e.get("comment") else {}),
                         "args": specs(key if isinstance(en, (list, dict)) else en), "used": usage(key)})
    json.dump(rows, open(out, "w"), ensure_ascii=False, indent=1)
    print(f"{len(rows)} keys without {lang}")

def merge(lang, path):
    data = json.load(open(path, encoding="utf-8"))
    dont = set(data.pop("__dont_translate__", []))
    seen = set()
    for cat in CATALOGS:
        c = load(cat)
        changed = False
        for key, e in c["strings"].items():
            if key in dont:
                e["shouldTranslate"] = False
                seen.add(key); changed = True
            elif key in data:
                e.setdefault("localizations", {})[lang] = localization(data[key], lang)
                seen.add(key); changed = True
        if changed:
            save(cat, c)
    missing = (set(data) | dont) - seen
    print(f"merged {len(seen)}" + (f"; not in any catalog: {sorted(missing)}" if missing else ""))

def mark(lang):
    n = 0
    for cat in CATALOGS:
        c = load(cat)
        for e in c["strings"].values():
            loc = e.get("localizations", {}).get(lang, {})
            units = [loc["stringUnit"]] if "stringUnit" in loc else \
                [v["stringUnit"] for v in loc.get("variations", {}).get("plural", {}).values()]
            for u in units:
                if needs_mark(lang, u["value"]):
                    u["value"] = RLM + u["value"]; n += 1
        save(cat, c)
    print(f"marked {n}")

def merge_shape(loc):
    """A language's value in the shape a merge file takes, so a reviewer's fix can be merged as given."""
    if "stringSet" in loc:
        return loc["stringSet"]["values"]
    forms = lambda v: {f: x["stringUnit"]["value"] for f, x in v["plural"].items()}
    if "variations" in loc:
        return {"forms": forms(loc["variations"])}
    if "substitutions" in loc:
        return {"format": loc["stringUnit"]["value"],
                "subs": {n: {"arg": s["argNum"], "spec": s["formatSpecifier"], "forms": forms(s["variations"])}
                         for n, s in loc["substitutions"].items()}}
    return loc["stringUnit"]["value"]

def dump(lang, out, store_only=False):
    """Every translated key with its English, translation, comment and the Swift files that use it,
    for a reviewer outside this repo's tools (D51). `store` marks the store set (store-set.json)."""
    store = {(s["catalog"], s["key"]) for s in json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "store-set.json")))}
    rows = []
    for path in CATALOGS:
        for key, e in load(path)["strings"].items():
            loc = e.get("localizations", {}).get(lang)
            if e.get("shouldTranslate") is False or not loc or (store_only and (path, key) not in store):
                continue
            en = english(key, e)
            rows.append({"id": len(rows) + 1, "catalog": path, "key": key, "en": en, lang: merge_shape(loc),
                         **({"comment": e["comment"]} if e.get("comment") else {}),
                         "used": usage(key), "store": (path, key) in store})
    os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
    json.dump(rows, open(out, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(f"{len(rows)} keys with {lang}" + (" (store set)" if store_only else ""))

def approve(lang):
    """Mark every string in a language Translated, once its last review has been applied (D51)."""
    n = 0
    def walk(node):
        nonlocal n
        if isinstance(node, dict):
            if node.get("state") == "needs_review":
                node["state"] = "translated"; n += 1
            for v in node.values():
                walk(v)
    for cat in CATALOGS:
        c = load(cat)
        for e in c["strings"].values():
            walk(e.get("localizations", {}).get(lang, {}))
        save(cat, c)
    print(f"approved {n}")

def texts(loc):
    if "stringUnit" in loc:
        yield loc["stringUnit"]["value"]
        for s in loc.get("substitutions", {}).values():
            yield from (v["stringUnit"]["value"] for v in s["variations"]["plural"].values())
    elif "stringSet" in loc:
        yield from loc["stringSet"]["values"]
    else:
        yield from (v["stringUnit"]["value"] for v in loc["variations"]["plural"].values())

def text_problems(lang, t):
    """Typography every text of a language must follow, Siri phrases included (11.5d)."""
    out = [f"{name!r} with a breaking space: {t}" for name in NO_BREAK[lang] if name in t]
    if lang == "de":
        if FORMAL_DE.search(t):
            out.append(f"formal address (Sie), not du: {t}")
        if '"' in t or ("“" in t and "„" not in t):
            out.append(f"quotes not „…“: {t}")
    if lang in RTL:
        bare = re.sub(r"%#@\w+@|%(\d+\$)?(lld|ld|d|@|f)|%arg|\$\{\w+\}|\*\*|https?://\S+", "", t)
        latin = [w for w in re.findall(r"[A-Za-z]+", bare) if w not in LATIN_OK]
        if latin:
            out.append(f"Latin words {latin}: {t}")
        if "·" in t:
            out.append(f"' · ' left: {t}")
        if ("→" in t) or ("‹" in t and "›" not in t):
            out.append(f"arrow not mirrored: {t}")
    return out

def phrase_problems(en, phrases):
    """Siri phrases: each names the app, and a card's phrases keep both kinds, with ${card} and without (11.5d)."""
    out = [f"phrase without ${{applicationName}}: {p}" for p in phrases if "${applicationName}" not in p]
    for has in (True, False):
        if any(("${card}" in p) == has for p in en) and not any(("${card}" in p) == has for p in phrases):
            out.append(f"no phrase {'with' if has else 'without'} ${{card}}, as English has")
    return out

def check(lang):
    problems, short, total, done = [], [], 0, 0
    for cat in CATALOGS:
        for key, e in load(cat)["strings"].items():
            total += 1
            if e.get("shouldTranslate") is False:
                done += 1; continue
            loc = e.get("localizations", {}).get(lang)
            if not loc:
                problems.append((cat, key, "no translation")); continue
            done += 1
            en = english(key, e)
            flag = lambda msg: problems.append((cat, key, msg))
            if isinstance(en, list):
                for msg in phrase_problems(en, loc["stringSet"]["values"]):
                    flag(msg)
                for t in texts(loc):
                    for msg in text_problems(lang, t):
                        flag(msg)
                continue
            src = key if isinstance(en, dict) else en
            want = specs(src)
            if "stringUnit" in loc:
                subs = loc.get("substitutions", {})
                got = specs(loc["stringUnit"]["value"], subs)
                for name, s in subs.items():
                    forms = s["variations"]["plural"]
                    if set(forms) != plural_forms(lang):
                        flag(f"substitution {name} has forms {sorted(forms)}, not {sorted(plural_forms(lang))}")
                    for f, v in forms.items():
                        if f not in WORD_FORMS and "%arg" not in v["stringUnit"]["value"]:
                            flag(f"substitution {name}, {f}: no %arg for the count")
                    if f"%#@{name}@" not in loc["stringUnit"]["value"]:
                        flag(f"substitution {name} is never used")
                if want != got:
                    flag(f"arguments {want} became {got}")
                if any(t == "lld" for _, t in want) and not subs and re.search(r"%(\d+\$)?lld", src) and counts_noun(src):
                    flag("a count with no plural forms")
            else:
                forms = loc["variations"]["plural"]
                if set(forms) != plural_forms(lang):
                    flag(f"plural has forms {sorted(forms)}, not {sorted(plural_forms(lang))}")
                for f, v in forms.items():
                    got = specs(v["stringUnit"]["value"])
                    if got != want and (got or f not in WORD_FORMS):
                        flag(f"{f}: arguments {want} became {got}")
            heads = [loc["stringUnit"]["value"]] if "stringUnit" in loc else \
                [v["stringUnit"]["value"] for v in loc.get("variations", {}).get("plural", {}).values()]
            for h in heads:
                if needs_mark(lang, h):
                    flag(f"starts with a placeholder or Latin and no right-to-left mark: {h}")
            for t in texts(loc):
                for msg in text_problems(lang, t):
                    flag(msg)
            if isinstance(en, str) and len(en) <= 14 and "stringUnit" in loc and not loc.get("substitutions"):
                short.append((cat, key, en, loc["stringUnit"]["value"]))
    for (cat, key, en, a), ratio in zip(short, widths([(en, a) for _, _, en, a in short]), strict=True):
        if ratio > MAX_WIDTH[lang] and (lang, key) not in ACCEPTED:
            problems.append((cat, key, f"{ratio:.2f} × as wide: {en!r} → {a!r}"))
    for cat, key, msg in problems:
        print(f"{cat.split('/')[0]:<16} {key!r}: {msg}")
    print(f"\n{done} of {total} keys translated or not to translate; {len(problems)} flagged")

MEASURE = """
import AppKit
let font = NSFont.systemFont(ofSize: 17)
func w(_ s: String) -> CGFloat { (s as NSString).size(withAttributes: [.font: font]).width }
while let e = readLine(), let a = readLine() { print(w(a) / max(w(e), 1)) }
"""

def widths(pairs):
    """Rendered width of each translation over its English, in the system font at 17 points."""
    fill = lambda t: re.sub(r"%(\d+\$)?@", "Rs1,500", re.sub(r"%(\d+\$)?lld", "12", t))
    text = "".join(f"{fill(e)}\n{fill(a)}\n" for e, a in pairs)
    script = os.path.join(ROOT, ".derivedData", "measure.swift")
    os.makedirs(os.path.dirname(script), exist_ok=True)
    open(script, "w").write(MEASURE)
    r = subprocess.run(["xcrun", "swift", script], input=text, text=True, capture_output=True)
    out = r.stdout.split()
    if r.returncode != 0 or len(out) != len(pairs):
        sys.exit(f"width check failed (exit {r.returncode}, {len(out)} of {len(pairs)} measured): {r.stderr.strip()}")
    return [float(x) for x in out]

def counts_noun(src):
    """True when a number counts something ('%lld days'), not when it is a day of the month or a page."""
    return bool(re.search(r"%(\d+\$)?lld (days?|entries|expenses?|payments?)", src))

if __name__ == "__main__":
    cmd, lang = sys.argv[1], sys.argv[2]
    {"export": lambda: export(lang, sys.argv[3]), "merge": lambda: merge(lang, sys.argv[3]),
     "check": lambda: check(lang), "mark": lambda: mark(lang),
     "dump": lambda: dump(lang, sys.argv[3], "--store" in sys.argv[4:]), "approve": lambda: approve(lang)}[cmd]()
