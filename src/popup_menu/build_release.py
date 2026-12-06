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
  - `workshop_releases/damage_kill_hud_popup_menu/dist/Damage_Kill_HUD_Popup_Menu_Optional_v0.0.2.vpk`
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
RELEASE_VERSION_NUM = "0.0.6"
RELEASE_VERSION_TAG = f"v{RELEASE_VERSION_NUM}"
OUT_VPK_NAME = f"Custom_Settings_Menu_{RELEASE_VERSION_TAG}.vpk"
MAIN_PACK_URL = "https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006"


DIV = "\n//──────────────"

# Engine-native CHudMenu per-line colors with "Labels" "0" (0 ClientScheme.res conflict):
#   "on"  -> ">>" : RGB(255,255,255) pure bright white (unified menu color + [● 开] / [● ON])
#   "off" -> "//" : RGB(127,127,127) grey ([○ 关] / [○ OFF] / muted 0%)
#   "hi"  -> ">>" : RGB(255,255,255) pure bright white (unified menu color)
#   "def" -> ">>" : RGB(255,255,255) pure bright white (unified menu color)
#   "dim" -> ">>" : RGB(255,255,255) pure bright white (unified menu color)
_STYLE_PREFIX = {
    "on": ">>",
    "off": "//",
    "hi": ">>",
    "def": ">>",
    "dim": ">>",
}


def _dual_cmd(cmd: str) -> str:
    """Emit dual-channel ClientMenu command: native scripted_user_func + pure-vanilla setinfo fallback."""
    if cmd.startswith("scripted_user_func dh,"):
        payload = cmd[len("scripted_user_func "):]
        return f"scripted_user_func {payload};setinfo aaa_dh_cmd {payload}"
    return cmd


def _fmt_menu_block(
    name: str,
    title: str,
    items: list[tuple[str, str, str, str]],
    duration: int = 30,
    *,
    divider_before_last: bool = True,
) -> str:
    lines = [
        f'\t"{name}"',
        "\t{",
        f'\t\t"Title"\t\t"{title}"',
        f'\t\t"Duration"\t"{duration}"',
        '\t\t"Labels"\t"0"',
        "",
    ]
    last_opt_idx = len(items) - 2 if (divider_before_last and len(items) >= 2) else -1
    for idx, (slot, cmd, label, style) in enumerate(items):
        prefix = _STYLE_PREFIX[style]
        full_label = f"{prefix}{slot}. {label}"
        rendered_label = (full_label + DIV) if idx == last_opt_idx else full_label
        lines.extend([
            f'\t\t"{slot}"',
            "\t\t{",
            f'\t\t\t"command"\t"{_dual_cmd(cmd)}"',
            f'\t\t\t"label"\t\t"{rendered_label}"',
            "\t\t}",
        ])
    lines.append("\t}")
    return "\n".join(lines)


