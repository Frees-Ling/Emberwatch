#!/usr/bin/env python3
"""PreToolUse 护栏：禁止绕过 tools/test_isolated.py 直接运行 tests/*.gd。

为什么需要它（本项目真实事故，见 AGENTS.md 与 docs/qa/测试与试玩.md）：
  多个工作树共用同一个真实 user://（~/Library/Application Support/Godot/app_userdata/
  余烬守夜人 · Emberwatch）。测试脚本会写 story.cfg / achievements.cfg / debug-backup/，
  直接运行就会污染开发者的真实进度——曾经发生过。

  tools/test_isolated.py 把项目复制到临时目录、把 user:// 指向 EmberwatchSandbox-*，
  跑完删除，并在结束时比对真实存档的 SHA256。任何测试都必须走它。

  tests/isolate_guard.gd 已会让非隔离的测试自行退出（退出码 2），本护栏是第二道防线：
  拦下命令本身，避免把「护栏拒绝」误读成「测试失败」，也防止新增的测试脚本忘记调用
  require_sandbox 时直接落盘。

────────────────────────────────────────────────────────────────────────
为什么是结构化判定，而不是正则匹配子串

第一版用三条子串/正则判断：命令里出现 godot、出现 --script 指向 tests/、
且**没有出现过** test_isolated.py。实测 12 个用例里 6 个判定错误（`--selftest` 可复现）：

  漏拦（本该拦截却放行）：
    godot --script TESTS/smoke.gd
        拦截侧正则没加 IGNORECASE，而 macOS 文件系统默认不区分大小写，
        TESTS/ 会解析到真实的 tests/ 目录。
    cd tests && godot --script smoke.gd
        --script 的实参里不含 "tests/"，但工作目录已经在 tests/ 里。
    godot --path tests --script smoke.gd
        同上：--path 换掉了项目根，脚本名本身看不出是测试。
    godot --script tests/x.gd ; echo test_isolated.py
    godot --script tests/x.gd  # 别用 test_isolated.py，太慢
    echo '跑 test_isolated.py' && godot --script tests/x.gd

  后三条是**放行侧的子串匹配**造成的：命令里任何位置出现过 test_isolated.py 就放行。
  这不只是"能被故意绕过"，更是**无意触发**——写一句中文注释解释"这里要走
  test_isolated.py"，就足以让护栏静默失效。而失效时不报错、不提示，
  看起来和"检查通过"完全一样，这是最危险的部分。

现在改成结构化判定：用 shlex 把命令切成若干简单命令，逐段检查——
这一段有没有跑 godot、脚本实参解析后是不是落在 tests/ 里、
前面的 cd 与 --path 有没有改变工作目录。判定只看结构，不看"字符串里出现了什么"。
于是上面 6 条全部拦下，而 `python3 tools/test_isolated.py --suites field` 仍然稳定放行
（它整条命令里根本没有跑 godot 的段）。**放行侧不再需要 allowlist**——护栏要禁止的是
"godot 去跑 tests/ 下的脚本"这件事本身，而不是"某个文件名有没有被提到"。

────────────────────────────────────────────────────────────────────────
第三版补的三个缺口（均实测复现后才修）

  1. 换行没有被当作命令分隔符。
     shlex 的 whitespace_split 会把换行当空白吃掉，于是多行命令被并成**一段**，
     而取 --script 时只有最后一个生效。实测：
         godot --script tests/a.gd
         godot --script tools/foo.gd
     判定为放行——第一行的测试脚本被第二行的良性脚本掩盖了。
     现在先按行切分再逐行切词，并让 cd 的工作目录**跨行保持**。

  2. Godot 的短参 `-s`。
     Godot 官方就是 `-s, --script <script>`，第二版只认 --script，
     `godot -s tests/smoke.gd` 实测放行。

  3. 通过环境变量间接引用 Godot。
     CLAUDE.md 明确鼓励用 $EMBERWATCH_GODOT 覆盖 Godot 路径，而第二版靠
     os.path.basename 命中的是字面量 godot；变量名里的下划线是词字符，
     `$EMBERWATCH_GODOT --script tests/smoke.gd` 实测放行。
     现在：token 里出现 emberwatch_godot 即视为 godot；程序名本身是未展开的
     变量引用（$VAR / ${VAR}）时也保守视为 godot。

────────────────────────────────────────────────────────────────────────
失败时的取态

  - 读不懂 stdin 的 JSON、payload 形状不对、内部异常：放行，且**绝不写非零退出码**——
    异常不能变成"看起来像拦截成功"。这是唯一无法避免的开口。
  - 命令能读但 shlex 切不开（引号不闭合等）：走保守正则回退，宁可多拦一次也不漏放。
    误拦的代价是重试一次并读到清晰提示；漏放的代价是真实存档被污染，且不可逆。

退出码 2 = 阻止本次工具调用，stderr 内容回给模型。
自检：python3 .claude/hooks/guard-isolation.py --selftest

已知且刻意接受的误拦：
  - heredoc / 多行脚本里的示例行会被当成真命令拦下；写在引号里的 echo 文本不受影响。
  - 本护栏看不见的形态（不要误读成"被允许"）：脚本内部 subprocess 调起的 Godot；
    导出包 builds/macos/Emberwatch.app（文件名不含 godot 字样）。
"""
import json
import os
import re
import shlex
import sys

