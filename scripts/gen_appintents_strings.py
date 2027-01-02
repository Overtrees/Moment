#!/usr/bin/env python3
# App Intents 五语 .strings 生成单源（真机链 build-app2.d/
# 10-tail.sh 与模拟器链 scripts/revyl-sim-build.sh 共读，
# 禁止另抄副本；与 gen_infoplist_strings.py 同式）。
# 机制：意图 title/description/参数名/实体名/dialog 的
# LocalizedStringResource 键 = MomentIOS27.swift 英文
# 原文，系统（Siri/快捷指令守护进程）在 App 进程外按
# 系统语言查 bundle 表——普通面查 Localizable.strings、
# AppShortcuts 短语与 shortTitle 查 AppShortcuts.strings
# （短语键含 ${applicationName} 占位，Apple 规范）。
# 文案单源 = 五语语言包 rust/apps/web/lang/*.json 的
# intent.* 键（与 Web/App 内文案同一真源，不新造体系）；
# 本脚本只做键映射与落表。编码 UTF-16LE+BOM（与
# InfoPlist.strings 同口径）。
# 用法：gen_appintents_strings.py <Moment.app 目录>
# 断言（行为锁，verify B34-10 同账）：五包 intent.* 键
# 齐全非空；短语五语均含 ${applicationName}；en 表值
# 与键恒等（开发语言面不漂移）。
import json, pathlib, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
LANG_DIR = ROOT / "rust" / "apps" / "web" / "lang"

# bundle locale -> 语言包码（CFBundleLocalizations 五语）
LOCALES = {
    "zh-Hans": "zh-CN",
    "zh-Hant": "zh-TW",
    "en": "en-US",
    "ja": "ja-JP",
    "ko": "ko-KR",
}