def generate_dmghud_clientmenu_blocks() -> str:
    blocks: list[str] = [
        "\t//--------------------------------------------------------------",
        "\t// 3D Damage, Kills & Hitmarkers — Optional Native Popup Menu",
        "\t// Feature-first 4-pillar hub (3D Damage / Kill HUD / Hitmarker / System),",
        "\t// pure 1-5 keys (5 = << Back or Close), and engine-native color states",
        "\t// via Labels=0: bright orange-gold [ON] vs dim grey [OFF] (zero HUD conflict).",
        "\t// Bind example: bind k \"scripted_user_func dh,open\"",
        "\t//--------------------------------------------------------------",
    ]

    for lang in ("cn", "en"):
        tag = "CN" if lang == "cn" else "EN"
        is_cn = lang == "cn"
        st = lambda b: ("● 开" if b else "○ 关") if is_cn else ("● ON" if b else "○ OFF")
        st_sty = lambda b: "on" if b else "off"

        # 0. Home Hub: live status of all 3 core modules + System/Language (2^3 = 8 states)
        for d in (0, 1):
            for h in (0, 1):
                for m in (0, 1):
                    blocks.append(_fmt_menu_block(
                        f"DmgHudMain_{tag}_{d}{h}{m}",
                        "3D 伤害飘字 & 打击反馈 | 设置" if is_cn else "3D Damage & Hitmarkers",
                        [
                            ("1", f"scripted_user_func dh,page,dmg,{lang}",
                             f"3D 伤害飘字  [{st(d)}]  >" if is_cn else f"3D Damage  [{st(d)}]  >",
                             st_sty(d)),
                            ("2", f"scripted_user_func dh,page,hud,{lang}",
                             f"底部击杀计数栏  [{st(h)}]  >" if is_cn else f"Bottom Kill HUD  [{st(h)}]  >",
                             st_sty(h)),
                            ("3", f"scripted_user_func dh,page,hit,{lang}",
                             f"准星打击与音效  [{st(m)}]  >" if is_cn else f"Hitmarker & SFX  [{st(m)}]  >",
                             st_sty(m)),
                            ("4", f"scripted_user_func dh,page,sys,{lang}",
                             "通用设置 / Language  >" if is_cn else "System / 中文语言  >",
                             "hi"),
                            ("5", f"scripted_user_func dh,close,none,{lang}",
                             "关闭" if is_cn else "Close",
                             "dim"),
                        ],
                    ))

        # 1. Module 1: 3D Damage & Skulls (2 enabled x 4 content x 4 targets = 32 states)
        popup_modes = (
            [("a", "伤害+骷髅"), ("d", "仅伤害"), ("k", "仅击杀+1"), ("s", "纯骷髅")]
            if is_cn else
            [("a", "Dmg+Skulls"), ("d", "Damage Only"), ("k", "Kill +1"), ("s", "Skulls Only")]
        )

        def _tgt_lbl(c: int, s: int) -> str:
            if c and s:
                return "全部" if is_cn else "All"
            if (not c) and s:
                return "仅特感/Boss" if is_cn else "SI/Boss Only"
            if c and (not s):
                return "仅普通感染者" if is_cn else "Common Only"
            return "全关" if is_cn else "None"

        for d in (0, 1):
            for pm_key, pm_lbl in popup_modes:
                for c in (0, 1):
                    for s in (0, 1):
                        blocks.append(_fmt_menu_block(
                            f"DmgHudDmg_{tag}_{d}_{pm_key}_{c}{s}",
                            "3D 伤害飘字" if is_cn else "3D Damage & Skulls",
                            [
                                ("1", f"scripted_user_func dh,1,dmg,{lang}",
                                 f"3D 伤害飘字  [{st(d)}]" if is_cn else f"3D Damage  [{st(d)}]",
                                 st_sty(d)),
                                ("2", f"scripted_user_func dh,popup_mode,dmg,{lang}",
                                 f"显示内容: [{pm_lbl}]" if is_cn else f"Content: [{pm_lbl}]",
                                 "hi"),
                                ("3", f"scripted_user_func dh,2,dmg,{lang}",
                                 f"生效目标: [{_tgt_lbl(c, s)}]" if is_cn else f"Targets: [{_tgt_lbl(c, s)}]",
                                 "hi"),
                                ("4", f"scripted_user_func dh,page,dmg_style,{lang}",
                                 "外观与样式 (血环/描边/字号/样式)  >" if is_cn else "Style & HP Ring  >",
                                 "hi"),
                                ("5", f"scripted_user_func dh,page,main,{lang}",
                                 "<< 返回" if is_cn else "<< Back",
                                 "dim"),
                            ],
                        ))

        # 1->4. Module 1 Subpage 1: Style & HP Ring (3 ring x 3 outlines x 3 sizes = 27 states)
        ring_modes = (
            [(1, "● 渐出", "on"), (2, "● 瞬消", "on"), (0, "○ 关", "off")]
            if is_cn else
            [(1, "● Fade", "on"), (2, "● Instant", "on"), (0, "○ OFF", "off")]
        )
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
        for r, r_lbl, r_sty in ring_modes:
            for o_key, o_lbl in outlines:
                for s_key, s_lbl in sizes:
                    blocks.append(_fmt_menu_block(
                        f"DmgHudDmgSt_{tag}_{r}_{o_key}_{s_key}",
                        "3D 飘字外观与样式" if is_cn else "3D Style & HP Ring",
                        [
                            ("1", f"scripted_user_func dh,3,dmg_style,{lang}",
                             f"特感/Boss 血环: [{r_lbl}]" if is_cn else f"SI / Boss HP Ring: [{r_lbl}]",
                             r_sty),
                            ("2", f"scripted_user_func dh,5,dmg_style,{lang}",
                             f"描边风格: [{o_lbl}]" if is_cn else f"Outline: [{o_lbl}]",
                             "hi"),
                            ("3", f"scripted_user_func dh,6,dmg_style,{lang}",
                             f"飘字字号: [{s_lbl}]" if is_cn else f"Text Size: [{s_lbl}]",
                             "hi"),
                            ("4", f"scripted_user_func dh,page,dmg_style2,{lang}",
                             "样式 · 透明 · 速度  >" if is_cn else "Style · Opacity · Speed  >",
                             "hi"),
                            ("5", f"scripted_user_func dh,page,dmg,{lang}",
                             "<< 返回" if is_cn else "<< Back",
                             "dim"),
                        ],
                    ))

        # 1->4->4. Module 1 Subpage 2: Popup Style, Opacity & Speed (2 anim x 4 alpha x 3 speed = 24 states)
        anim_styles = (
            [("apex", "累计混合"), ("arc", "抛物线")]
            if is_cn else
            [("apex", "Hybrid"), ("arc", "Fountain")]
        )
        alpha_modes = (
            [("auto", "自动(近淡)"), ("100", "100%"), ("75", "75%"), ("50", "50%")]
            if is_cn else
            [("auto", "Auto (Close)"), ("100", "100%"), ("75", "75%"), ("50", "50%")]
        )
        speed_modes = (
            [("normal", "标准"), ("fast", "快"), ("slow", "慢")]
            if is_cn else
            [("normal", "Normal"), ("fast", "Fast"), ("slow", "Slow")]
        )
        for a_key, a_lbl in anim_styles:
            for al_key, al_lbl in alpha_modes:
                for sp_key, sp_lbl in speed_modes:
                    blocks.append(_fmt_menu_block(
                        f"DmgHudDmgSt2_{tag}_{a_key}_{al_key}_{sp_key}",
                        "样式 · 透明 · 速度" if is_cn else "Style, Opacity & Speed",
                        [
                            ("1", f"scripted_user_func dh,dmg_anim,dmg_style2,{lang}",
                             f"飘字样式: [{a_lbl}]" if is_cn else f"Popup Style: [{a_lbl}]",
                             "hi"),
                            ("2", f"scripted_user_func dh,dmg_alpha,dmg_style2,{lang}",
                             f"不透明度: [{al_lbl}]" if is_cn else f"Opacity: [{al_lbl}]",
                             "hi"),
                            ("3", f"scripted_user_func dh,dmg_speed,dmg_style2,{lang}",
                             f"飘字速度: [{sp_lbl}]" if is_cn else f"Popup Speed: [{sp_lbl}]",
                             "hi"),
                            ("4", f"scripted_user_func dh,dmg_default,dmg_style2,{lang}",
                             "恢复 3D 飘字默认" if is_cn else "Reset 3D Defaults",
                             "def"),
                            ("5", f"scripted_user_func dh,page,dmg_style,{lang}",
                             "<< 返回" if is_cn else "<< Back",
                             "dim"),
                        ],
                    ))

        # 2. Module 2: Bottom Kill HUD (2 enabled x 5 positions x 4 scales = 40 states)
        positions = (
            [("bot", "中下"), ("low", "更靠下"), ("top", "顶部居中"), ("tr", "右上角"), ("tl", "左上角")]
            if is_cn else
            [("bot", "Bottom"), ("low", "Lower Bottom"), ("top", "Top Center"), ("tr", "Top Right"), ("tl", "Top Left")]
        )
        scales = ["720p", "1080p", "2k", "4k"]
        for h in (0, 1):
            for p_key, p_lbl in positions:
                for sc in scales:
                    blocks.append(_fmt_menu_block(
                        f"DmgHudKill_{tag}_{h}_{p_key}_{sc}",
                        "底部击杀计数栏" if is_cn else "Bottom Kill HUD",
                        [
                            ("1", f"scripted_user_func dh,4,hud,{lang}",
                             f"底部击杀计数栏  [{st(h)}]" if is_cn else f"Bottom Kill HUD  [{st(h)}]",
                             st_sty(h)),
                            ("2", f"scripted_user_func dh,7,hud,{lang}",
                             f"预设位置: [{p_lbl}]" if is_cn else f"Preset Pos: [{p_lbl}]",
                             "hi"),
                            ("3", f"scripted_user_func dh,8,hud,{lang}",
                             f"显示大小: [{sc}]" if is_cn else f"Scale: [{sc}]",
                             "hi"),
                            ("4", f"scripted_user_func dh,page,nudge2,{lang}",
                             "位置微调 & 布局重置  >" if is_cn else "Fine-Tune & Reset  >",
                             "hi"),
                            ("5", f"scripted_user_func dh,page,main,{lang}",
                             "<< 返回" if is_cn else "<< Back",
                             "dim"),
                        ],
                    ))

        # 2->4. Module 2 Subpage: Fine-Tune Hub (nudge2) -> Directional Move (nudge)
        for step in (2, 4, 6, 8, 10, 20):
            blocks.append(_fmt_menu_block(
                f"DmgHudNudgeOpt_{tag}_{step}",
                "位置微调 & 布局重置" if is_cn else "Fine-Tune & Reset",
                [
                    ("1", f"scripted_user_func dh,page,nudge,{lang}",
                     "方向移动 (↑↓←→)  >" if is_cn else "Move (↑↓←→)  >",
                     "hi"),
                    ("2", f"scripted_user_func dh,nudge_step,nudge2,{lang}",
                     f"微调幅度: [{step}px]" if is_cn else f"Step: [{step}px]",
                     "hi"),
                    ("3", f"scripted_user_func dh,nudge_reset,nudge2,{lang}",
                     "偏移归零" if is_cn else "Reset Offset",
                     "def"),
                    ("4", f"scripted_user_func dh,hud_default,nudge2,{lang}",
                     "恢复默认布局" if is_cn else "Reset Default Layout",
                     "def"),
                    ("5", f"scripted_user_func dh,page,hud,{lang}",
                     "<< 返回" if is_cn else "<< Back",
                     "dim"),
                ],
            ))
            blocks.append(_fmt_menu_block(
                f"DmgHudNudge_{tag}_{step}",
                f"方向移动 ({step}px)" if is_cn else f"Move ({step}px)",
                [
                    ("1", f"scripted_user_func dh,nudge_u,nudge,{lang}",
                     "↑ 上移" if is_cn else "↑ Up", "hi"),
                    ("2", f"scripted_user_func dh,nudge_d,nudge,{lang}",
                     "↓ 下移" if is_cn else "↓ Down", "hi"),
                    ("3", f"scripted_user_func dh,nudge_l,nudge,{lang}",
                     "← 左移" if is_cn else "← Left", "hi"),
                    ("4", f"scripted_user_func dh,nudge_r,nudge,{lang}",
                     "→ 右移" if is_cn else "→ Right", "hi"),
                    ("5", f"scripted_user_func dh,page,nudge2,{lang}",
                     "<< 返回" if is_cn else "<< Back", "dim"),
                ],
            ))

        # 3. Module 3: Hitmarker & Combat Audio (2 X x 5 vol x 2 fire = 20 states, single flat page)
        vl = lambda v: (("○ 关 0%" if is_cn else "○ OFF 0%") if v <= 0 else f"● {v}%")
        for m in (0, 1):
            for hv in (0, 25, 50, 75, 100):
                for f in (0, 1):
                    blocks.append(_fmt_menu_block(
                        f"DmgHudHit_{tag}_{m}_{hv}_{f}",
                        "准星打击与音效" if is_cn else "Hitmarker & SFX",
                        [
                            ("1", f"scripted_user_func dh,9,hit,{lang}",
                             f"准星打击反馈 X  [{st(m)}]" if is_cn else f"Hitmarker X  [{st(m)}]",
                             st_sty(m)),
                            ("2", f"scripted_user_func dh,hmvol,hit,{lang}",
                             f"打击音效音量: [{vl(hv)}]" if is_cn else f"Hitmarker Vol: [{vl(hv)}]",
                             st_sty(hv > 0)),
                            ("3", f"scripted_user_func dh,10,hit,{lang}",
                             f"燃烧瓶火烧反馈  [{st(f)}]" if is_cn else f"Fire DOT Feedback  [{st(f)}]",
                             st_sty(f)),
                            ("4", f"scripted_user_func dh,hit_default,hit,{lang}",
                             "恢复默认" if is_cn else "Reset Default",
                             "def"),
                            ("5", f"scripted_user_func dh,page,main,{lang}",
                             "<< 返回" if is_cn else "<< Back",
                             "dim"),
                        ],
                    ))

        # 4. Module 4: System Settings (5 UI vol states)
        for uv in (0, 25, 50, 75, 100):
            blocks.append(_fmt_menu_block(
                f"DmgHudSys_{tag}_{uv}",
                "通用设置" if is_cn else "System Settings",
                [
                    ("1", f"scripted_user_func dh,toggle_lang,sys,{lang}",
                     "语言 / Language: 中文 -> English" if is_cn else "Language / 语言: English -> 中文",
                     "hi"),
                    ("2", f"scripted_user_func dh,uivol,sys,{lang}",
                     f"菜单按键音量: [{vl(uv)}]" if is_cn else f"Menu UI Vol: [{vl(uv)}]",
                     st_sty(uv > 0)),
                    ("3", f"scripted_user_func dh,0,sys,{lang}",
                     "清零本局击杀计数" if is_cn else "Reset Match Stats",
                     "def"),
                    ("4", f"scripted_user_func dh,all_default,sys,{lang}",
                     "全部恢复默认" if is_cn else "Reset All Defaults",
                     "def"),
                    ("5", f"scripted_user_func dh,page,main,{lang}",
                     "<< 返回" if is_cn else "<< Back",
                     "dim"),
                ],
            ))

    # Convenience launcher menu if a user runs `show_menu DmgHudMain` manually
    blocks.append(_fmt_menu_block(
        "DmgHudMain",
        "3D Damage & Hitmarkers | Language",
        [
            ("1", "scripted_user_func dh,open,cn", "打开中文设置菜单", "hi"),
            ("2", "scripted_user_func dh,open,en", "Open English Menu", "hi"),
            ("5", "scripted_user_func dh,close,none", "关闭 / Close", "dim"),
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
        "DmgHudMain_CN_111", "DmgHudMain_EN_111",
        "DmgHudMain_CN_010", "DmgHudMain_EN_010",
        "DmgHudDmg_CN_1_a_11", "DmgHudDmg_EN_1_a_11",
        "DmgHudDmg_CN_1_d_11", "DmgHudDmg_EN_1_d_11",
        "DmgHudDmg_CN_1_s_01", "DmgHudDmg_EN_1_s_01",
        "DmgHudDmgSt_CN_1_light_m", "DmgHudDmgSt_EN_1_light_m",
        "DmgHudDmgSt_CN_2_light_m", "DmgHudDmgSt_EN_2_light_m",
        "DmgHudDmgSt2_CN_apex_auto_normal", "DmgHudDmgSt2_EN_apex_auto_normal",
        "DmgHudDmgSt2_CN_arc_50_fast", "DmgHudDmgSt2_EN_arc_50_slow",
        "DmgHudKill_CN_1_bot_1080p", "DmgHudKill_EN_1_bot_1080p",
        "DmgHudNudge_CN_6", "DmgHudNudge_EN_6",
        "DmgHudNudgeOpt_CN_6", "DmgHudNudgeOpt_EN_6",
        "DmgHudHit_CN_1_50_1", "DmgHudHit_EN_1_50_1",
        "DmgHudHit_CN_0_0_0", "DmgHudHit_EN_0_0_0",
        "DmgHudSys_CN_50", "DmgHudSys_EN_50",
        "DmgHudMain",
    ):
        assert f'"{required}"' in merged, f"Missing {required} in clientmenu.txt"
    assert "setinfo aaa_dh_cmd dh,page,dmg,cn" in merged, "Missing dual-channel setinfo command in clientmenu.txt"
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
    d.line([(0, 80), (w, 80)], fill=(235, 240, 248, 255), width=2)
    d.text((w // 2, 28), "CUSTOM SETTINGS MENU", font=f_hdr, fill=(255, 255, 255, 255), anchor="mm")
    d.text((w // 2, 58), "1-5 键按模块直达 · 纯白 [● 开] / 灰色 [○ 关] · 中英双语", font=f_sub, fill=(210, 222, 238, 255), anchor="mm")

    # Top card: Page 1 Feature Hub (CN)
    d.rounded_rectangle([(28, 92), (w - 28, 264)], radius=10, fill=(10, 13, 18, 236), outline=(140, 158, 182, 210), width=2)
    d.text((46, 110), "3D 伤害飘字 & 打击反馈 | 设置", font=f_menu_t, fill=(255, 255, 255, 255), anchor="lm")
    d.text((w - 46, 110), "首页", font=f_badge, fill=(134, 222, 255, 255), anchor="rm")
    d.line([(42, 126), (w - 42, 126)], fill=(70, 86, 110, 210), width=1)
    cn_rows = [
        ("1.", "3D 伤害飘字  [● 开]  >", (255, 255, 255)),
        ("2.", "底部击杀计数栏  [● 开]  >", (255, 255, 255)),
        ("3.", "准星打击与音效  [○ 关]  >", (132, 136, 144)),
        ("4.", "通用设置 / Language  >", (255, 255, 255)),
    ]
    for i, (num, txt, col) in enumerate(cn_rows):
        ry = 143 + i * 23
        d.text((48, ry), num, font=f_item, fill=(*col, 255), anchor="lm")
        d.text((74, ry), txt, font=f_item, fill=(*col, 255), anchor="lm")
    d.line([(48, 230), (240, 230)], fill=(116, 122, 132, 200), width=1)
    d.text((48, 247), "5.", font=f_item, fill=(255, 255, 255, 255), anchor="lm")
    d.text((74, 247), "关闭", font=f_item, fill=(255, 255, 255, 255), anchor="lm")

    # Bottom card: 3D Damage Subpage (EN)
    d.rounded_rectangle([(28, 274), (w - 28, 446)], radius=10, fill=(10, 13, 18, 236), outline=(140, 158, 182, 210), width=2)
    d.text((46, 292), "3D Damage & Skulls", font=f_menu_t, fill=(255, 255, 255, 255), anchor="lm")
    d.text((w - 46, 292), "English", font=f_badge, fill=(134, 222, 255, 255), anchor="rm")
    d.line([(42, 308), (w - 42, 308)], fill=(70, 86, 110, 210), width=1)
    en_rows = [
        ("1.", "3D Damage  [● ON]", (255, 255, 255)),
        ("2.", "Content: [Skulls Only]", (255, 255, 255)),
        ("3.", "Targets: [SI/Boss Only]", (255, 255, 255)),
        ("4.", "Style & HP Ring  >", (255, 255, 255)),
    ]
    for i, (num, txt, col) in enumerate(en_rows):
        ry = 325 + i * 23
        d.text((48, ry), num, font=f_item, fill=(*col, 255), anchor="lm")
        d.text((74, ry), txt, font=f_item, fill=(*col, 255), anchor="lm")
    d.line([(48, 412), (240, 412)], fill=(116, 122, 132, 200), width=1)
    d.text((48, 429), "5.", font=f_item, fill=(255, 255, 255, 255), anchor="lm")
    d.text((74, 429), "<< Back", font=f_item, fill=(255, 255, 255, 255), anchor="lm")

    d.rectangle([(0, 452), (w, h)], fill=(12, 16, 22, 255))
    d.text((w // 2, 471), "Chat: !dh / !dmghud  |  Keys 1-5  |  White [● ON] / Grey [○ OFF]", font=f_foot, fill=(134, 222, 255, 255), anchor="mm")
    d.text((w // 2, 495), "Zero HUD Conflict (Conflicts only with Admin Menu)", font=f_foot, fill=(176, 186, 202, 255), anchor="mm")

    buf = io.BytesIO()
    im.convert("RGB").save(buf, format="JPEG", quality=93, optimize=True)
    return buf.getvalue()


def build_addoninfo_txt() -> bytes:
    text = f'''"AddonInfo"
{{
\taddonSteamAppID\t\t550
\taddontitle\t\t"Custom Settings Menu ({RELEASE_VERSION_TAG})"
\taddonversion\t\t"{RELEASE_VERSION_NUM}"
\taddonauthor\t\t"GVH"
\taddonURL0\t\t"{MAIN_PACK_URL}"
\taddonContent_Script\t1
\taddonDescription\t"Optional lightweight ClientMenu.txt custom settings menu for 3D Damage, Kills & Hitmarkers (Workshop ID 3849650006). Type !dmghud (or !dh) for a 1-5 key category menu with Page 1 CN/EN language toggle, 0-100% audio volume controls, and real-time [ON/OFF] status. Zero HUD conflict; conflicts only with other ClientMenu.txt addons like Admin Menu."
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
