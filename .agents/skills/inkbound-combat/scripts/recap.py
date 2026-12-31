"""Turn completed rehearsal reports into comparable Chinese Markdown tables."""
import argparse
import json
from collections import defaultdict
from pathlib import Path


def stamp(seconds):
    if seconds is None:
        return "未集齐"
    minutes, remain = divmod(round(seconds), 60)
    return f"{minutes}:{remain:02d}"


def span(rows, field):
    values = [row[field] for row in rows if row.get(field) is not None]
    if not values:
        return "未到"
    lo, hi = min(values), max(values)
    return str(lo) if lo == hi else f"{lo}～{hi}"


def table(columns, rows):
    def render(cells):
        parts = [str(x).replace("|", "／").replace("\n", " ") for x in cells]
        if len(parts) != len(columns):
            raise ValueError("数据列与标题不符")
        print("| " + " | ".join(parts) + " |")

    print()
    render(columns)
    render(["---"] * len(columns))
    for row in rows:
        render(row)
    print()


def opening(runs):
    groups = defaultdict(list)
    for key, record in runs.items():
        groups[key.split("-", 1)[-1]].append(record["metrics"])
    out = []
    for style, entries in groups.items():
        reached = [row for row in entries if row.get("survived_opening", row.get("level_at_120") is not None)]
        out.append([style, len(entries), len(reached), span(entries, "first_level_s"),
                    min(row["shortest_interval_s"] for row in entries),
                    span(reached, "level_at_120"), sum(row["forced"] for row in entries)])
    table(["走法", "局数", "两分钟存活", "首次升级（秒）", "最短间隔（秒）", "存活局两分钟等级", "强制弹窗"], out)


def campaign(runs):
    counts, pairs, differences, patrols = [], [], [], []
    for key, record in runs.items():
        m = record["metrics"]
        counts.append([key, stamp(m["battle_s"] + m["hitstop_s"]), m["hits"],
                       m["damage_taken"], m["items_at_600"], m["items"],
                       m.get("fifth_tier", "未记"), stamp(m["full_set_s"]),
                       m["casts_used"], m["forced"]])
        if "patrols" in m:
            patrols.append([key, m["species"], m["arrivals"], m["patrols"], m["patrol_wins"],
                            m["patrol_s"], m.get("paired_elites", "未记"), m.get("royal_echoes", "未记"),
                            m.get("twin_bolts", "未记")])
        if "counts" in m:
            pairs.append([key, sum(n > 0 for n in m["counts"]), sum(m["counts"]),
                          m.get("ice_contacts", "未记"), m.get("cleared_feathers", "未记"),
                          m["tides"], m["perfect_tides"], m["tide_kills"], m["gold"]])
        delta = record.get("delta")
        if delta:
            changes = [delta.get(name) for name in
                       ("battle_s", "hitstop_s", "items_at_600", "items", "hits", "damage_taken")]
            differences.append([key] + ["未记" if v is None else f"{v:+g}" for v in changes])
    table(["种子与走法", "战斗含顿帧", "受击", "所受伤害", "十分钟持宝", "结算持宝",
           "五阶", "集齐时刻", "用过的绝式种数", "强制弹窗"], counts)
    if pairs:
        table(["种子与走法", "相生种数", "发动次数", "冻敌次数", "震落飞羽", "拔剑", "反斩拔剑",
               "剑潮斩妖", "金匣"], pairs)
    if patrols:
        table(["种子与走法", "遭遇种数", "新增种数", "巡山交手", "巡山斩杀", "巡山总秒数",
               "结伴精英", "守关借招", "双重劫雷"], patrols)
    if differences:
        print("同种子同打法与对照版的差值")
        table(["种子与走法", "战斗（秒）", "命中停顿（秒）", "十分钟持宝", "结算持宝", "受击", "所受伤害"],
              differences)
    print("时间取自脚本模拟，未计入阅读、选宝和停留。差值会同时受到候选、装备和走位影响。\n")


def moving(runs):
    m = runs["range"]["metrics"]
    print(f"移动靶共 {m['rows']} 组。单元格列出常招秒伤和绝式总伤的中位数。")
    if "near_1_dps_median" not in m:
        print("旧报告未记录中位数，查看对应的 range.csv。")
        return
    out = []
    for tier in (1, 3, 5):
        row = [tier]
        for form in ("near", "far", "pack", "row"):
            fields = [m[f"{form}_{tier}_{stat}_median"] for stat in ("dps", "ult_damage")]
            row.append(f"{fields[0]:g} / {fields[1]:g}")
        out.append(row)
    table(["阶数", "近身", "远处", "围攻", "纵列"], out)


def describe(report):
    runs = report["runs"]
    if not runs or report.get("planned", len(runs)) != len(runs):
        raise ValueError("报告还未完成")
    failures = [str(k) for k, row in runs.items() if not row.get("ok")]
    case = report["case"]
    if failures:
        # A lethal hit is still a failed survival check. Preserve its timing
        # and show the full sample size when the probe actually reached an end.
        required = {"first_level_s", "shortest_interval_s", "forced", "battle_s", "min_hp", "survived_opening"}
        if (case == "opening" and
                all(required.issubset(row.get("metrics", {})) for row in runs.values()) and
                all(runs[k]["metrics"]["survived_opening"] is False and
                    runs[k]["metrics"]["min_hp"] == 0 for k in failures)):
            print("开局对照有提前阵亡，仍按失败记录。")
            opening(runs)
            for key in failures:
                row = runs[key]
                print(key, f'战斗 {row["metrics"]["battle_s"]:.2f} 秒时阵亡', row.get("log", ""))
        raise ValueError("复测未通过 " + "、".join(failures))
    print("##", report["version"], "·", report["label"], "·", case,
          "· 天劫" if report.get("tempest") else "")
    if report.get("baseline"):
        print("\n对照组", report["baseline"])
    if case == "opening":
        opening(runs)
    elif case == "campaign":
        campaign(runs)
    elif case == "range":
        moving(runs)
    elif case == "rules":
        print("\n通过 " + "、".join(runs) + "。\n")
    else:
        raise ValueError("未知复测类型")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reports", type=Path, nargs="+")
    options = parser.parse_args()
    for path in options.reports:
        try:
            describe(json.loads(path.read_text("utf-8")))
        except (OSError, ValueError, KeyError, TypeError, AttributeError) as exc:
            parser.error(f"{path}  {exc}")


if __name__ == "__main__":
    main()
