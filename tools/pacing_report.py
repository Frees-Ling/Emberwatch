#!/usr/bin/env python3
"""章节节奏测算表：用同一套公式生成 docs/design/章节节奏表.md。

模型口径（**预测，不是实测**）：
  dps        = player_damage / player_interval      —— 开局构筑，不含升级/暴击/穿透
  warden     = 守卫基础生命 × 章节 scale × warden.hp_scale / dps
  duel 下限  = first + interval × (oaths - 1) + windup × oaths   —— 钟声是设计好的时钟
  章节时长   = 目标达成时间 + 守卫时间（声明了守卫的章节必须打到守卫倒下）
  目标达成   = survive/defend 取 max(duration, kills × kill_seconds)；purge 取 kills × kill_seconds

运行 `python3 tools/pacing_report.py` 更新文档；`tests/pacing.gd` 用同样的数据做断言。
"""
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[1]
PACING = json.loads((ROOT / "data/pacing.json").read_text(encoding="utf-8"))
ENEMIES = json.loads((ROOT / "data/enemies.json").read_text(encoding="utf-8"))
MODEL = PACING["model"]
TARGETS = PACING["targets"]
DPS = MODEL["player_damage"] / MODEL["player_interval"]


def chapters():
    result = []
    for name in ["story_lan.json", "story_yin.json", "story_suo.json"]:
        result.extend(json.loads((ROOT / "data" / name).read_text(encoding="utf-8")))
    return result


def act_seconds(act, chapter=None):
    act = _merged(act, chapter)
    """单幕的预测秒数：与 tests/pacing.gd 同一套公式。"""
    kind = str(act.get("kind", "survive"))
    if kind == "duel":
        return duel_seconds(act)
    kills = int(act.get("kills", 0) or 0)
    duration = float(act.get("duration", 0) or 0)
    by_kills = kills * MODEL["kill_seconds"]
    if kind == "purge":
        base = by_kills
    elif kind == "defend":
        base = duration
    else:
        base = max(duration, by_kills)
    return base + warden_seconds(act)


def _merged(act, chapter):
    """幕没有声明 bell/target/warden 时回落到章级声明：决斗幕与收尾幕用的是同一套对象。"""
    if not chapter:
        return act
    objective = chapter.get("objective", {})
    merged = dict(act)
    for key in ["bell", "target", "warden", "scale"]:
        if key not in merged and key in objective:
            merged[key] = objective[key]
    return merged


def duel_seconds(act):
    bell = act.get("bell") or {}
    if not bell:
        return 0.0
    oaths = int(bell.get("oaths", 3))
    floor = (float(bell.get("first", 4.0)) + float(bell.get("interval", 9.0)) * (oaths - 1)
             + float(bell.get("windup", 2.4)) * oaths)
    target = act.get("target") or {}
    kind = str(target.get("kind", "brute"))
    base = float(ENEMIES.get(kind, {}).get("hp", 100))
    hp = base * float(act.get("scale", 1.0)) * float(target.get("hp_scale", 1.0)) * MODEL["elite_hp_multiplier"]
    return floor + hp / DPS


def warden_seconds(act):
    kind = str(act.get("warden_kind", "none"))
    if kind in ("none", ""):
        return 0.0
    base = float(ENEMIES.get(kind, {}).get("hp", 100))
    hp = base * float(act.get("scale", 1.0)) * float(act.get("warden_hp", 1.0))
    return hp / DPS


def story_seconds(chapter):
    """过场阅读时间：章节自身的台词 + **每一幕打完之后的幕间节拍**。

    v0.5 验收反馈"节奏表里每章过场只有 15~41 秒"——查因是这里只数了章节台词，
    没数幕间节拍（每章 6 幕，每幕 3 条）。玩家实际读到的字比表里的多一倍以上，
    表却没算，等于把叙事量少报了一半。现在按同一个阅读速度一起计入。
    """
    total = 0
    for key in ["lines", "outcome_lines"]:
        for line in chapter.get(key, []) or []:
            if isinstance(line, dict):
                total += len(str(line.get("text", "")))
    for variant in chapter.get("variants", []) or []:
        for line in variant.get("lines_add", []) or []:
            if isinstance(line, dict):
                total += len(str(line.get("text", "")))
    for act in (chapter.get("objective") or {}).get("acts", []) or []:
        for line in act.get("after", []) or []:
            if isinstance(line, dict):
                total += len(str(line.get("text", "")))
        for variant in act.get("after_if", []) or []:
            for line in variant.get("lines_add", []) or []:
                if isinstance(line, dict):
                    total += len(str(line.get("text", "")))
    return total / MODEL["reading_chars_per_second"]


