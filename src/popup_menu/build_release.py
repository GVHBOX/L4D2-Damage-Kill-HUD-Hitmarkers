"""Build optional lightweight ClientMenu popup addon for 3D Damage, Kills & Hitmarkers.

Kept strictly separate from the main pack (`3849650006`) so users who also run `Admin Menu`
(which overrides `scripts/clientmenu.txt`) have zero conflicts on the main pack.

Design highlights:
  - Page 1 Category Hub with 1-click Language switch (`语言 / Language`) visible immediately
    to both Chinese and overseas players on the very first screen.
  - Uses ONLY keys `1`-`5` (`slot1`-`slot5`) on every page so 100% of players can operate
    and close (`5`) the menu even when L4D2's Keyboard Options unbound `6`-`9` and `0`.
  - Real-time live `[开]/[关]`, `[ON]/[OFF]`, outline/size/position/scale indicators baked
    into state-branched ClientMenu blocks (0 extra ConVars, 0 side effects).

Produces:
  - `dist/Damage_Kill_HUD_Popup_Menu_Optional_v0.0.4.vpk`
  - `workshop_releases/damage_kill_hud_popup_menu/preview.jpg` (512x512 cover)
  - `workshop_releases/damage_kill_hud_popup_menu/staging/`
"""
from __future__ import annotations

import io
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RELEASE_DIR = Path(__file__).resolve().parent
SRC_ROOT = RELEASE_DIR.parent
REPO_ROOT = SRC_ROOT.parent
DIST_DIR = REPO_ROOT / "dist"
STAGING_DIR = REPO_ROOT / "staging" / "popup_menu"
PREVIEW_OUT = REPO_ROOT / "assets_preview" / "popup_menu_preview.jpg"

sys.path.insert(0, str(SRC_ROOT / "shared"))
from workshop_pack import build_workshop_vpk  # noqa: E402

VANILLA_CLIENTMENU = RELEASE_DIR / "assets" / "clientmenu_vanilla.txt"
RELEASE_VERSION_NUM = "0.0.4"
RELEASE_VERSION_TAG = f"v{RELEASE_VERSION_NUM}"
OUT_VPK_NAME = f"Damage_Kill_HUD_Popup_Menu_Optional_{RELEASE_VERSION_TAG}.vpk"
MAIN_PACK_URL = "https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006"


DIV = "\n──────────────"


def _fmt_menu_block(
    name: str,
    title: str,
    items: list[tuple[str, str, str]],
    duration: int = 30,
    *,
    divider_before_last: bool = True,
) -> str:
    lines = [
        f'\t"{name}"',
        "\t{",
        f'\t\t"Title"\t\t"{title}"',
        f'\t\t"Duration"\t"{duration}"',
        "",
    ]
    last_opt_idx = len(items) - 2 if (divider_before_last and len(items) >= 2) else -1
    for idx, (slot, cmd, label) in enumerate(items):
        rendered_label = (label + DIV) if idx == last_opt_idx else label
        lines.extend([
            f'\t\t"{slot}"',
            "\t\t{",
            f'\t\t\t"command"\t"{cmd}"',
            f'\t\t\t"label"\t\t"{rendered_label}"',
            "\t\t}",
        ])
    lines.append("\t}")
    return "\n".join(lines)


