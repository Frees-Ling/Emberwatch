#!/usr/bin/env python3
"""Generate reviewable Chinese design drafts via DeepSeek; key from environment only."""

import json
import os
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "research" / "DeepSeek文本草案.json"

TASKS = {
    "lan": "为《余烬守望》角色岚（女性归城守夜人，机动冲刺）写剧情。世界：灰潮侵蚀三座灯塔，织灯人弥是同伴；三幕竞技场依次为外城、钟楼、炉心；主题是救人与真相之间的选择。输出JSON对象：id='lan'、intro(50-85汉字)、dialogue(长度恰好为2的JSON字符串数组，每个字符串是两人对话，用\\n换行)、ending(45-70汉字)。岚必须存活，不得使用男性代词，写具体事件和人物改变，不要空泛口号。",
    "yin": "为《余烬守望》角色砚（女性钟楼弩手，精准穿透）写剧情。世界：灰潮侵蚀三座灯塔，织灯人弥是同伴；三幕竞技场依次为外城、钟楼、炉心；砚手持失踪者名单，曾射断结界绳索。输出JSON对象：id='yin'、intro(50-85汉字)、dialogue(长度恰好为2的JSON字符串数组，每个字符串是两人对话，用\\n换行)、ending(45-70汉字)。砚必须存活；让过去行为带来可理解的后果，保持克制。",
    "suo": "为《余烬守望》角色朔（男性炉心执灯者，近战守护）写剧情。世界：灰潮侵蚀三座灯塔，织灯人弥是同伴；三幕竞技场依次为外城、钟楼、炉心；朔从灰岩醒来，旧誓是灯不熄守卫不退。输出JSON对象：id='suo'、intro(50-85汉字)、dialogue(长度恰好为2的JSON字符串数组，每个字符串是两人对话，用\\n换行)、ending(45-70汉字)。必须让朔存活、离开炉心并主动帮助他人；不要写自焚、石化、死亡。探索誓言和个人意志，写具体行动。",
    "design": "你是专业2D动作肉鸽设计师，为《余烬守望》提出3项可在现有三幕竞技场中逐步实现的创新机制。现有系统：3角色、自动/鼠标连续引导弹道、有限视野炼狱、遗物、商店、4类新敌人、角色剧情自动推进。输出JSON对象含ideas数组恰好3项。每项字段name、player_decision、rule、tradeoff、failure_case、validation，全部中文。至少一项把灯塔/视野与战斗结合，一项让剧情抉择真实影响遭遇。避免需要全新地图、多人、在线服务；明确可测试条件。",
}


def ask(item):
    name, prompt = item
    payload = {"model": "deepseek-flash", "thinking": {"type": "disabled"},
               "messages": [{"role": "system", "content": "你仅输出一个合法JSON对象，不写Markdown代码块。dialogue字段必须是两个字符串组成的JSON数组，不是单个字符串。"},
                            {"role": "user", "content": prompt}],
               "response_format": {"type": "json_object"}, "max_tokens": 1900}
    request = urllib.request.Request("https://api.deepseek.com/chat/completions",
        data=json.dumps(payload, ensure_ascii=False).encode("utf-8"),
        headers={"Authorization": "Bearer " + os.environ["DEEPSEEK_API_KEY"],
                 "Content-Type": "application/json"})
    with urllib.request.urlopen(request, timeout=100) as response:
        result = json.load(response)
    choice = result["choices"][0]
    if choice.get("finish_reason") != "stop":
        raise ValueError(f"{name}: finish_reason={choice.get('finish_reason')}")
    content = choice["message"]["content"]
    if not content:
        raise ValueError(f"{name}: empty content")
    return name, json.loads(content)


def main():
    if not os.environ.get("DEEPSEEK_API_KEY"):
        raise SystemExit("Set DEEPSEEK_API_KEY in the environment")
    with ThreadPoolExecutor(max_workers=4) as pool:
        responses = dict(pool.map(ask, TASKS.items()))
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps({"model": "deepseek-flash", "purpose": "剧情及玩法创意草案；须人工审核后才能入游戏", "drafts": responses}, ensure_ascii=False, indent=2) + "\n")
    for key in ("lan", "yin", "suo"):
        data = responses[key]
        if data.get("id") != key or not all(data.get(k) for k in ("intro", "dialogue", "ending")) or len(data["dialogue"]) != 2:
            raise ValueError(f"Invalid character draft: {key}; keys={list(data)}; dialogue_type={type(data.get('dialogue')).__name__}")
    if len(responses["design"].get("ideas", [])) != 3:
        raise ValueError("Invalid design draft")
    print("Saved", OUT, "characters=3 ideas=3")


if __name__ == "__main__":
    main()