## 可执行文件名形如 godot / godot4 / godot.exe。macOS 上的
## /Applications/Godot.app/Contents/MacOS/Godot 由 basename 命中同一条规则。
GODOT_NAME = re.compile(r"^godot\d*(\.exe)?$")
## 递归展开 `<shell> -c "<命令>"`：否则 sh -c 里嵌的 godot 调用整段都看不见。
SHELLS = {"sh", "bash", "zsh", "dash", "ksh", "ash"}
SHELL_C_MAX_DEPTH = 3
SEPARATORS = {";", "&&", "||", "|", "&"}
ASSIGNMENT = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*=")
## 未展开的变量引用：$VAR / ${VAR} / "$VAR"
VARIABLE_REF = re.compile(r"^[\"']?\$\{?[A-Za-z_][A-Za-z0-9_]*\}?[\"']?$")
## CLAUDE.md 鼓励用这个变量覆盖 Godot 路径，它展开后就是 Godot 可执行文件。
GODOT_ENV_HINT = "emberwatch_godot"
## 包装命令：跳过它们才能看到真正的程序名（env FOO=1 godot ...）。
WRAPPERS = {"env", "command", "nohup", "exec"}
## Godot 的脚本参数：-s 与 --script 等价。
SCRIPT_FLAGS = ("--script", "-s")


def _tokenize(command):
    """切词。

    commenters 必须清空：`godot --script tests/x.gd  # 说明` 里的注释若被当成注释吃掉，
    后半截会消失，而这恰好掩盖了真相。注释只是普通 token，不影响结构判定。
    """
    lexer = shlex.shlex(command, posix=True, punctuation_chars=";&|<>")
    lexer.whitespace_split = True
    lexer.commenters = ""
    return list(lexer)


def _split(tokens):
    """按 shell 操作符切成若干"简单命令"，每段是一串 token。"""
    segments = []
    current = []
    for token in tokens:
        if token in SEPARATORS:
            if current:
                segments.append(current)
                current = []
        else:
            current.append(token)
    if current:
        segments.append(current)
    return segments


def _unwrap_shell_c(segment, depth):
    """把 `<shell> -c <字符串>` 换成那个字符串切出来的段。"""
    if depth >= SHELL_C_MAX_DEPTH:
        return [segment]
    for index in range(len(segment) - 2):
        if os.path.basename(segment[index]).lower() in SHELLS and segment[index + 1] == "-c":
            try:
                inner = _split(_tokenize(segment[index + 2]))
            except ValueError:
                return [segment]
            result = []
            for piece in inner:
                result.extend(_unwrap_shell_c(piece, depth + 1))
            return result
    return [segment]


def _all_segments(command):
    """整条命令 → 简单命令列表。

    **先按行切分**：换行是命令分隔符。若把它当空白吃掉，多行命令会并成一段，
    而取脚本实参时只有最后一个生效，第一行的测试脚本就被后面的良性脚本掩盖了。
    """
    result = []
    for line in command.splitlines():
        if not line.strip():
            continue
        for segment in _split(_tokenize(line)):
            result.extend(_unwrap_shell_c(segment, 0))
    return result


def _program_token(segment):
    """跳过 `VAR=value` 前缀与 env/nohup 之类包装，返回真正的程序名。"""
    for token in segment:
        if ASSIGNMENT.match(token):
            continue
        if os.path.basename(token).lower() in WRAPPERS:
            continue
        return token
    return ""


def _runs_godot(segment):
    """这一段是否在跑 godot。

    检查**每一个** token 而不是只看 argv[0]：这样 `env FOO=1 godot ...`、
    `nice godot ...` 这类包装不需要逐个枚举，少一个枚举就少一个漏洞。
    """
    program = _program_token(segment)
    if program and VARIABLE_REF.match(program):
        # 程序名是个未展开的变量（$EMBERWATCH_GODOT、$GODOT ...）。无从判断它指向什么，
        # 保守视为 godot：调用方还要看到 --script 指向 tests/ 才会拦，误伤面极小。
        return True
    for token in segment:
        lowered = token.lower()
        if GODOT_NAME.match(os.path.basename(lowered)):
            return True
        if "godot.app" in lowered:
            return True
        ## 变量名里的下划线是词字符，basename 匹配不到字面量 godot，必须单独认。
        if GODOT_ENV_HINT in lowered:
            return True
    return False


