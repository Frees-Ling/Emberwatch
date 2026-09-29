"""待决策种子数据。

这些是整理文档过程中**真实遇到、需要项目所有者拍板**的选择，
不是在网页里凭空造出来的示例。种子只在对应集合为空时写入，
因此你处理完之后重新执行不会把已决定的事项又变回"待决定"。

用法：
  python3 tools/serve_docs.py --seed        # 写入种子后启动
  python3 -m tools.docsite.seed             # 只写种子
"""

from __future__ import annotations

from . import config, store

SEEDS: dict[str, list[dict]] = {
    "decisions": [
        {
            "question": "旧工作树 Emberwatch-v0.6.0/ 如何处置？",
            "context": (
                "本机有两个内容相同的目录：GameTest/Emberwatch/（当前工作仓库，Git 正常，"
                "main @ ffd5433，七个标签齐全）与 GameTest/Emberwatch-v0.6.0/"
                "（.git 是指向已删除 worktree 的 gitfile，Git 完全不可用）。"
                "已逐文件比对：scripts/、docs/、tests/、tools/、data/ 全部一致，"
                "没有丢失任何未提交的工作；只有 project.godot 被 Godot 编辑器重写过"
                "（去掉了注释头），以及 .import 缓存不同。"
                "本次全部改动都在 GameTest/Emberwatch/ 内完成。"
            ),
            "page": "docs/engineering/文档维护规范.md",
            "options": [
                {"label": "保留旧树不动", "detail": "最保守。旧树继续占磁盘，且它的 Git 仍不可用，"
                                                    "日后误在里面改动会无法提交。",
                 "recommended": "1"},
                {"label": "删除旧树", "detail": "内容已确认等价且已入库，删除可避免日后在两棵树之间"
                                               "改错地方。不可逆，建议先自行确认没有只存在于旧树的东西。"},
                {"label": "重命名留档", "detail": "例如改名为 Emberwatch-v0.6.0-archive/ 并加一个 README 说明"
                                                 "它已废弃，既不占心智也不丢数据。"},
            ],
        },
        {
            "question": "v0.6.0 期间手写的《全函数索引》保留还是移除？",
            "context": (
                "docs/learning/全函数索引/ 共 14,814 行，是手写的。已确认与当前源码漂移："
                "它称 scripts/main.gd 有 146 个函数，实测是 150 个。"
                "新的 docs/code/ 是从源码机械生成的，带行号锚点、形参、返回类型、"
                "静态调用方与相关测试，可一键重新生成。"
                "旧索引里有手写的调用链举例和作者判断，这部分是生成版没有的。"
            ),
            "page": "docs/learning/全函数索引/README.md",
            "options": [
                {"label": "原文保留，标注为历史", "detail": "当前做法。已在卷首加警示说明漂移，"
                                                          "并在导航里与生成版分开列出。保留追溯价值。",
                 "recommended": "1"},
                {"label": "全部删除", "detail": "仓库更干净，14,814 行不再需要维护。"
                                               "代价是丢掉「当时是怎么理解的」这一层记录。"},
                {"label": "只保留卷 1 与卷 8", "detail": "折中：留下 main.gd 那卷（信息密度最高）"
                                                       "与本轮增量卷，其余删除。"},
            ],
        },
        {
            "question": "三处重复的「三档难度倍率表」是否合并？",
            "context": (
                "同一张三档倍率表出现在三个文档里：docs/design/难度设计.md、"
                "docs/design/弹道与难度.md、docs/design/难度曲线数据表.md。"
                "其中「难度曲线数据表」是自动生成的，与测试同数据同公式，是权威来源；"
                "另两处是 v0.2 时代的口径，改数值时不会同步，会变成说谎的副本。"
                "本次只在导航里加了「v0.2 时代口径」的提示，没有改动文档正文。"
            ),
            "page": "docs/design/难度曲线数据表.md",
            "options": [
                {"label": "改为指向权威表", "detail": "把另两处的表替换为一句指向"
                                                     "难度曲线数据表的链接，正文其余内容保留。"
                                                     "消除副本，但改动了两份历史文档的正文。",
                 "recommended": "1"},
                {"label": "维持现状加提示", "detail": "当前做法。不动历史正文，只在导航标注口径。"
                                                     "风险仍在：直接读文档的人看不到导航标注。"},
                {"label": "两处标注为历史归档", "detail": "在文档顶部加「本节数值已被取代」的横幅，"
                                                        "表本身保留。改动最小且不会误读。"},
            ],
        },
        {
            "question": "生成的代码手册（docs/code/）是否入库？",
            "context": (
                "docs/code/ 共 7 个文件、约 14,600 行、约 1.1 MB，全部由 "
                "`python3 tools/serve_docs.py --build` 从源码生成。"
                "入库的好处是离线可读、GitHub 上可直接浏览；"
                "代价是每次重新生成都会产生大 diff，且顶部含生成时间与 HEAD，"
                "会让提交历史变吵。本次已按「入库」处理。"
            ),
            "page": "docs/code/README.md",
            "options": [
                {"label": "继续入库", "detail": "当前做法。可离线/在 GitHub 直接读。"
                                               "建议以后只在代码有实质变化时重新生成，避免无意义 diff。",
                 "recommended": "1"},
                {"label": "不入库，只保留生成器", "detail": "把 docs/code/ 加进 .gitignore，"
                                                          "改为本地按需生成。仓库干净，但换台机器就没有手册。"},
                {"label": "入库但去掉易变头部", "detail": "把人读的说明留在仓库，"
                                                        "生成时间与 HEAD 只写进网页端。折中方案，需改生成器。"},
            ],
        },
    ],
}


def run(verbose: bool = True) -> dict[str, int]:
    """写入种子。对应集合已有记录时跳过，避免覆盖你的决定。"""
    written: dict[str, int] = {}
    for collection, records in SEEDS.items():
        if store.list_records(collection):
            written[collection] = 0
            if verbose:
                print(f"  {config.COLLECTIONS[collection]}：已有记录，跳过种子")
            continue
        count = 0
        for record in records:
            store.create(collection, record)
            count += 1
        written[collection] = count
        if verbose:
            print(f"  {config.COLLECTIONS[collection]}：写入 {count} 条待决策")
    return written


if __name__ == "__main__":
    print("写入待决策种子：")
    run()