# Localizable.strings：.strings 键（Swift 英文原文）->
# 语言包键。"Note" 一键双面：Open/Summarize 参数名与
# NoteEntity 类型名同键，系统同查一表。
LOCALIZABLE = [
    ("Write a note in ${applicationName}",
     "intent.phrase.create.9"),
    ("Start a note in ${applicationName}",
     "intent.phrase.create.10"),
    ("Open ${applicationName} and write a note",
     "intent.phrase.create.11"),
    ("${applicationName} create note",
     "intent.phrase.create.12"),
    ("Take notes with ${applicationName}",
     "intent.phrase.create.13"),
    ("Jot a note in ${applicationName}",
     "intent.phrase.create.14"),
    ("Open ${applicationName} app and create a note",
     "intent.phrase.create.15"),
    ("Create a note in the ${applicationName} app",
     "intent.phrase.create.16"),
    ("View notes in ${applicationName}",
     "intent.phrase.open.5"),
    ("Look at notes in ${applicationName}",
     "intent.phrase.open.6"),
    ("${applicationName} show notes",
     "intent.phrase.open.7"),
    ("Browse notes in ${applicationName}",
     "intent.phrase.open.8"),
    ("Open notes with ${applicationName}",
     "intent.phrase.open.9"),
    ("Read notes in ${applicationName}",
     "intent.phrase.open.10"),
    ("Run operations in ${applicationName}",
     "intent.phrase.ops.3"),
    ("Start ops suite in ${applicationName}",
     "intent.phrase.ops.4"),
    ("${applicationName} ops suite",
     "intent.phrase.ops.5"),
    ("Run maintenance in ${applicationName}",
     "intent.phrase.ops.6"),
    ("Fetch commands in ${applicationName}",
     "intent.phrase.fetch.2"),
    ("Get queued commands in ${applicationName}",
     "intent.phrase.fetch.3"),
    ("Run queued commands in ${applicationName}",
     "intent.phrase.fetch.4"),
    ("${applicationName} fetch queue",
     "intent.phrase.fetch.5"),
    ("Open ${applicationName} and fetch commands",
     "intent.phrase.fetch.6"),
    ("Summarize a note in ${applicationName}",
     "intent.phrase.summarize.1"),
    ("Summarize notes with ${applicationName}",
     "intent.phrase.summarize.2"),
    ("${applicationName} summarize note",
     "intent.phrase.summarize.3"),
    ("Open ${applicationName} and summarize a note",
     "intent.phrase.summarize.4"),
    ("Give me a note summary in ${applicationName}",
     "intent.phrase.summarize.5"),
    ("Summarize in ${applicationName}",
     "intent.phrase.summarize.6"),
    ("Run a plugin in ${applicationName}",
     "intent.phrase.plugin.1"),
    ("Run plugin with ${applicationName}",
     "intent.phrase.plugin.2"),
    ("${applicationName} run plugin",
     "intent.phrase.plugin.3"),
    ("Open ${applicationName} and run a plugin",
     "intent.phrase.plugin.4"),
    ("Please create a note in ${applicationName}",
     "intent.phrase.create.17"),
    ("Use ${applicationName} to create a note",
     "intent.phrase.create.18"),
    ("Create a new note with ${applicationName}",
     "intent.phrase.create.19"),
    ("${applicationName} take a note",
     "intent.phrase.create.20"),
    ("Please show notes in ${applicationName}",
     "intent.phrase.open.11"),
    ("Use ${applicationName} to open notes",
     "intent.phrase.open.12"),
    ("Show me notes in ${applicationName}",
     "intent.phrase.open.13"),
    ("Open the ${applicationName} app and show notes",
     "intent.phrase.open.14"),
    ("Please run ops suite in ${applicationName}",
     "intent.phrase.ops.7"),
    ("Use ${applicationName} to run ops suite",
     "intent.phrase.ops.8"),
    ("Open the ${applicationName} app and run ops suite",
     "intent.phrase.ops.9"),
    ("Run ops with ${applicationName}",
     "intent.phrase.ops.10"),
    ("Please fetch queued commands in ${applicationName}",
     "intent.phrase.fetch.7"),
    ("Use ${applicationName} to fetch commands",
     "intent.phrase.fetch.8"),
    ("Open the ${applicationName} app and fetch commands",
     "intent.phrase.fetch.9"),
    ("Fetch my queued commands in ${applicationName}",
     "intent.phrase.fetch.10"),
    ("Please summarize a note in ${applicationName}",
     "intent.phrase.summarize.7"),
    ("Use ${applicationName} to summarize notes",
     "intent.phrase.summarize.8"),
    ("Open the ${applicationName} app and summarize a note",
     "intent.phrase.summarize.9"),
    ("Summarize my notes in ${applicationName}",
     "intent.phrase.summarize.10"),
    ("Please run a plugin in ${applicationName}",
     "intent.phrase.plugin.5"),
    ("Use ${applicationName} to run a plugin",
     "intent.phrase.plugin.6"),
    ("Open the ${applicationName} app and run a plugin",
     "intent.phrase.plugin.7"),
    ("Start a plugin in ${applicationName}",
     "intent.phrase.plugin.8"),
    ("Create Note", "intent.create.title"),
    ("Create a new note in Moment.",
     "intent.create.desc"),
    ("Text", "intent.create.param_text"),
    ("Open Note", "intent.open.title"),
    ("Open a note in Moment.", "intent.open.desc"),
    ("Note", "intent.param_note"),
    ("Summarize Note", "intent.summarize.title"),
    ("Summarize a note on device.",
     "intent.summarize.desc"),
    ("Title", "intent.entity.title"),
    ("Snippet", "intent.entity.snippet"),
    ("That note is unavailable.",
     "intent.dialog.note_unavailable"),
    ("Summarization unavailable.",
     "intent.dialog.summarize_unavailable"),
    ("On-device AI isn't available on this device.",
     "intent.dialog.ai_device_ineligible"),
    ("Turn on Apple Intelligence in Settings.",
     "intent.dialog.ai_not_enabled"),
    ("The model is still downloading. "
     "Try again later.",
     "intent.dialog.ai_model_not_ready"),
    ("On-device AI isn't available for "
     "this language yet.",
     "intent.dialog.ai_language_unsupported"),
    # 档3 三 Intent（2026-12-26 扩张时漏入表，
    # 2026-12-27 Siri 变体排查补齐）：标题/描述/
    # 参数名不入表即系统面回落英文。
    ("Run Ops Suite", "intent.ops.title"),
    ("Run installed official ops plugins.",
     "intent.ops.desc"),
    ("Fetch Queued Commands",
     "intent.fetch.title"),
    ("Connect and run queued offline commands.",
     "intent.fetch.desc"),
    ("Run Plugin", "intent.plugin.title"),
    ("Run an installed plugin by id.",
     "intent.plugin.desc"),
    ("Plugin ID", "intent.plugin.param_id"),
    # 三期触发 Intent（2026-12-27 static清账补齐）：
    # 标题/描述/参数名不入表即系统面回落英文。
    ("Run Plugin Trigger", "intent.trigger.title"),
    ("Run a plugin shortcut trigger by id.",
     "intent.trigger.desc"),
    ("Trigger ID", "intent.trigger.param_id"),
    ("Open Note from Search",
     "intent.open_search.title"),
    ("Open a note from system search.",
     "intent.open_search.desc"),
]