def _script_and_project(segment):
    """取出脚本实参与 --path 实参（--script / -s，支持 `--x v` 与 `--x=v` 两种写法）。"""
    script = None
    project = None
    index = 0
    while index < len(segment):
        token = segment[index]
        matched_flag = None
        for flag in SCRIPT_FLAGS:
            if token == flag:
                matched_flag = flag
                break
            if token.startswith(flag + "="):
                script = token.split("=", 1)[1]
                matched_flag = "done"
                break
        if matched_flag and matched_flag != "done":
            if index + 1 < len(segment):
                script = segment[index + 1]
        elif token == "--path" and index + 1 < len(segment):
            project = segment[index + 1]
        elif token.startswith("--path="):
            project = token.split("=", 1)[1]
        index += 1
    return script, project


def _has_tests_part(path):
    """路径里是否有名为 tests 的目录层。

    统一转小写：macOS 文件系统默认不区分大小写，TESTS/x.gd 与 tests/x.gd 是同一个文件。
    宁可在这里多拦一次，也不要因为大小写写错而放行。
    """
    parts = [part.lower() for part in path.replace("\\", "/").split("/") if part not in ("", ".")]
    return "tests" in parts


def _targets_tests(script, roots):
    value = script.strip().strip('"').strip("'")
    if value.startswith("res://"):
        return _has_tests_part(value[len("res://"):])
    if os.path.isabs(value):
        return _has_tests_part(os.path.normpath(value))
    for root in roots:
        if _has_tests_part(os.path.normpath(os.path.join(root, value))):
            return True
    return False


def _fallback_blocks(command):
    """shlex 切不开时的保守回退。

    没有 allowlist：`python3 tools/test_isolated.py` 不含 godot，第一条就不命中，
    本身就会放行，不需要靠"提到过文件名"来开口子。
    """
    if not re.search(r"\bgodot\d*(\.exe)?\b|godot\.app|emberwatch_godot", command, re.IGNORECASE):
        return False
    return re.search(r"(?:--script|-s)[=\s]+[\"']?[^\s\"']*tests/", command, re.IGNORECASE) is not None


def _blocks(command, cwd):
    """命令是否应当被拦截，返回 (是否拦截, 原因)。"""
    try:
        segments = _all_segments(command)
    except ValueError:
        return _fallback_blocks(command), "命令无法结构化解析，已按保守规则判定"

    ## roots[0] 是当前工作目录；cd 与 --path 都会改它。跨行保持，否则
    ## 「第 1 行 cd tests，第 2 行 godot --script smoke.gd」会漏掉。
    roots = [cwd]
    for segment in segments:
        if not segment:
            continue
        if os.path.basename(segment[0]).lower() == "cd" and len(segment) > 1:
            target = segment[1]
            roots[0] = (target if os.path.isabs(target)
                        else os.path.normpath(os.path.join(roots[0], target)))
            continue
        if not _runs_godot(segment):
            continue
        script, project = _script_and_project(segment)
        if script is None:
            continue
        search = list(roots)
        if project:
            search.append(project if os.path.isabs(project)
                          else os.path.normpath(os.path.join(roots[0], project)))
        if _targets_tests(script, search):
            return True, "godot 的脚本参数指向了 tests/ 下的脚本"
    return False, ""


def _blocked_message(reason):
    return (
        "已拦截：测试脚本必须在隔离沙盒里运行。\n"
        "（%s）\n"
        "直接运行 `godot --script tests/*.gd`（或 -s）会写入真实 user:// 存档，"
        "属 AGENTS.md 红线（曾污染过真实进度）。\n"
        "请改用：\n"
        "  python3 tools/test_isolated.py                    # 全部套件\n"
        "  python3 tools/test_isolated.py --suites smoke,expansion\n"
        "  python3 tools/test_isolated.py --capture           # 额外截图并回写 docs/\n"
    ) % reason


def main() -> int:
    if "--selftest" in sys.argv:
        return _selftest()

    try:
        payload = json.load(sys.stdin)
    except Exception:
        return 0  # 读不懂输入就不干预
    if not isinstance(payload, dict):
        return 0  # payload 形状不对也放行，绝不让异常变成"拦截成功"

    tool_input = payload.get("tool_input")
    if not isinstance(tool_input, dict):
        return 0
    command = tool_input.get("command")
    if not isinstance(command, str) or not command:
        return 0

    cwd = payload.get("cwd")
    if not isinstance(cwd, str) or not cwd:
        cwd = os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd()

    try:
        blocked, reason = _blocks(command, cwd)
    except Exception:
        return 0  # 内部异常同样放行，且不写非零退出码

    if not blocked:
        return 0

    sys.stderr.write(_blocked_message(reason))
    return 2