def generate_dmghud_clientmenu_blocks() -> str:
    blocks: list[str] = [
        "\t//--------------------------------------------------------------",
        "\t// 3D Damage, Kills & Hitmarkers — Optional Native Popup Menu",
        "\t// Pure 1-5 keys (zero slot6/7 bind needed), Page 1 Category Hub +",
        "\t// immediate CN/EN switch, visual divider above key 5, and fixed",
        "\t// muscle memory: 5 = << Back on every subpage, 5 = Close on Main.",
        "\t// Bind example: bind k \"scripted_user_func dh,open\"",
        "\t//--------------------------------------------------------------",
    ]

    for lang in ("cn", "en"):
        tag = "CN" if lang == "cn" else "EN"
        is_cn = lang == "cn"
        st = lambda b: ("开" if b else "关") if is_cn else ("ON" if b else "OFF")

        # Page 1: Main Hub (1-4 options | divider | 5 = Close)
        blocks.append(_fmt_menu_block(
            f"DmgHudMain_{tag}",
            "3D 伤害飘字 & 打击反馈 | 设置" if is_cn else "3D Damage & Hitmarkers",
            [
                ("1", f"scripted_user_func dh,page,sw,{lang}",
                 "功能开关" if is_cn else "Toggles"),
                ("2", f"scripted_user_func dh,page,style,{lang}",
                 "外观" if is_cn else "Appearance"),
                ("3", f"scripted_user_func dh,0,main,{lang}",
                 "清零本局击杀计数" if is_cn else "Reset Match Stats"),
                ("4", f"scripted_user_func dh,toggle_lang,main,{lang}",
                 "语言 / Language: 中文 -> English" if is_cn else "Language / 语言: English -> 中文"),
                ("5", f"scripted_user_func dh,close,none,{lang}", "关闭" if is_cn else "Close"),
            ],
        ))

        # Feature Toggles Hub (1-4 options | divider | 5 = << Back)
        blocks.append(_fmt_menu_block(
            f"DmgHudSw_{tag}",
            "功能开关" if is_cn else "Toggles",
            [
                ("1", f"scripted_user_func dh,page,1,{lang}",
                 "核心开关" if is_cn else "Core Toggles"),
                ("2", f"scripted_user_func dh,page,2,{lang}",
                 "细节开关" if is_cn else "Detail Toggles"),
                ("3", f"scripted_user_func dh,page,audio,{lang}",
                 "音效与音量" if is_cn else "Audio & Volume"),
                ("4", f"scripted_user_func dh,toggles_default,sw,{lang}",
                 "恢复默认" if is_cn else "Reset Default"),
                ("5", f"scripted_user_func dh,page,main,{lang}",
                 "<< 返回" if is_cn else "<< Back"),
            ],
        ))

        # Core Toggles (Dmg, Bottom HUD, Hitmarker X, Hitmarker SFX | divider | 5 = << Back) — 2^4 = 16 states
        for d in (0, 1):
            for h in (0, 1):
                for m in (0, 1):
                    for s in (0, 1):
                        name = f"DmgHud1_{tag}_{d}{h}{m}{s}"
                        title = "核心开关" if is_cn else "Core Toggles"
                        items = [
                            ("1", f"scripted_user_func dh,1,1,{lang}",
                             f"3D 伤害飘字  [{st(d)}]" if is_cn else f"3D Damage  [{st(d)}]"),
                            ("2", f"scripted_user_func dh,4,1,{lang}",
                             f"底部三色计数栏  [{st(h)}]" if is_cn else f"Bottom Kill HUD  [{st(h)}]"),
                            ("3", f"scripted_user_func dh,9,1,{lang}",
                             f"准星打击反馈 X  [{st(m)}]" if is_cn else f"Hitmarker X  [{st(m)}]"),
                            ("4", f"scripted_user_func dh,13,1,{lang}",
                             f"打击反馈音效  [{st(s)}]" if is_cn else f"Hitmarker SFX  [{st(s)}]"),
                            ("5", f"scripted_user_func dh,page,sw,{lang}",
                             "<< 返回" if is_cn else "<< Back"),
                        ]
                        blocks.append(_fmt_menu_block(name, title, items))

        # Detail Toggles (Common, HP Ring, Fire DOT, Reset Default | divider | 5 = << Back) — 2^3 = 8 states
        for c in (0, 1):
            for r in (0, 1):
                for f in (0, 1):
                    name = f"DmgHud2_{tag}_{c}{r}{f}"
                    title = "细节开关" if is_cn else "Detail Toggles"
                    items = [
                        ("1", f"scripted_user_func dh,2,2,{lang}",
                         f"普感伤害飘字  [{st(c)}]" if is_cn else f"Common Damage  [{st(c)}]"),
                        ("2", f"scripted_user_func dh,3,2,{lang}",
                         f"特感与Boss血环  [{st(r)}]" if is_cn else f"SI / Boss HP Ring  [{st(r)}]"),
                        ("3", f"scripted_user_func dh,10,2,{lang}",
                         f"燃烧瓶火烧反馈  [{st(f)}]" if is_cn else f"Fire DOT Feedback  [{st(f)}]"),
                        ("4", f"scripted_user_func dh,detail_default,2,{lang}",
                         "恢复默认" if is_cn else "Reset Default"),
                        ("5", f"scripted_user_func dh,page,sw,{lang}",
                         "<< 返回" if is_cn else "<< Back"),
                    ]
                    blocks.append(_fmt_menu_block(name, title, items))

        # Audio & Volume (Hit SFX on/off, Hit Vol, UI SFX on/off, UI Vol | divider | 5 = << Back) — 2*4*2*4 = 64 states
        for hs in (0, 1):
            for hv in (25, 50, 75, 100):
                for us in (0, 1):
                    for uv in (25, 50, 75, 100):
                        name = f"DmgHudAud_{tag}_{hs}_{hv}_{us}_{uv}"
                        title = "音效与音量" if is_cn else "Audio & Volume"
                        items = [
                            ("1", f"scripted_user_func dh,13,audio,{lang}",
                             f"打击反馈音效  [{st(hs)}]" if is_cn else f"Hitmarker SFX  [{st(hs)}]"),
                            ("2", f"scripted_user_func dh,14,audio,{lang}",
                             f"打击音量  [{hv}%]" if is_cn else f"Hitmarker Vol  [{hv}%]"),
                            ("3", f"scripted_user_func dh,15,audio,{lang}",
                             f"菜单按键音效  [{st(us)}]" if is_cn else f"Menu UI SFX  [{st(us)}]"),
                            ("4", f"scripted_user_func dh,16,audio,{lang}",
                             f"菜单音量  [{uv}%]" if is_cn else f"Menu UI Vol  [{uv}%]"),
                            ("5", f"scripted_user_func dh,page,sw,{lang}",
                             "<< 返回" if is_cn else "<< Back"),
                        ]
                        blocks.append(_fmt_menu_block(name, title, items))

        # Appearance Hub (1-3 options | divider | 5 = << Back)
        blocks.append(_fmt_menu_block(
            f"DmgHudStyle_{tag}",
            "外观" if is_cn else "Appearance",
            [
                ("1", f"scripted_user_func dh,page,text,{lang}",
                 "飘字样式" if is_cn else "Floating Text"),
                ("2", f"scripted_user_func dh,page,hud,{lang}",
                 "计数栏布局" if is_cn else "Kill HUD Layout"),
                ("3", f"scripted_user_func dh,style_default,style,{lang}",
                 "恢复默认" if is_cn else "Reset Default"),
                ("5", f"scripted_user_func dh,page,main,{lang}",
                 "<< 返回" if is_cn else "<< Back"),
            ],
        ))

        # Subpage A: Floating Text Style (3 outlines x 3 sizes = 9 states | divider | 5 = << Back)
        outlines = (
            [("light", "轻描边"), ("bold", "粗描边"), ("none", "无描边")]
            if is_cn else
            [("light", "Light"), ("bold", "Bold"), ("none", "None")]
        )
        sizes = (
            [("s", "小"), ("m", "中"), ("l", "大")]
            if is_cn else
            [("s", "Small"), ("m", "Medium"), ("l", "Large")]
        )
        for o_key, o_lbl in outlines:
            for s_key, s_lbl in sizes:
                blocks.append(_fmt_menu_block(
                    f"DmgHudText_{tag}_{o_key}_{s_key}",
                    "飘字样式" if is_cn else "Floating Text",
                    [
                        ("1", f"scripted_user_func dh,5,text,{lang}",
                         f"描边风格: [{o_lbl}]" if is_cn else f"Outline: [{o_lbl}]"),
                        ("2", f"scripted_user_func dh,6,text,{lang}",
                         f"飘字字号: [{s_lbl}]" if is_cn else f"Text Size: [{s_lbl}]"),
                        ("3", f"scripted_user_func dh,text_default,text,{lang}",
                         "恢复默认" if is_cn else "Reset Default"),
                        ("5", f"scripted_user_func dh,page,style,{lang}",
                         "<< 返回" if is_cn else "<< Back"),
                    ],
                ))

        # Subpage B: Kill HUD Layout (5 positions x 4 scales = 20 states | divider | 5 = << Back)
        positions = (
            [("bot", "中下"), ("low", "更靠下"), ("top", "顶部居中"), ("tr", "右上角"), ("tl", "左上角")]
            if is_cn else
            [("bot", "Bottom"), ("low", "Lower Bottom"), ("top", "Top Center"), ("tr", "Top Right"), ("tl", "Top Left")]
        )
        scales = ["720p", "1080p", "2k", "4k"]
        for p_key, p_lbl in positions:
            for sc in scales:
                blocks.append(_fmt_menu_block(
                    f"DmgHudLay_{tag}_{p_key}_{sc}",
                    "计数栏布局" if is_cn else "Kill HUD Layout",
                    [
                        ("1", f"scripted_user_func dh,7,hud,{lang}",
                         f"预设位置: [{p_lbl}]" if is_cn else f"Preset Pos: [{p_lbl}]"),
                        ("2", f"scripted_user_func dh,8,hud,{lang}",
                         f"显示大小: [{sc}]" if is_cn else f"Scale: [{sc}]"),
                        ("3", f"scripted_user_func dh,page,nudge2,{lang}",
                         "位置微调" if is_cn else "Fine-Tune Pos"),
                        ("4", f"scripted_user_func dh,hud_default,hud,{lang}",
                         "恢复默认" if is_cn else "Reset Default"),
                        ("5", f"scripted_user_func dh,page,style,{lang}",
                         "<< 返回" if is_cn else "<< Back"),
                    ],
                ))

        # Subpage C: Fine-Tune Hub (nudge2) -> Directional Move (nudge), 5 = << Back
        for step in (2, 4, 6, 8, 10, 20):
            blocks.append(_fmt_menu_block(
                f"DmgHudNudgeOpt_{tag}_{step}",
                "位置微调" if is_cn else "Fine-Tune Pos",
                [
                    ("1", f"scripted_user_func dh,page,nudge,{lang}",
                     "方向移动 (↑↓←→)" if is_cn else "Move (↑↓←→)"),
                    ("2", f"scripted_user_func dh,nudge_step,nudge2,{lang}",
                     f"微调幅度: [{step}px]" if is_cn else f"Step: [{step}px]"),
                    ("3", f"scripted_user_func dh,nudge_reset,nudge2,{lang}",
                     "偏移归零" if is_cn else "Reset Offset"),
                    ("5", f"scripted_user_func dh,page,hud,{lang}",
                     "<< 返回" if is_cn else "<< Back"),
                ],
            ))
            blocks.append(_fmt_menu_block(
                f"DmgHudNudge_{tag}_{step}",
                f"方向移动 ({step}px)" if is_cn else f"Move ({step}px)",
                [
                    ("1", f"scripted_user_func dh,nudge_u,nudge,{lang}",
                     "↑ 上移" if is_cn else "↑ Up"),
                    ("2", f"scripted_user_func dh,nudge_d,nudge,{lang}",
                     "↓ 下移" if is_cn else "↓ Down"),
                    ("3", f"scripted_user_func dh,nudge_l,nudge,{lang}",
                     "← 左移" if is_cn else "← Left"),
                    ("4", f"scripted_user_func dh,nudge_r,nudge,{lang}",
                     "→ 右移" if is_cn else "→ Right"),
                    ("5", f"scripted_user_func dh,page,nudge2,{lang}",
                     "<< 返回" if is_cn else "<< Back"),
                ],
            ))

    # Convenience launcher menu if a user runs `show_menu DmgHudMain` manually
    blocks.append(_fmt_menu_block(
        "DmgHudMain",
        "3D Damage & Hitmarkers | Language",
        [
            ("1", "scripted_user_func dh,open,cn", "打开中文设置菜单"),
            ("2", "scripted_user_func dh,open,en", "Open English Menu"),
            ("5", "scripted_user_func dh,close,none", "关闭 / Close"),
        ],
    ))

    return "\n\n".join(blocks)


