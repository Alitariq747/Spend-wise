#!/usr/bin/env python3
"""Look up how Apple's own iOS apps translate a term (11.4a, D50).

Reads the English and translated .strings of every app and framework in the
installed iOS simulator runtime, so the glossary can follow Apple's wording.
The first run builds an index in .derivedData/apple-terms-<lang>.json (a few
minutes); later runs read it.

  python3 docs/localization/apple_terms.py ar Budget "Due Date"      exact matches
  python3 docs/localization/apple_terms.py ar --in statement spent    English containing the word
"""
import collections, glob, json, os, plistlib, re, subprocess, sys

def runtime_root():
    roots = sorted(glob.glob("/Library/Developer/CoreSimulator/Volumes/*/Library/Developer/"
                             "CoreSimulator/Profiles/Runtimes/*.simruntime/Contents/Resources/RuntimeRoot"))
    if not roots:
        sys.exit("No iOS simulator runtime found.")
    return roots[-1]

def load(path):
    try:
        with open(path, "rb") as f:
            return plistlib.loads(f.read())
    except Exception:
        j = subprocess.run(["plutil", "-convert", "json", "-o", "-", path], capture_output=True)
        return json.loads(j.stdout) if j.returncode == 0 else None

def build(lang, out):
    root, pairs = runtime_root(), []
    for base in ("Applications", "System/Library"):
        for d, _, files in os.walk(os.path.join(root, base)):
            if not d.endswith(f"/{lang}.lproj"):
                continue
            en = next((os.path.join(os.path.dirname(d), c) for c in ("en.lproj", "English.lproj", "Base.lproj")
                       if os.path.isdir(os.path.join(os.path.dirname(d), c))), None)
            if not en:
                continue
            owner = next((p for p in os.path.relpath(d, root).split("/")
                          if p.endswith((".app", ".framework", ".bundle", ".appex"))), "?")
            for fn in (f for f in files if f.endswith(".strings")):
                t, e = load(os.path.join(d, fn)), load(os.path.join(en, fn))
                if isinstance(t, dict) and isinstance(e, dict):
                    pairs += [(e[k], v, owner.rsplit(".", 1)[0]) for k, v in t.items()
                              if isinstance(v, str) and isinstance(e.get(k), str)]
    os.makedirs(os.path.dirname(out), exist_ok=True)
    json.dump(pairs, open(out, "w"), ensure_ascii=False)
    return pairs

def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    lang, args = sys.argv[1], sys.argv[2:]
    out = os.path.join(os.path.dirname(__file__), "..", "..", ".derivedData", f"apple-terms-{lang}.json")
    pairs = json.load(open(out)) if os.path.exists(out) else build(lang, out)
    if args[0] == "--in":
        for t in args[1:]:
            hits = collections.Counter((e, a) for e, a, _ in pairs
                                       if len(e) < 70 and re.search(rf"\b{re.escape(t)}\b", e, re.I))
            print(f"== {t}")
            for (e, a), _ in hits.most_common(8):
                print(f"   {e!r} → {a}")
        return
    index = collections.defaultdict(list)
    for e, a, owner in pairs:
        index[e.strip().lower()].append((a, owner))
    for t in args:
        hits = index.get(t.lower(), [])
        counts, owners = collections.Counter(a for a, _ in hits), collections.defaultdict(set)
        for a, o in hits:
            owners[a].add(o)
        print(f"{t!r}: " + (" | ".join(f"{a} ×{n} [{', '.join(sorted(owners[a])[:3])}]"
                                       for a, n in counts.most_common(4)) or "—"))

main()
