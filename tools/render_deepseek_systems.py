#!/usr/bin/env python3
"""Render DeepSeek proposals as separate, clearly scoped design documents."""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "docs" / "research" / "DeepSeek系统设计草案.json"
DEST = ROOT / "docs" / "design"
data = json.loads(SOURCE.read_text())["systems"]

REVIEWS = {
    "伤害系统": "现版已实现发射时锁定伤害、暴击、玩家线性护甲、无敌帧及弹丸命中ID去重；因此草案的百分比护甲公式只能作为v0.3替换方案，不能直接与现有护甲叠加。元素DoT尚未实现，必须先加入独立事件与时间步测试。",
    "成就系统": "现版已有五项DeepSeek文案驱动的离线成就：首杀、百杀、战役通关、复杂通关、炼狱通关；记录到本机ConfigFile，并在人物手记展示。草案的‘同一enemy_id反刷’不适用：实例ID随每个新敌人变化；每日上限与难度加权也会误伤正常单机游玩，因此未采用。成就无数值奖励。",
    "地图设计": "现版三幕共用一块矩形竞技场，仅背景色和遭遇节奏不同。TileMapLayer、墙体导航与多路径都还没有；先做无阻挡的三幕视觉/机关差异，再引入有连通性校验的模板，避免在现有直线刷怪逻辑上直接加阻挡。",
    "玩法设计": "现版已经有幕间守护/追索选择，分别恢复生命和提高伤害；草案‘战斗外决策尚未实现’不准确。下一步让这两个既有选择改变下一幕一场遭遇，保留简洁入口；局内死亡重试与跨幕能量配比先不接入，以免削弱肉鸽单局风险。",
    "等级设计": "现版门槛是8、11、14递增，经验溢出在升级后保留，升级三选一已有实现。草案提议的经验软上限、10级封顶与局外代币没有数据支持，会破坏无尽模式，暂不采用。优先测升级时间、候选池耗尽、重复词条上限和经验结算。",
}

for name, entry in data.items():
    lines = [f"# {name}", "", "> 状态：DeepSeek 提案与工程审核；尚未实现的规则不能当作当前游戏行为。",
             "", f"玩家价值：{entry['player_value']}", "", "## DeepSeek 候选规则", ""]
    lines += [f"- {item}" for item in entry["proposal"]]
    lines += ["", "## 算法与数据流草案", "", entry["algorithm"], "", "## 边界情况", ""]
    lines += [f"- {item}" for item in entry["edge_cases"]]
    lines += ["", "## 可验证条件", ""]
    lines += [f"- {item}" for item in entry["validation"]]
    lines += ["", "## 集成顺序", ""]
    integration = entry["integration"]
    lines += [f"- {item}" for item in integration] if isinstance(integration, list) else [integration]
    lines += ["", "## 现版核对与采纳边界", "", REVIEWS[name], "", "原始输出：[DeepSeek系统设计草案](../research/DeepSeek系统设计草案.json)。数值目标是待验证假设，不是已测结果。", ""]
    (DEST / (name + ".md")).write_text("\n".join(lines))
print("Rendered", len(data), "separate system proposals")
