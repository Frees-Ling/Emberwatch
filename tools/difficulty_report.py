#!/usr/bin/env python3
"""按 data/*.json 复算难度曲线，输出可粘贴进文档的表格。

为什么要有它：曲线一旦分散在文档、代码和测试三处，改一处就会出现"文档说的和跑起来不一样"。
这里和 tests/difficulty.gd 读**同一份数据**（data/difficulty.json、data/levels.json、data/enemies.json），
用**同一套公式**复算，因此三者只可能在"公式本身被改"时不一致——而那是一次显式的代码改动。

用法：
  python3 tools/difficulty_report.py            # 打印表格
  python3 tools/difficulty_report.py --write    # 同时写入 docs/design/难度曲线数据表.md
  python3 tools/difficulty_report.py --check    # 文档过期就返回 1（自检用）
"""
import argparse
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[1]
TARGET = ROOT / "docs" / "design" / "难度曲线数据表.md"
DIFFICULTIES = ["story", "normal", "nightmare"]
# 与 tests/difficulty.gd 的 BASE_WINDUP 一致：每个敌人的最短预警秒数。
BASE_WINDUP = {
    "runner": 0.7, "caster": 0.8, "brute": 0.9, "bomber": 1.1,
    "sentinel": 1.25, "summoner": 1.3, "boss": 0.85,
}


def load(name):
    return json.loads((ROOT / "data" / name).read_text())


def curve_at(curve, key, position):
    """与 difficulty_curve.curve_at 同口径：超出长度夹到最后一档，不回落。"""
    values = curve["chapter_curve"].get(key, [])
    if not values:
        return 1.0
    return float(values[max(0, min(position - 1, len(values) - 1))])


def act_profile(curve, index):
    shape = curve.get("act_profile", {}).get("shape", [])
    if not shape:
        return 1.0
    return float(shape[max(0, min(index, len(shape) - 1))])


def mode_value(curve, difficulty, key):
    return float(curve.get("modes", {}).get(difficulty, {}).get(key, 1.0))


