#!/usr/bin/env python3
"""生成 data/levels.json：每一章的**场地个性**（逐幕地图主题、逐幕落焰、祭坛）。

为什么要单独一个数据文件，而不是直接改 story_*.json：
  1 三个剧情文件加起来 300 KB 且格式不统一（同一类数组有的单行有的多行），
    任何"读进来再写回去"的处理都会产生整文件重排的大 diff，评审时看不出改了什么；
  2 关卡设计与剧情文本是两类改动，混在一起以后无法单独回退；
  3 `data/levels.json` 是**一份可以逐行读的表**，StoryGraph 在 mission_for() 里合并它，
    章节 JSON 保持原样。

这个脚本只写 data/levels.json，不碰任何剧情文件。用法：
  python3 tools/apply_v06_levels.py            # 写文件
  python3 tools/apply_v06_levels.py --check    # 只校验，不写（CI/自检用）
"""
import argparse
import json
import pathlib

ROOT = pathlib.Path(__file__).resolve().parents[1]

# 每章的签名场地主题：一章 6 幕里有 4 幕落在它身上。
# 依据是该章的叙事场景（在 docs/design/剧情与关卡.md 里逐条写明，"为什么是这张图"）。
SIGNATURE = {
    "lan_1_gate": ("plain", "外城灰石：断灯城门前的开阔地，城门风从缺口灌进来"),
    "lan_2_tower": ("wind", "失声钟楼：楼身两侧都是风道，钟不响但风一直在"),
    "lan_3_yin": ("plain", "钟楼下的对峙：弩手需要一个没有地形干扰的清楚射界"),
    "lan_4_together": ("mire", "弩位灯走廊：灰潮从走廊两端漫上来"),
    "lan_4_alone": ("mire", "灰潮中段：她独自走进最深的一段灰潮"),
    "lan_5_gate_of_ash": ("plain", "炉心闸门：门前是唯一的硬地，也是唯一的退路"),
    "lan_6_heart": ("wind", "余烬炉心：炉心抽风，火与灰都在动"),
    "yin_1_list": ("frostfield", "折角名单：外城北面的霜原，名单上第一个名字冻在这里"),
    "yin_2_rope": ("wind", "绳索扣：钟壁外的吊索迎风，射断它的那晚也在刮风"),
    "yin_3_suo": ("frostfield", "灰岩执灯者：灰岩在霜里更脆，脚下一直打滑"),
    "yin_4_wake": ("plain", "记起名字的人：她需要一个能站住的地方把名字刻完"),
    "yin_4_leave": ("frostfield", "无声走廊：走廊结霜，脚步声被吸掉"),
    "yin_5_names": ("wind", "钟壁上的空行：钟壁向外，风把刻痕吹平"),
    "yin_6_arrow": ("wind", "最后一支箭：最后一支箭是在风里射出去的"),
    "suo_1_awake": ("mire", "灰岩中醒来：他醒来时半个身子还在灰潮里"),
    "suo_2_lan": ("frostfield", "城门下的守夜人：城门吊索在霜夜里最脆"),
    "suo_3_together": ("mire", "外城灯阵：灯阵立在浅沼上，潮一涨就要重新点"),
    "suo_3_oath": ("wind", "独守者的夜：没有人在旁边挡风"),
    "suo_4_memory": ("frostfield", "旧我：旧我站在结霜的地方，一直没走"),
    "suo_5_repair": ("plain", "修灯的人：修灯需要一块平地和一个不会被打断的位置"),
    "suo_6_light": ("wind", "炉心的旧誓：炉心抽风的同一阵风，吹了十二年"),
}

THEMES = ["plain", "frostfield", "mire", "wind"]

# 落焰密度随章节位置增长：灰潮越深，火与灰落得越密。
# 位置 → 哪几幕落焰（0 起）。
HAZARD_BY_POSITION = {
    1: [3],
    2: [3],
    3: [2, 3],
    4: [2, 3],
    5: [2, 3, 4],
    6: [2, 3, 4],
}

# 余烬祭坛：风险换收益。只在叙事上"值得拿命去换"的章节出现，
# 每章的奖励不同，于是同一个机制在不同章节是不同的抉择。
# charge=充能秒数，risk=充能期间受伤倍率，wave=充能期间每隔多久引怪、引几只。
ALTARS = {
    "lan_2_tower": {"charge": 4.0, "risk": 1.35, "boon": {"resource_max": 25},
                    "text": "余温/弩势/灯愿上限 +25%", "name": "钟芯余烬"},
    "lan_4_alone": {"charge": 5.0, "risk": 1.55, "boon": {"damage": 10},
                    "text": "本局弹丸伤害 +10", "name": "灰潮祭坛"},
    "lan_5_gate_of_ash": {"charge": 6.0, "risk": 1.6, "boon": {"skill_reset": 1, "damage": 8},
                          "text": "技能立刻就绪，且弹丸伤害 +8", "name": "闸前余烬"},
    "lan_6_heart": {"charge": 6.0, "risk": 1.6, "boon": {"max_hp": 25},
                    "text": "生命上限 +25", "name": "炉心余烬"},
    "yin_1_list": {"charge": 4.0, "risk": 1.35, "boon": {"speed": 18},
                   "text": "本局移动速度 +18", "name": "折角祭坛"},
    "yin_4_leave": {"charge": 5.0, "risk": 1.5, "boon": {"aid": 1},
                    "text": "三类补给各 +1", "name": "静默祭坛"},
    "yin_5_names": {"charge": 4.5, "risk": 1.4, "boon": {"gold": 40},
                    "text": "灰币 +40（行商只在本局有效）", "name": "刻名祭坛"},
    "suo_1_awake": {"charge": 4.5, "risk": 1.3, "boon": {"max_hp": 18},
                    "text": "生命上限 +18", "name": "灰岩祭坛"},
    "suo_3_oath": {"charge": 5.0, "risk": 1.5, "boon": {"armor": 2},
                   "text": "本局护甲 +2（上限 8）", "name": "独守祭坛"},
    "suo_5_repair": {"charge": 5.0, "risk": 1.45, "boon": {"damage": 8},
                     "text": "本局弹丸伤害 +8", "name": "修灯祭坛"},
}