# AppShortcuts.strings：短语键（含占位）+ 两条
# shortTitle（与意图 title 同键，系统查本表）。
APPSHORTCUTS = [
    ("Create a note in ${applicationName}",
     "intent.phrase.create.1"),
    ("New note in ${applicationName}",
     "intent.phrase.create.2"),
    ("Make a note in ${applicationName}",
     "intent.phrase.create.3"),
    ("Take a note in ${applicationName}",
     "intent.phrase.create.4"),
    ("Add a note in ${applicationName}",
     "intent.phrase.create.5"),
    ("Open ${applicationName} and create a note",
     "intent.phrase.create.6"),
    ("${applicationName} new note",
     "intent.phrase.create.7"),
    ("Open ${applicationName} and take a note",
     "intent.phrase.create.8"),
    ("Open a note in ${applicationName}",
     "intent.phrase.open.1"),
    ("Show notes in ${applicationName}",
     "intent.phrase.open.2"),
    ("Open ${applicationName} and show notes",
     "intent.phrase.open.3"),
    ("${applicationName} open note",
     "intent.phrase.open.4"),
    # 档3 两 Shortcut 短语（扩张时漏入表同批补齐）
    ("Run ops suite in ${applicationName}",
     "intent.phrase.ops.1"),
    ("Run Moment ops in ${applicationName}",
     "intent.phrase.ops.2"),
    ("Fetch queued commands in ${applicationName}",
     "intent.phrase.fetch.1"),
    ("Write a note in ${applicationName}",
     "intent.phrase.create.9"),
    ("Start a note in ${applicationName}",
     "intent.phrase.create.10"),
    ("Open ${applicationName} and write a note",
     "intent.phrase.create.11"),
    ("${applicationName} create note",
     "intent.phrase.create.12"),
    ("Take notes with ${applicationName}",
     "intent.phrase.create.13"),
    ("Jot a note in ${applicationName}",
     "intent.phrase.create.14"),
    ("Open ${applicationName} app and create a note",
     "intent.phrase.create.15"),
    ("Create a note in the ${applicationName} app",
     "intent.phrase.create.16"),
    ("View notes in ${applicationName}",
     "intent.phrase.open.5"),
    ("Look at notes in ${applicationName}",
     "intent.phrase.open.6"),
    ("${applicationName} show notes",
     "intent.phrase.open.7"),
    ("Browse notes in ${applicationName}",
     "intent.phrase.open.8"),
    ("Open notes with ${applicationName}",
     "intent.phrase.open.9"),
    ("Read notes in ${applicationName}",
     "intent.phrase.open.10"),
    ("Run operations in ${applicationName}",
     "intent.phrase.ops.3"),
    ("Start ops suite in ${applicationName}",
     "intent.phrase.ops.4"),
    ("${applicationName} ops suite",
     "intent.phrase.ops.5"),
    ("Run maintenance in ${applicationName}",
     "intent.phrase.ops.6"),
    ("Fetch commands in ${applicationName}",
     "intent.phrase.fetch.2"),
    ("Get queued commands in ${applicationName}",
     "intent.phrase.fetch.3"),
    ("Run queued commands in ${applicationName}",
     "intent.phrase.fetch.4"),
    ("${applicationName} fetch queue",
     "intent.phrase.fetch.5"),
    ("Open ${applicationName} and fetch commands",
     "intent.phrase.fetch.6"),
    ("Summarize a note in ${applicationName}",
     "intent.phrase.summarize.1"),
    ("Summarize notes with ${applicationName}",
     "intent.phrase.summarize.2"),
    ("${applicationName} summarize note",
     "intent.phrase.summarize.3"),
    ("Open ${applicationName} and summarize a note",
     "intent.phrase.summarize.4"),
    ("Give me a note summary in ${applicationName}",
     "intent.phrase.summarize.5"),
    ("Summarize in ${applicationName}",
     "intent.phrase.summarize.6"),
    ("Run a plugin in ${applicationName}",
     "intent.phrase.plugin.1"),
    ("Run plugin with ${applicationName}",
     "intent.phrase.plugin.2"),
    ("${applicationName} run plugin",
     "intent.phrase.plugin.3"),
    ("Open ${applicationName} and run a plugin",
     "intent.phrase.plugin.4"),
    ("Please create a note in ${applicationName}",
     "intent.phrase.create.17"),
    ("Use ${applicationName} to create a note",
     "intent.phrase.create.18"),
    ("Create a new note with ${applicationName}",
     "intent.phrase.create.19"),
    ("${applicationName} take a note",
     "intent.phrase.create.20"),
    ("Please show notes in ${applicationName}",
     "intent.phrase.open.11"),
    ("Use ${applicationName} to open notes",
     "intent.phrase.open.12"),
    ("Show me notes in ${applicationName}",
     "intent.phrase.open.13"),
    ("Open the ${applicationName} app and show notes",
     "intent.phrase.open.14"),
    ("Please run ops suite in ${applicationName}",
     "intent.phrase.ops.7"),
    ("Use ${applicationName} to run ops suite",
     "intent.phrase.ops.8"),
    ("Open the ${applicationName} app and run ops suite",
     "intent.phrase.ops.9"),
    ("Run ops with ${applicationName}",
     "intent.phrase.ops.10"),
    ("Please fetch queued commands in ${applicationName}",
     "intent.phrase.fetch.7"),
    ("Use ${applicationName} to fetch commands",
     "intent.phrase.fetch.8"),
    ("Open the ${applicationName} app and fetch commands",
     "intent.phrase.fetch.9"),
    ("Fetch my queued commands in ${applicationName}",
     "intent.phrase.fetch.10"),
    ("Please summarize a note in ${applicationName}",
     "intent.phrase.summarize.7"),
    ("Use ${applicationName} to summarize notes",
     "intent.phrase.summarize.8"),
    ("Open the ${applicationName} app and summarize a note",
     "intent.phrase.summarize.9"),
    ("Summarize my notes in ${applicationName}",
     "intent.phrase.summarize.10"),
    ("Please run a plugin in ${applicationName}",
     "intent.phrase.plugin.5"),
    ("Use ${applicationName} to run a plugin",
     "intent.phrase.plugin.6"),
    ("Open the ${applicationName} app and run a plugin",
     "intent.phrase.plugin.7"),
    ("Start a plugin in ${applicationName}",
     "intent.phrase.plugin.8"),
    ("Create Note", "intent.create.title"),
    ("Open Note", "intent.open.title"),
    ("Run Ops Suite", "intent.ops.title"),
    ("Fetch Queued Commands",
     "intent.fetch.title"),
    ("Summarize Note", "intent.summarize.title"),
    ("Run Plugin", "intent.plugin.title"),
]