def main() -> int:
    targets = PACING["targets"]
    rest = float(targets["rest_seconds"])
    rows = []
    routes = {}
    for chapter in chapters():
        acts = (chapter["objective"].get("acts") or [{}])
        seconds = [act_seconds(act, chapter) for act in acts]
        rest_total = rest * max(0, len(acts) - 1)
        combat = sum(seconds)
        story = story_seconds(chapter)
        routes.setdefault(str(chapter.get("route")), []).append(combat + story + rest_total)
        rows.append({
            "id": chapter["id"], "title": str(chapter.get("title", "")),
            "acts": len(acts), "combat": combat, "rest": rest_total, "story": story,
            "total": combat + story + rest_total,
            "longest": max(seconds) if seconds else 0.0,
            "shortest": min(seconds) if seconds else 0.0,
            "maps": "/".join(str(a.get("map", "-")) for a in acts),
        })

    lines = [
        "# 章节节奏表（v0.5.0 长夜分段 · 多幕结构）",
        "",
        "由 `python3 tools/pacing_report.py` 生成；阈值与公式来自 `data/pacing.json`。",
        f"**这是预测，不是实测。** {MODEL['caveat']}",
        "",
        f"口径：DPS = {MODEL['player_damage']:.0f} / {MODEL['player_interval']:.2f} = {DPS:.1f}；"
        f"普通敌人按 {MODEL['kill_seconds']:.1f} 秒一只；每次幕间休整按 {rest:.0f} 秒；中文阅读按 {MODEL['reading_chars_per_second']:.0f} 字/秒。",
        "『过场』一列含**章节台词 + 每一幕打完之后的幕间节拍**（每章 6 幕 × 3 条），"
        "不是只算开场那几句——v0.5 验收反馈「过场只有 15~41 秒」就是这里漏算造成的。",
        f"目标：每章 {targets['chapter_min_seconds'] / 60:.0f}~{targets['chapter_max_seconds'] / 60:.0f} 分钟，"
        f"每幕 {targets['act_min_seconds'] / 60:.1f}~{targets['act_max_seconds'] / 60:.1f} 分钟。",
        "",
        "| 章节 | 幕数 | 战斗(s) | 休整(s) | 过场(s) | 合计(min) | 最长幕(s) | 最短幕(s) | 地图轮换 |",
        "| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |",
    ]
    for row in rows:
        lines.append("| {id} {title} | {acts} | {combat:.0f} | {rest:.0f} | {story:.0f} | {total:.1f} | {longest:.0f} | {shortest:.0f} | {maps} |".format(
            **{**row, "total": row["total"] / 60.0}))
    lines += ["", "## 路线合计", "", "| 路线 | 章节合计(min) | 战斗占比 |", "| --- | ---: | ---: |"]
    grand = 0.0
    for route in sorted(routes):
        values = routes[route]
        grand += sum(values)
        route_rows = [r for r in rows if r["id"].startswith(route)]
        combat = sum(r["combat"] for r in route_rows)
        total = sum(r["total"] for r in route_rows)
        lines.append(f"| {route} | {total / 60:.0f} | {combat / max(1.0, total):.0%} |")
    lines += [
        "",
        f"三条路线合计约 {grand / 60:.0f} 分钟。",
        "",
        "## 已知偏差",
        "",
        "- 未计入玩家走位、闪避与失误造成的输出损失；这部分会把实际时长拉长。",
        "- 未计入升级、暴击、穿透、道具与休整增益带来的 DPS 增长；这部分会把实际时长缩短。",
        "- 两者方向相反、量级未知，因此本表只能用于章节之间的横向比较。",
        "- **真人试玩仍是空白**：本表不能替代试玩记录，也不能作为“平衡已完成”的证据。",
        "- 首轮机器跑测只覆盖单章（见 tests/pacing.gd 的机器人下限跑测），不是 21 章全量实测。",
    ]
    (ROOT / "docs/design/章节节奏表.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"已更新 docs/design/章节节奏表.md（{len(rows)} 章，合计 {grand / 60:.0f} 分钟）")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