def act_maps(signature: str, position: int) -> list:
    """6 幕的地图主题：签名主题占 4 幕，另外 2 幕是与它不同的对照主题。

    第 1 幕与收尾幕一定是签名主题——开场与收尾决定玩家记住哪张图。
    对照主题按章节位置轮换，因此三张不同的图不会总落在同样的幕上。
    """
    others = [t for t in THEMES if t != signature]
    contrast_a = others[(position - 1) % len(others)]
    contrast_b = others[position % len(others)]
    return [signature, signature, contrast_a, signature, contrast_b, signature]


def act_hazards(position: int, total_acts: int = 6) -> list:
    wanted = set(HAZARD_BY_POSITION.get(position, [3]))
    return ["ashfall" if i in wanted and i < total_acts else "none" for i in range(total_acts)]


def build(chapters: list) -> dict:
    levels = {}
    for chapter in chapters:
        cid = chapter["id"]
        position = int(chapter.get("index", 1))
        signature, reason = SIGNATURE.get(cid, ("plain", "未指定，使用标准战场"))
        acts = chapter.get("objective", {}).get("acts", [])
        entry = {
            "position": position,
            "signature": signature,
            "signature_reason": reason,
            "maps": act_maps(signature, position)[: len(acts)],
            "hazards": act_hazards(position, len(acts)),
        }
        altar = ALTARS.get(cid)
        if altar:
            entry["altar"] = {
                "name": altar["name"],
                "charge": altar["charge"],
                "risk_damage": altar["risk"],
                "wave_every": 7.0,
                "wave_count": 2,
                "boon": altar["boon"],
                "boon_text": altar["text"],
                "hint": "站进符文圈不要离开；充能期间受伤 ×%.1f" % altar["risk"],
            }
        levels[cid] = entry
    return levels


def load_chapters() -> list:
    result = []
    for name in ["story_lan.json", "story_suo.json", "story_yin.json"]:
        result += json.loads((ROOT / "data" / name).read_text())
    return result


def build_document() -> dict:
    chapters = load_chapters()
    positions = sorted({int(c.get("index", 1)) for c in chapters})
    return {
        "version": 1,
        "summary": (
            "每一章的场地个性（v0.6.0）：逐幕地图主题、逐幕落焰、以及可选的余烬祭坛。"
            "由 tools/apply_v06_levels.py 生成，StoryGraph.mission_for() 在装配章节任务时合并。"
            "**章节 JSON 不被修改**——关卡设计与剧情文本是两类改动，混在一起以后无法单独回退。"
        ),
        "why": (
            "v0.5.0 的 21 章共用同一套幕骨架：第 1 幕恒为 plain、第 3 幕恒为 frostfield、"
            "第 4 幕恒为 wind、第 5 幕恒为 mire、第 6 幕恒为 wind，落焰恒定落在第 4/5 幕。"
            "也就是说每一章的**地面与场地机关完全一样**，章节差异只体现在文本、敌种和数值上。"
            "本文件让每章有 4/6 幕落在它自己的签名主题上，落焰密度随章节位置增长。"
        ),
        "rules": {
            "act_map_pattern": "签名主题占第 1/2/4/6 幕，第 3/5 幕为对照主题（按章节位置轮换）",
            "hazard_by_position": {str(k): v for k, v in sorted(HAZARD_BY_POSITION.items())},
            "hazard_note": "落焰密度随章节位置增长（第 1~2 章 1 幕、第 3~4 章 2 幕、第 5~6 章 3 幕）：灰潮越深，火与灰落得越密。",
            "altar_note": "祭坛只在叙事上值得拿命去换的 10 章出现，每章奖励不同；位置缺省时由主控制器按主灯/场地中心推导，避免压住任务目标。",
        },
        "levels": {k: levels_sorted(k, v) for k, v in sorted(build(chapters).items())},
    }


def levels_sorted(_key, value):
    return value


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    document = build_document()
    target = ROOT / "data" / "levels.json"
    text = json.dumps(document, ensure_ascii=False, indent=2) + "\n"
    if args.check:
        if not target.exists():
            print("缺少 data/levels.json")
            return 1
        if target.read_text() != text:
            print("data/levels.json 与生成器不一致：请运行 python3 tools/apply_v06_levels.py")
            return 1
        print("data/levels.json 与生成器一致（%d 章）" % len(document["levels"]))
        return 0
    target.write_text(text)
    print("写入 %s（%d 章，%d 个祭坛）" % (
        target.relative_to(ROOT), len(document["levels"]),
        sum(1 for v in document["levels"].values() if "altar" in v)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