def _load_font(size: int) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    for cand in (
        Path(r"C:\Windows\Fonts\msyhbd.ttc"),
        Path(r"C:\Windows\Fonts\msyh.ttc"),
        Path(r"C:\Windows\Fonts\arialbd.ttf"),
    ):
        if cand.is_file():
            return ImageFont.truetype(str(cand), size)
    return ImageFont.load_default()


def build_clientmenu_txt() -> bytes:
    if not VANILLA_CLIENTMENU.is_file():
        raise FileNotFoundError(f"Missing vanilla clientmenu.txt baseline: {VANILLA_CLIENTMENU}")
    raw = VANILLA_CLIENTMENU.read_text(encoding="utf-8", errors="replace").replace("\r\n", "\n")
    close_idx = raw.rfind("}")
    assert close_idx > 0, "Failed to locate root closing brace in clientmenu_vanilla.txt"
    gen = generate_dmghud_clientmenu_blocks()
    merged = raw[:close_idx].rstrip() + "\n\n" + gen.strip("\n") + "\n}\n"
    assert merged.count("{") == merged.count("}"), "Unbalanced braces in clientmenu.txt"
    for required in (
        "DmgHudMain_CN", "DmgHudMain_EN",
        "DmgHudSw_CN", "DmgHudSw_EN",
        "DmgHud1_CN_1111", "DmgHud1_EN_1111",
        "DmgHud1_CN_1110", "DmgHud1_EN_1110",
        "DmgHud2_CN_111", "DmgHud2_EN_111",
        "DmgHudAud_CN_1_100_1_100", "DmgHudAud_EN_1_100_1_100",
        "DmgHudAud_CN_1_50_0_25", "DmgHudAud_EN_1_50_0_25",
        "DmgHudStyle_CN", "DmgHudStyle_EN",
        "DmgHudText_CN_light_m", "DmgHudText_EN_light_m",
        "DmgHudLay_CN_bot_1080p", "DmgHudLay_EN_bot_1080p",
        "DmgHudNudge_CN_6", "DmgHudNudge_EN_6",
        "DmgHudNudgeOpt_CN_6", "DmgHudNudgeOpt_EN_6",
        "DmgHudMain",
    ):
        assert f'"{required}"' in merged, f"Missing {required} in clientmenu.txt"
    return merged.encode("utf-8")