PHRASE_KEYS = [k for k, _ in APPSHORTCUTS
               if "${applicationName}" in k]

PHRASE_FLOORS = {
    "intent.phrase.create.": 16,
    "intent.phrase.open.": 12,
    "intent.phrase.ops.": 9,
    "intent.phrase.fetch.": 9,
    "intent.phrase.summarize.": 9,
    "intent.phrase.plugin.": 7,
}


def load_packs():
    packs = {}
    for loc, code in LOCALES.items():
        p = LANG_DIR / f"{code}.json"
        packs[loc] = json.loads(
            p.read_text(encoding="utf-8"))
    return packs


def check_floors(rows):
    # 每 Intent 短语下限（2026-12-27 扩围：自然说法
    # 成组覆盖，下限按落码实际留余量、不锁句式文
    # 本；删减至下限下即红，负对照在 B34-10）。
    for prefix, floor in PHRASE_FLOORS.items():
        n = sum(1 for _, jk in rows
                if jk.startswith(prefix))
        assert n >= floor, \
            f"{prefix} 短语 {n} 低于下限 {floor}"


def check(packs):
    for table in (LOCALIZABLE, APPSHORTCUTS):
        for key, jk in table:
            for loc, pack in packs.items():
                v = pack.get(jk, "")
                assert v.strip(), f"{loc} 缺 {jk}"
            assert packs["en"][jk] == key, (
                f"en 面漂移：{jk} != {key!r}")
    for key, jk in APPSHORTCUTS:
        if key in PHRASE_KEYS:
            for loc, pack in packs.items():
                assert "${applicationName}" in \
                    pack[jk], f"{loc} 短语缺占位 {jk}"
    # 自然话术覆盖锁（线 BR，真机实证）：Linux 链
    # 无 SSU 灵活匹配资产时 Siri 只认精确短语，短语
    # 集必须覆盖自然说法——zh 新建面须含「里」介词
    # 变体与「创建」动词变体（用户话术「在此刻 app
    # 里新建笔记」类），en 新建面须含 Make/Take/Add
    # 动词变体；删减任一变体即真机语音命中面回退。
    zh_create = " ".join(
        packs["zh-Hans"][jk] for _, jk in APPSHORTCUTS
        if jk.startswith("intent.phrase.create"))
    assert "里" in zh_create, "zh 新建短语缺里变体"
    assert "创建" in zh_create, "zh 新建短语缺创建变体"
    # 打开式+应用名首式（2026-12-27 真机：「打开
    # Moment 新建笔记」未登记不命中、原句正常）。
    assert "打开 ${applicationName} 新建笔记" \
        in zh_create, "zh 新建短语缺打开变体"
    assert "${applicationName} 新建笔记" \
        in zh_create, "zh 新建短语缺应用名首变体"
    # App 后缀变体（321 真机：「打开 Moment App
    # 新建笔记」多 App 一词精确匹配落空、回不
    # 支持；siriEntitlement=1/auth=granted 证
    # 签名未剥、登记在位，缺口只在短语面）。
    assert "打开 ${applicationName} App 新建笔记" \
        in zh_create, "zh 新建短语缺 App 后缀变体"
    assert "请在" in zh_create and "帮我在" in zh_create, "zh 新建短语缺请/帮我变体"
    en_create = " ".join(
        packs["en"][jk] for _, jk in APPSHORTCUTS
        if jk.startswith("intent.phrase.create"))
    for verb in ("Make", "Take", "Add"):
        assert verb in en_create, f"en 新建短语缺 {verb}"
    check_floors(APPSHORTCUTS)


def esc(s):
    return s.replace("\\", "\\\\").replace('"', '\\"')


def write_table(app, loc, name, rows):
    d = app / f"{loc}.lproj"
    d.mkdir(parents=True, exist_ok=True)
    body = "".join(
        f'"{esc(k)}" = "{esc(v)}";\n' for k, v in rows)
    (d / name).write_bytes(
        b"\xff\xfe" + body.encode("utf-16-le"))


def main():
    app = pathlib.Path(sys.argv[1])
    packs = load_packs()
    check(packs)
    for loc, pack in packs.items():
        write_table(app, loc, "Localizable.strings",
                    [(k, pack[jk])
                     for k, jk in LOCALIZABLE])
        write_table(app, loc, "AppShortcuts.strings",
                    [(k, pack[jk])
                     for k, jk in APPSHORTCUTS])
    print("AppIntents strings injected "
          f"({len(LOCALES)} locales x 2 tables, "
          f"{len(LOCALIZABLE)}+{len(APPSHORTCUTS)} "
          "keys, UTF-16)")


if __name__ == "__main__":
    main()