def build_report():
    curve = load("difficulty.json")
    enemies = load("enemies.json")
    levels = load("levels.json")["levels"]
    modes = curve["modes_baseline"]
    positions = int(curve["chapter_curve"]["positions"])
    lines = []
    add = lines.append

    add("# 难度曲线数据表（自动生成）")
    add("")
    add("由 `python3 tools/difficulty_report.py --write` 生成，与 `tests/difficulty.gd` 读同一份数据、")
    add("用同一套公式。**改 data/difficulty.json 之后必须重新生成**，否则这一页会过期。")
    add("")
    add("> 这里的数字是**模型复算**，不是真人实测。实测下限（机器人跑测）在")
    add("> `tests/difficulty.gd` 第 11 节，跑测输出会打印在同一套日志里。")
    add("")

    add("## 1 三难度基线")
    add("")
    add("| 难度 | 敌人生命 | 敌人伤害 | 出怪间隔 | 同时蓄力上限 | 每幕恢复预算 | 涌潮强度 |")
    add("| --- | ---: | ---: | ---: | ---: | ---: | ---: |")
    for d in DIFFICULTIES:
        base = modes[d]
        add("| %s | ×%.2f | ×%.2f | ×%.2f | %d | ×%.2f 最大生命 | ×%.2f |" % (
            base["name"], base["hp"], base["damage"], base["spawn"],
            int(mode_value(curve, d, "windup_cap")),
            float(curve["recovery"]["per_act_fraction"][d]),
            mode_value(curve, d, "surge")))
    add("")

    add("## 2 章节基线（按路线内位置）")
    add("")
    add("| 位置 | 生命 | 伤害 | 同屏预算 | 出怪间隔 | 额外精英 |")
    add("| ---: | ---: | ---: | ---: | ---: | ---: |")
    for p in range(1, positions + 1):
        add("| %d | ×%.2f | ×%.2f | ×%.2f | ×%.2f | +%d |" % (
            p, curve_at(curve, "hp", p), curve_at(curve, "damage", p),
            curve_at(curve, "budget", p), curve_at(curve, "spawn", p),
            int(round(curve_at(curve, "elite", p)))))
    add("")
    add("终章 / 首章：生命 ×%.2f、伤害 ×%.2f、预算 ×%.2f、出怪间隔 ×%.2f。" % (
        curve_at(curve, "hp", positions) / curve_at(curve, "hp", 1),
        curve_at(curve, "damage", positions) / curve_at(curve, "damage", 1),
        curve_at(curve, "budget", positions) / curve_at(curve, "budget", 1),
        curve_at(curve, "spawn", positions) / curve_at(curve, "spawn", 1)))
    add("")

    add("## 3 幕内峰谷")
    add("")
    shape = curve["act_profile"]["shape"]
    add("| 幕 | " + " | ".join(str(i + 1) for i in range(len(shape))) + " |")
    add("| --- | " + " | ".join("---:" for _ in shape) + " |")
    add("| 压力系数 | " + " | ".join("%.2f" % float(v) for v in shape) + " |")
    add("")
    valley = min(range(1, len(shape)), key=lambda i: float(shape[i]) - float(shape[i - 1]))
    add("最低点在第 %d 幕（%.2f），峰值在第 %d 幕（%.2f）：一章之内有一次可以喘息的窗口。" % (
        valley + 1, float(shape[valley]),
        max(range(len(shape)), key=lambda i: float(shape[i])) + 1, max(float(v) for v in shape)))
    add("")

    add("## 4 一个爬行者在不同章节的实际数值（复杂档 · 第 1 幕）")
    add("")
    base_hp = float(enemies["crawler"]["hp"])
    base_damage = float(enemies["crawler"]["damage"])
    add("| 位置 | 生命 | 伤害 | 出怪间隔倍率 |")
    add("| ---: | ---: | ---: | ---: |")
    for p in range(1, positions + 1):
        hp = base_hp * curve_at(curve, "hp", p) * act_profile(curve, 0) * modes["normal"]["hp"]
        dmg = base_damage * curve_at(curve, "damage", p) * act_profile(curve, 0) * modes["normal"]["damage"]
        interval = curve_at(curve, "spawn", p) / max(0.2, act_profile(curve, 0))
        add("| %d | %.1f | %.1f | ×%.2f |" % (p, hp, dmg, interval))
    add("")
    add("> 生命涨 %.0f%%，伤害涨 %.0f%%——**伤害涨得比生命快**，因为血量只决定打多久，"
        "伤害才决定能不能站着打。" % (
            (curve_at(curve, "hp", positions) / curve_at(curve, "hp", 1) - 1) * 100,
            (curve_at(curve, "damage", positions) / curve_at(curve, "damage", 1) - 1) * 100))
    add("")

    add("## 5 公平护栏：每个敌人的预警时长")
    add("")
    floor_seconds = float(curve["fairness"]["reaction_floor"])
    add("下限 `reaction_floor` = %.2f 秒：预警时长按难度缩放后会夹到它之上，"
        "因此难度永远不会通过“看不清”来实现。" % floor_seconds)
    add("")
    add("| 敌人 | 基础预警（代码） | 简单 | 复杂 | 炼狱 |")
    add("| --- | ---: | ---: | ---: | ---: |")
    for kind, seconds in sorted(BASE_WINDUP.items(), key=lambda kv: kv[1]):
        row = [max(floor_seconds, seconds * mode_value(curve, d, "warning")) for d in DIFFICULTIES]
        add("| %s | %.2f 秒 | %.3f | %.3f | %.3f |" % (kind, seconds, row[0], row[1], row[2]))
    add("")
    hard = int(curve["fairness"]["windup_cap_hard"])
    per = int(curve["fairness"]["windup_bonus_per_positions"])
    add("同时蓄力上限：难度基数 + 每 %d 章 +1，硬顶 %d。" % (per, hard))
    add("")
    add("| 位置 | 简单 | 复杂 | 炼狱 |")
    add("| ---: | ---: | ---: | ---: |")
    for p in range(1, positions + 1):
        add("| %d | %d | %d | %d |" % tuple(
            [p] + [min(hard, int(mode_value(curve, d, "windup_cap")) + (p - 1) // per) for d in DIFFICULTIES]))
    add("")

    add("## 6 每幕恢复预算")
    add("")
    add("| 难度 | 预算（× 最大生命） | 极限：110 生命的角色在一幕里最多回多少 |")
    add("| --- | ---: | ---: |")
    for d in DIFFICULTIES:
        fraction = float(curve["recovery"]["per_act_fraction"][d])
        add("| %s | ×%.2f | %.0f 点 |" % (modes[d]["name"], fraction, fraction * 110.0))
    add("")
    add("计入预算：" + "、".join(curve["recovery"]["sources"]) + "。")
    add("")

    add("## 7 玩家成长对照（模型假设，不是实测）")
    add("")
    model = curve["model"]
    add("假设每章约 %d 次升级、其中 %.0f%% 落在伤害通道上。这条假设写在 "
        "`data/difficulty.json → model`，可以被推翻，但必须在同一处改。" % (
            int(model["player_upgrades_per_chapter"]), float(model["player_damage_share"]) * 100))
    add("")
    add("| 位置 | 敌人生命（相对首章） | 敌人伤害（相对首章） |")
    add("| ---: | ---: | ---: |")
    for p in range(1, positions + 1):
        add("| %d | ×%.2f | ×%.2f |" % (
            p, curve_at(curve, "hp", p) / curve_at(curve, "hp", 1),
            curve_at(curve, "damage", p) / curve_at(curve, "damage", 1)))
    add("")
    add("> " + str(model["caveat"]))
    add("")

    add("## 8 逐章场地个性（data/levels.json）")
    add("")
    add("| 章节 | 位置 | 签名主题 | 逐幕主题 | 落焰幕 | 祭坛 |")
    add("| --- | ---: | --- | --- | --- | --- |")
    for cid in sorted(levels, key=lambda k: (levels[k]["position"], k)):
        entry = levels[cid]
        hazards = [str(i + 1) for i, h in enumerate(entry["hazards"]) if h == "ashfall"]
        altar = entry.get("altar", {})
        add("| %s | %d | %s | %s | %s | %s |" % (
            cid, entry["position"], entry["signature"],
            "/".join(str(m) for m in entry["maps"]),
            ("第 " + "、".join(hazards) + " 幕") if hazards else "无",
            str(altar.get("name", "—"))))
    add("")
    add("设计意图（逐章一句话）见 `docs/design/剧情与关卡.md`。")
    add("")
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--write", action="store_true")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    text = build_report()
    if args.write:
        TARGET.write_text(text)
        print("写入 %s（%d 行）" % (TARGET.relative_to(ROOT), len(text.splitlines())))
        return 0
    if args.check:
        if not TARGET.exists() or TARGET.read_text() != text:
            print("docs/design/难度曲线数据表.md 已过期：请运行 python3 tools/difficulty_report.py --write")
            return 1
        print("难度曲线数据表与数据一致")
        return 0
    print(text)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
