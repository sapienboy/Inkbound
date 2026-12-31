"""Run repeatable Inkbound combat rehearsals. Python 3.10+, no add-ons."""
import argparse
import csv
import datetime
import json
import os
from pathlib import Path
import re
from statistics import median
import subprocess
import sys
import tempfile
import time

ROOT = Path(__file__).resolve().parents[4]
PROJECT = ROOT / "kunlun"
OUT = ROOT / "review" / "combat"
PROFILES = {
    "first": [], "casual": ["casual"], "collect": ["collect"], "refine": ["refine"],
    "circle": ["circle", "collect"], "mix": ["mix"], "bank": ["bank"],
}
RULES = {
    "stored_rewards": "Confirmed desktop shutdown",
    "hunt_rhythm": "PASS hunting patterns",
    "resonance": "PASS elemental",
    "seeking": "PASS seeking 648",
    "constellation": "PASS 12 constellations",
    "star_reactions": "PASS eight new reactions",
    "constellation_ink": "PASS constellation ink",
    "star_reactions_ink": "PASS eight distinct reactions",
    "tempo": "PASS tide",
    "growth": "PASS progression",
    "waystone": "PASS checkpoint restore",
    "soundscape": "PASS soundscape",
    "tempest": "PASS tempest pairs",
    "incursion": "fixed replays, 60 portraits",
    "patrol_ink": "PASS patrol cues",
    "patrol_foley": "PASS patrol foley",
    "hover_guide": "PASS ledger hover",
}

def number(text, key, kind=float):
    m = re.search(r"(?<!\w)" + re.escape(key) + r" (-?\d+(?:\.\d+)?)", text)
    if not m:
        raise ValueError("Missing " + key)
    return kind(m.group(1))

def line(text, name):
    return next((s for s in text.splitlines() if s.startswith(name + " ")), "")

def read_battle(raw):
    phase = line(raw, "OPENING")
    run = line(raw, "EASY")
    result = line(raw, "RESULT")
    metrics = {
        "first_level_s": number(phase, "first"), "shortest_interval_s": number(phase, "min"),
        "level_at_120": number(phase, "grade", int), "forced": number(phase, "forced", int),
        "battle_s": number(run, "seconds"), "hitstop_s": number(run, "stops"),
        "min_hp": number(run, "HP min"), "kills": number(run, "kills", int),
        "items": number(run, "items", int), "items_at_600": number(result, "ten", int),
        "full_set_s": number(result, "full"), "casts_used": number(run, "ultimates", int),
        "level": number(result, "grade", int), "won": " won true " in run,
    }
    for k in ("items_at_600", "full_set_s", "first_level_s"):
        if metrics[k] < 0:
            metrics[k] = None
    if metrics["battle_s"] < 119.99:
        metrics["level_at_120"] = None
    for k, prefix, token in (("hits","EASY","contact"), ("damage_taken","RESULT","actual")):
        part = re.search(token + r" (\[[^\]]+\])", line(raw, prefix))
        if part:
            metrics[k] = sum(json.loads(part.group(1)))
    if line(raw, "PROBE"):
        metrics["won"] = None
        metrics["survived_opening"] = metrics["battle_s"] >= 119.99 and number(line(raw, "PROBE"), "hp") > 0
    if metrics["battle_s"] > 0 and "hits" in metrics:
        metrics["hits_per_minute"] = round(60 * metrics["hits"] / metrics["battle_s"], 3)
    if line(raw, "HUNTS"):
        hunts = line(raw, "HUNTS")
        metrics.update(patrols=number(hunts, "HUNTS", int), patrol_wins=number(hunts, "wins", int))
        times = json.loads(re.search(r"elapsed (\[[^\]]*\])", hunts)[1])
        roster = json.loads(re.search(r"seen (\[[^\]]*\])", hunts)[1])
        metrics["patrol_s"] = round(sum(times), 3)
        metrics["species"] = len(set(roster))
        metrics["arrivals"] = len(set(roster).intersection(range(37, 61)))
    if line(raw, "TEMPEST"):
        attacks = line(raw, "TEMPEST")
        metrics["paired_elites"] = number(attacks, "paired", int)
        metrics["royal_echoes"] = number(attacks, "echoes", int)
        if " omens " in attacks:
            metrics["twin_bolts"] = number(attacks, "omens", int)
    if line(raw, "FUSION"):
        fusion = json.loads(line(raw, "FUSION")[7:])
        if len(fusion["counts"]) != 16 or len(fusion["direct"]) != 16:
            raise ValueError("Expected sixteen reaction counters")
        metrics.update(fusion)
        metrics["pairs_used"] = sum(x > 0 for x in fusion["counts"])
        if fusion.get("total_out"):
            metrics["pair_damage_pct"] = round(100 * sum(fusion["direct"]) / fusion["total_out"], 3)
        if fusion.get("during_tides"):
            metrics["tide_kill_pct"] = round(100 * fusion["tide_kills"] / fusion["during_tides"], 3)
    return metrics