def build_preview_jpg() -> bytes:
    w, h = 512, 512
    im = Image.new("RGBA", (w, h), (16, 20, 28, 255))
    d = ImageDraw.Draw(im)
    for y in range(h):
        shade = int(28 - 10 * (y / h))
        d.line([(0, y), (w, y)], fill=(shade - 2, shade + 2, shade + 10, 255))

    f_hdr = _load_font(25)
    f_sub = _load_font(14)
    f_menu_t = _load_font(17)
    f_item = _load_font(15)
    f_badge = _load_font(14)
    f_foot = _load_font(13)

    d.rectangle([(0, 0), (w, 80)], fill=(12, 16, 22, 255))
    d.line([(0, 80), (w, 80)], fill=(255, 198, 68, 255), width=3)
    d.text((w // 2, 28), "OPTIONAL POPUP MENU", font=f_hdr, fill=(255, 255, 255, 255), anchor="mm")
    d.text((w // 2, 58), "1-5 键直接操作 · 首页一键切中/英文 · 实时 [开/关]", font=f_sub, fill=(255, 212, 102, 255), anchor="mm")

    # Top card: Page 1 Category Hub (CN)
    d.rounded_rectangle([(28, 92), (w - 28, 264)], radius=10, fill=(10, 13, 18, 236), outline=(92, 136, 188, 210), width=2)
    d.text((46, 110), "3D 伤害飘字 & 打击反馈 | 设置", font=f_menu_t, fill=(255, 214, 96, 255), anchor="lm")
    d.text((w - 46, 110), "首页", font=f_badge, fill=(134, 222, 255, 255), anchor="rm")
    d.line([(42, 126), (w - 42, 126)], fill=(70, 86, 110, 210), width=1)
    cn_rows = [
        ("1.", "功能开关", (236, 242, 248)),
        ("2.", "外观", (236, 242, 248)),
        ("3.", "清零本局击杀计数", (236, 242, 248)),
        ("4.", "语言 / Language: 中文 -> English", (110, 248, 164)),
    ]
    for i, (num, txt, col) in enumerate(cn_rows):
        ry = 143 + i * 23
        d.text((48, ry), num, font=f_item, fill=(255, 206, 86, 255), anchor="lm")
        d.text((76, ry), txt, font=f_item, fill=(*col, 255), anchor="lm")
    d.line([(48, 230), (240, 230)], fill=(120, 134, 152, 200), width=1)
    d.text((48, 247), "5.", font=f_item, fill=(255, 206, 86, 255), anchor="lm")
    d.text((76, 247), "关闭", font=f_item, fill=(166, 176, 192, 255), anchor="lm")

    # Bottom card: Core Toggles (EN)
    d.rounded_rectangle([(28, 274), (w - 28, 446)], radius=10, fill=(10, 13, 18, 236), outline=(88, 168, 138, 210), width=2)
    d.text((46, 292), "Core Toggles", font=f_menu_t, fill=(255, 214, 96, 255), anchor="lm")
    d.text((w - 46, 292), "English", font=f_badge, fill=(134, 222, 255, 255), anchor="rm")
    d.line([(42, 308), (w - 42, 308)], fill=(70, 86, 110, 210), width=1)
    en_rows = [
        ("1.", "3D Damage", "[ON]", (110, 248, 164)),
        ("2.", "Bottom Kill HUD", "[ON]", (110, 248, 164)),
        ("3.", "Hitmarker X", "[ON]", (110, 248, 164)),
        ("4.", "Hitmarker SFX", "[ON]", (110, 248, 164)),
    ]
    for i, (num, txt, badge, bcol) in enumerate(en_rows):
        ry = 325 + i * 23
        d.text((48, ry), num, font=f_item, fill=(255, 206, 86, 255), anchor="lm")
        d.text((76, ry), txt, font=f_item, fill=(236, 242, 248, 255), anchor="lm")
        d.text((w - 48, ry), badge, font=f_badge, fill=(*bcol, 255), anchor="rm")
    d.line([(48, 412), (240, 412)], fill=(120, 134, 152, 200), width=1)
    d.text((48, 429), "5.", font=f_item, fill=(255, 206, 86, 255), anchor="lm")
    d.text((76, 429), "<< Back", font=f_item, fill=(166, 176, 192, 255), anchor="lm")

    d.rectangle([(0, 452), (w, h)], fill=(12, 16, 22, 255))
    d.text((w // 2, 471), "Chat: !dmghud (or !dh)   |   Keys 1-5   |   CN <-> EN", font=f_foot, fill=(134, 222, 255, 255), anchor="mm")
    d.text((w // 2, 495), "Zero HUD Conflict (Conflicts only with Admin Menu)", font=f_foot, fill=(176, 186, 202, 255), anchor="mm")

    buf = io.BytesIO()
    im.convert("RGB").save(buf, format="JPEG", quality=93, optimize=True)
    return buf.getvalue()


def build_addoninfo_txt() -> bytes:
    text = f'''"AddonInfo"
{{
\taddonSteamAppID\t\t550
\taddontitle\t\t"3D Damage & Hitmarkers - Optional Popup Menu ({RELEASE_VERSION_TAG})"
\taddonversion\t\t"{RELEASE_VERSION_NUM}"
\taddonauthor\t\t"GVH"
\taddonURL0\t\t"{MAIN_PACK_URL}"
\taddonContent_Script\t1
\taddonDescription\t"Optional lightweight ClientMenu.txt popup menu for 3D Damage, Kills & Hitmarkers (Workshop ID 3849650006). Type !dmghud (or !dh) for a 1-5 key category menu with Page 1 CN/EN language toggle and real-time [ON/OFF] status. Zero HUD conflict; conflicts only with other ClientMenu.txt addons like Admin Menu."
}}
'''
    return text.encode("utf-8")


def main() -> int:
    preview_bytes = build_preview_jpg()
    PREVIEW_OUT.parent.mkdir(parents=True, exist_ok=True)
    PREVIEW_OUT.write_bytes(preview_bytes)

    entries: dict[str, bytes] = {
        "addoninfo.txt": build_addoninfo_txt(),
        "addonimage.jpg": preview_bytes,
        "scripts/clientmenu.txt": build_clientmenu_txt(),
    }
    build_workshop_vpk(OUT_VPK_NAME, DIST_DIR, STAGING_DIR, entries)
    print(f"[PopupMenu] Preview saved: {PREVIEW_OUT} ({len(preview_bytes):,} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
