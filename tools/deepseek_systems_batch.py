#!/usr/bin/env python3
"""Ask DeepSeek for reviewable, separate system-design drafts."""

import json
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from deepseek_text_batch import ask

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "research" / "DeepSeek系统设计草案.json"
CONTEXT = "《余烬守望》是Godot 4的2D俯视三幕单机动作肉鸽，现有3角色、简单自动追踪/复杂鼠标持续引导/炼狱有限视野、9种敌人、遗物、商店、经验升级、3幕剧情。请提出v0.3可渐进实现方案，勿把尚未实现的建议写成已完成。"
TOPICS = {
    "伤害系统": "设计伤害管线：基础伤害、来源倍率、暴击、护甲减伤、元素状态、最终伤害、浮字反馈；考虑穿透/反弹的单目标重复命中去重、数值上限、无敌帧、确定性测试。给出清楚公式与一组算例，不要虚构已实现。",
    "成就系统": "设计单机离线成就：事件驱动、持久化、版本迁移、反刷、难度归因与无尽模式；列出5个具体成就及可验证触发条件，避免鼓励伤害自虐或大量重复劳动。",
    "地图设计": "设计三幕竞技场外城/钟楼/炉心的地形差异、机关、出生安全区、路线与视野公平性；优先不依赖新图片的大地块和程序化元素，说明种子可重现、路径连通检查与失败回退。",
    "玩法设计": "设计战斗外再增加2种决策：灯塔能量与幕间剧情选择影响下一幕遭遇；说明如何与角色技能、弹道和难度互动，避免菜单过多，给出失败时玩家仍能挽回的路径。",
    "等级设计": "设计局内经验等级与局外成就解锁分离：当前经验门槛依次8、11、14等每级+3，初始1级；升级三选一无放回；设计曲线、重复词条递减、软上限、经验溢出处理和固定种子模拟验收。",
}


def draft(item):
    name, topic = item
    prompt = (CONTEXT + "\n" + topic + "\n仅输出JSON对象，字段必须有 title(专题名)、player_value、current_state(一句话，现有可据上下文推断的状态)、proposal(3-5个简短字符串组成的数组)、algorithm(公式或事件流程，必须可实现)、edge_cases(2-3字符串数组)、validation(2-3可量测验收项字符串数组)、integration(分阶段集成顺序，短字符串)。所有字段均为中文；不要给虚构数据结论。")
    return ask((name, prompt))


def main():
    with ThreadPoolExecutor(max_workers=5) as pool:
        result = dict(pool.map(draft, TOPICS.items()))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps({"model": "deepseek-flash", "status": "待技术审核草案", "systems": result}, ensure_ascii=False, indent=2) + "\n")
    for name, data in result.items():
        if not all(data.get(k) for k in ("title", "player_value", "proposal", "algorithm", "edge_cases", "validation", "integration")):
            raise ValueError(f"Incomplete draft: {name}")
    print("Saved", OUT, "systems=5")


if __name__ == "__main__":
    main()