def segments(raw):
    # The simulation logs per-minute deltas. A partially completed final
    # minute has no CURVE record and must not be compared to a full minute.
    data = []
    for row in raw.splitlines():
        if not row.startswith("CURVE "):
            continue
        _, second, kills, damage, hp, items, maxed, exposed, mean_mobs = row.split()
        data.append(dict(second=int(second), kills=int(kills), damage=int(damage),
                         min_hp_ratio=float(hp), items=int(items), fifth_tier=int(maxed),
                         exposed_s=float(exposed), mean_mobs=float(mean_mobs)))
    return data

def read_range(private, logs):
    matches = list(private.rglob("relic-moving.csv"))
    if len(matches) != 1:
        raise ValueError("No unique moving target report in private profile")
    table = matches[0].read_bytes()
    (logs / "range.csv").write_bytes(table)
    rows = list(csv.DictReader(table.decode("utf-8-sig").splitlines()))
    metrics = {"rows": len(rows)}
    grid = { (str(i), str(level), form) for i in range(54) for level in (1,3,5)
             for form in ("near","far","pack","row") }
    if len(rows) != len(grid) or {(r["id"],r["level"],r["fixture"]) for r in rows} != grid:
        raise ValueError("Incomplete moving target matrix")
    # Retain zero-damage control and utility spells. Do not create a
    # cross-fixture power ranking or discard non-damaging items.
    for level in (1,3,5):
        for form in ("near","far","pack","row"):
            cells = [r for r in rows if r["level"] == str(level) and r["fixture"] == form]
            for column in ("dps","ult_damage"):
                values = [float(r[column]) for r in cells]
                metrics[f"{form}_{level}_{column}_median"] = round(median(values), 3)
    return metrics

def schedule(o):
    if o.case == "rules":
        for name, marker in RULES.items():
            yield name, name, [], marker
        return
    if o.case == "range":
        yield "range","relic_range",["--moving"],"Range errors []"
        return
    profiles = o.styles or (["casual","circle"] if o.case=="opening" else ["first","collect","refine","mix"])
    for seed in dict.fromkeys(o.seeds or [4]):
        for profile in dict.fromkeys(profiles):
            args = [str(seed), *(["opening"] if o.case=="opening" else []), *PROFILES[profile]]
            if o.tempest:
                args.append("tempest")
            yield f"{seed}-{profile}", "easy_run", args, "PROBE " if o.case=="opening" else "PASS simple campaign"

def run(o, key, name, args, marker, temp, logs):
    dest = logs / (key + ".log")
    private = temp / key
    private.mkdir()
    env = os.environ.copy()
    env.update({s: str(private) for s in ("USERPROFILE","HOME","APPDATA","LOCALAPPDATA","XDG_DATA_HOME","XDG_CONFIG_HOME","XDG_CACHE_HOME")})
    if name == "relic_range":
        env["INKBOUND_PRIVATE_RANGE"] = "1"
    cmd = [o.godot,"--headless","--audio-driver","Dummy","--path",str(PROJECT),
           "--log-file",str(private/"engine.log"),"--quit-after", "2000" if name in ("stored_rewards","hover_guide","seeking","constellation","star_reactions","constellation_ink","star_reactions_ink") else "7",
           "--script","res://tests/"+name+".gd"]
    if args:
        cmd += ["--", *args]
    opts = {}
    if os.name=="nt":
        opts.update(creationflags=subprocess.CREATE_NO_WINDOW | subprocess.IDLE_PRIORITY_CLASS)
    start = time.monotonic()
    err = None
    record = {"args":args,"script":name, "log":str(dest.relative_to(ROOT))}
    try:
        with dest.open("wb") as f:
            p = subprocess.run(cmd, env=env, cwd=ROOT, stdout=f, stderr=subprocess.STDOUT,
                               timeout=o.timeout, **opts)
        raw = dest.read_text("utf-8", errors="replace")
        if p.returncode or marker not in raw or re.search(r"(?m)^(?:SCRIPT |SHADER )?ERROR:",raw):
            err = "exit %s, check %s" % (p.returncode, record["log"])
        if name=="easy_run" and line(raw,"OPENING"):
            record["metrics"] = read_battle(raw)
            record["minutes"] = segments(raw)
            if record["metrics"]["forced"]:
                err = "Unexpected offer during active play"
        elif name=="relic_range" and not err:
            record["metrics"] = read_range(private, logs)
    except (ValueError, OSError, subprocess.TimeoutExpired, KeyError) as ex:
        err = str(ex)
    record.update(ok=not err, runtime_s=round(time.monotonic()-start,2))
    if err:
        record["error"]=err
    return record