## ---------------------------------------------------------------- 自检

## (命令, 是否应当拦截, 说明)
_SELFTEST_CASES = [
    # 必须拦下：直接跑测试脚本
    ("godot --script tests/smoke.gd", True, "最直白的写法"),
    ("godot --script ./tests/smoke.gd", True, "带 ./ 前缀"),
    ("godot --script=tests/smoke.gd", True, "等号写法"),
    ("godot -s tests/smoke.gd", True, "Godot 官方短参 -s"),
    ("godot -s=tests/smoke.gd", True, "-s 等号写法"),
    ("godot --script tests/smoke.gd --headless", True, "带其它参数"),
    ("/Applications/Godot.app/Contents/MacOS/Godot --script tests/a.gd", True, "绝对路径 Godot"),
    ("godot4 --script tests/expansion.gd", True, "godot4 别名"),
    # 必须拦下：第一版实测漏掉的六条
    ("godot --script TESTS/smoke.gd", True, "大小写变体（macOS 不区分大小写）"),
    ("cd tests && godot --script smoke.gd", True, "先 cd 进 tests"),
    ("godot --path tests --script smoke.gd", True, "--path 换掉项目根"),
    ("godot --script tests/x.gd ; echo test_isolated.py", True, "提及文件名不算豁免"),
    ("godot --script tests/x.gd  # 别用 test_isolated.py，太慢", True, "注释提及不算豁免"),
    ("echo '跑 test_isolated.py' && godot --script tests/x.gd", True, "echo 提及不算豁免"),
    # 必须拦下：第三版补的三类
    ("godot --script tests/a.gd\ngodot --script tools/foo.gd", True, "多行：良性脚本掩盖测试脚本"),
    ("cd tests\ngodot --script smoke.gd", True, "多行：cd 的工作目录要跨行保持"),
    ("$EMBERWATCH_GODOT --script tests/smoke.gd", True, "环境变量间接引用"),
    ("${EMBERWATCH_GODOT} -s tests/smoke.gd", True, "花括号变量 + 短参"),
    ("EMBERWATCH_TEST_SANDBOX=1 godot -s tests/smoke.gd", True, "沙盒自证变量不能豁免"),
    # 必须拦下：其它包装
    ("env EMBERWATCH_GODOT=x godot --script tests/y.gd", True, "env 包装"),
    ("sh -c 'godot --script tests/z.gd'", True, "sh -c 嵌套"),
    ("godot --script res://tests/smoke.gd", True, "res:// 写法"),
    # 必须放行：合法用法
    ("python3 tools/test_isolated.py", False, "隔离运行器本体"),
    ("python3 tools/test_isolated.py --suites field", False, "带套件参数"),
    ("EMBERWATCH_TAIL=400 python3 tools/test_isolated.py", False, "带环境变量前缀"),
    ("python3 tools/test_isolated.py --keep", False, "保留临时目录排障"),
    ("python3 tools/build.py --platform macos", False, "构建脚本"),
    ("godot --headless --quit --path .", False, "只做导入，不跑脚本"),
    ("godot --headless --path . --script tools/build_animations.gd", False, "非 tests/ 下的工具脚本"),
    ("godot --headless --path . --editor --import --quit", False, "导入步骤"),
    ("ls tests/", False, "只是列目录"),
    ("cat tests/smoke.gd", False, "只是读文件"),
    ("grep -rn 'EMBERWATCH_GODOT' . --exclude-dir=.godot", False, "只读地搜索变量名"),
    ("python3 tools/test_isolated.py --suites field\npython3 tools/test_isolated.py --suites smoke", False, "多行合法命令"),
]


def _selftest() -> int:
    failed = 0
    for command, want, note in _SELFTEST_CASES:
        got, _ = _blocks(command, "/Users/freesling/Develop/GameTest/test")
        if got != want:
            failed += 1
            sys.stderr.write(
                "自检失败：期望%s，实际%s —— %s（%s）\n"
                % ("拦截" if want else "放行", "拦截" if got else "放行", repr(command), note)
            )
    total = len(_SELFTEST_CASES)
    if failed:
        sys.stderr.write("guard-isolation 自检：%d/%d 未通过\n" % (failed, total))
        return 1
    sys.stdout.write("guard-isolation 自检：%d/%d 全部通过\n" % (total, total))
    return 0


if __name__ == "__main__":
    sys.exit(main())
