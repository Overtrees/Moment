import json, sys
ok = True
for theme in ("light", "dark"):
    try:
        d = json.load(open(
            "assets/native-splash/"
            f"MomentSplash-{theme}-vector.json"))
        for g in (d["background"],
                  d["logo"]["gradient"]):
            ok = ok and len(g["start"]) >= 2
            ok = ok and len(g["end"]) >= 2
            ok = ok and len(g["stops"]) >= 1
        ok = ok and len(d["logo"]["basePath"]) > 0
        ok = ok and len(d["tagline"]["d"]) > 0
    except Exception:
        ok = False
sys.exit(0 if ok else 1)