def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument("case", choices=["opening","campaign","range","rules"])
    ap.add_argument("--seeds", nargs="+", type=int, default=None)
    ap.add_argument("--styles", nargs="+", choices=PROFILES)
    ap.add_argument("--tempest", action="store_true", help="use the optional high-pressure rules for a new game")
    ap.add_argument("--godot", default=os.environ.get("GODOT","godot"))
    ap.add_argument("--label", default=None, help="unique name inside review/combat")
    ap.add_argument("--baseline", type=Path, help="earlier JSON from the same case and profiles")
    ap.add_argument("--timeout",type=int,default=1800,help="seconds per case")
    o=ap.parse_args()
    # Negative seeds tell the game to randomise the run. Such a run
    # cannot be compared to another one just by reusing its input.
    if o.seeds and any(not 0 <= seed < 2**63 for seed in o.seeds):
        ap.error("expected a non-negative Godot seed below 2**63")
    if o.timeout <= 0:
        ap.error("timeout must be positive")
    if o.case in ("rules", "range") and (o.styles or o.seeds or o.tempest):
        ap.error("fixed fixtures do not use styles, seeds or difficulty")
    if o.case=="campaign" and "bank" in (o.styles or ()):
        ap.error("bank is an opening-only probe")
    if not (PROJECT/"scripts"/"hunting_pack.gd").exists():
        ap.error("run from the Inkbound repository skill")
    label=o.label or o.case+"-"+datetime.datetime.now().strftime("%Y%m%d-%H%M%S")
    if not re.fullmatch("[a-zA-Z0-9][a-zA-Z0-9_-]{0,79}",label):
        ap.error("use a short filename without a path")
    OUT.mkdir(exist_ok=True,parents=True)
    target=OUT/(label+".json")
    logs=OUT/label
    if target.exists() or logs.exists():
        ap.error("choose a new label to preserve the prior run")
    tasks=list(schedule(o))
    base={}
    if o.baseline:
        try:
            before=json.loads(o.baseline.read_text("utf8"))
            base=before["runs"]
            if not isinstance(base, dict) or not base or not before["label"] or before["step_hz"] != 60:
                ap.error("baseline has missing samples or a different clock")
        except (OSError, ValueError, TypeError, KeyError) as exc:
            ap.error(f"invalid baseline {o.baseline} ({exc})")
        if before.get("case")!=o.case or before.get("planned", len(base)) != len(base) or set(base)!={t[0] for t in tasks}:
            ap.error("baseline must use identical case, seeds and styles")
        if any(not isinstance(base[k],dict) or not base[k].get("ok") or base[k].get("args")!=a or base[k].get("script")!=name for k,name,a,_ in tasks):
            ap.error("baseline has failed tests or different inputs")
        for key, entry in base.items():
            metrics = entry.get("metrics", {})
            if not isinstance(metrics, dict):
                ap.error(f"invalid metrics for {key}")
            for column in ("direct", "counts"):
                values = metrics.get(column, [0] * 16)
                if not isinstance(values, list) or len(values) not in (8, 16) or any(type(v) is not int for v in values):
                    ap.error(f"invalid reaction counters for {key}")
                if len(values)==8:
                    # Prior runs used only the first eight IDs. Extend a
                    # copy in memory before calculating a per-slot delta.
                    metrics[column] = values + [0] * 8
    settings=(PROJECT/"project.godot").read_text("utf8")
    report={"version":re.search(r'config/version="([^"]+)"',settings)[1],"case":o.case,
            "step_hz":60,"tempest":o.tempest,"planned":len(tasks),"label":label,"baseline":before["label"] if base else None,"runs":{}}
    logs.mkdir()
    with tempfile.TemporaryDirectory(dir=OUT) as td:
        for key, name, args, marker in tasks:
            entry=run(o,key,name,args,marker,Path(td),logs)
            report["runs"][key]=entry
            m=entry.get("metrics",{})
            if base and entry["ok"]:
                prior=base[key].get("metrics",{})
                entry["delta"]={k:round(v-prior[k],3) for k,v in m.items() if
                                type(v) in (int,float) and type(prior.get(k)) in (int,float)}
                for column in ("direct", "counts"):
                    if column in m and column in prior:
                        entry["delta"][column] = [a - b for a, b in zip(m[column], prior[column], strict=True)]
            print(key,"PASS" if entry["ok"] else "FAIL",entry.get("error",""),m,entry.get("delta",""),flush=True)
            target.write_text(json.dumps(report,ensure_ascii=False,indent=2,allow_nan=False)+"\n","utf-8")
    print(target)
    return int(not all(x["ok"] for x in report["runs"].values()))

if __name__=="__main__":
    sys.exit(main())
