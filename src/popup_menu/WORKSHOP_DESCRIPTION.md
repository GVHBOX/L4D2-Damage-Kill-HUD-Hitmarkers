# Optional Popup Menu Addon — Steam 创意工坊说明

发布产物：`dist/Damage_Kill_HUD_Popup_Menu_Optional_v0.0.2.vpk`（仅含 `scripts/clientmenu.txt`，完整保留原版投票菜单）

**建议标题：**
`3D Damage & Hitmarkers - Optional Popup Menu | 可选原生弹窗设置菜单`

```bbcode
[h1]3D 伤害飘字 & 打击反馈 · 可选原生弹窗设置菜单 | Optional Popup Menu[/h1]

本扩展包为主包 [url=https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006]3D Damage, Kills & Hitmarkers (ID: 3849650006)[/url] 的 [b]可选配套组件[/b]（需配合主包 v0.0.2 及以上使用）。

[hr][/hr]
[h1]中文说明[/h1]
[list]
[*][b]首页分类导航 + 一键切语言 + 实时状态[/b]：按 [b]Y[/b] 输入 [b]!dmghud[/b]（或简写 [b]!dh[/b]），屏幕左侧自动弹出 L4D2 原生菜单。首页直接呈现「功能开关 / 外观 / 清零本局击杀计数 / 语言切换（中文 ↔ English）」，国内外玩家第一眼就能切换语言；「核心开关」集中收纳 3D 飘字、底部计数栏、准星打击反馈 X 与打击反馈音效（实时显示 [b][开][/b] / [b][关][/b]，开启音效时立刻试播命中音），并支持底部计数栏 [b]↑↓←→ 像素级位置微调（2/4/6/8/10/20px 可选幅度）[/b]与各分组一键恢复默认，所有设置自动永久保存，重启游戏或另开新局不重置。
[*][b]全页仅用 1~5 键 + 分割线固定 5 键返回/关闭 + 按键触感音效（免改键位）[/b]：因为求生之路 2 默认键位菜单只绑定 1~5 号武器栏，本弹窗每一页都只用 [b]1~5[/b] 键操作，并用横线将功能选项与底部 [b]5[/b] 键隔开——所有子页 [b]5[/b] 键永远固定 [b]<< 返回[/b]、首页 [b]5[/b] 键为 [b]关闭[/b]，肌肉记忆完全统一、不依赖 6~0 键；每次翻页、开关、微调、重置与关闭均配有程序合成的轻触音效反馈，所有玩家开箱即用。
[*][b]可选一键绑键[/b]：可在控制台绑定快捷键，例如 [b]bind k "scripted_user_func dh,open"[/b]。
[*][b]为什么拆成独立可选包？[/b] 本包只包含 [b]scripts/clientmenu.txt[/b]，与 B4BHUD 2.0、CSGO HUD 等所有 HUD 均 [b]0 冲突[/b]；但会与「管理员菜单（Admin Menu）」等同样修改 clientmenu.txt 的 Mod 冲突。装了管理员菜单的玩家只订主包即可，同样可用聊天版 !dmghud / !dh。
[/list]

[hr][/hr]
[h1]English[/h1]
[list]
[*][b]Page 1 Category Hub + Instant Language Toggle + Live Status[/b]: Press [b]Y[/b] and type [b]!dmghud[/b] (or short alias [b]!dh[/b]) to open the native left-side popup. Page 1 puts Toggles, Appearance, Reset Match Stats, and [b]Language / 语言 (English ↔ 中文)[/b] right up front; Core Toggles groups 3D Damage, Bottom Kill HUD, Hitmarker X, and Hitmarker SFX together with live [b][ON][/b] / [b][OFF][/b] badges (toggling SFX ON previews a hit sound immediately), plus per-category Reset Default and directional [b]↑↓←→ HUD pixel fine-tuning at 2/4/6/8/10/20px steps[/b]—all auto-saved permanently across restarts and new campaigns.
[*][b]Keys 1–5 Only + Fixed Key-5 Back/Close Divider + Tactile Button SFX (Zero Config Tweaks)[/b]: Every menu page uses only weapon slot keys [b]1–5[/b] with a clean visual divider above key [b]5[/b]—key [b]5[/b] is always [b]<< Back[/b] on every subpage and [b]Close[/b] on Page 1 for effortless muscle memory without needing keys 6–0—paired with crisp procedural UI audio feedback on every tap.
[*][b]Optional Hotkey[/b]: Bind any key in console, e.g. [b]bind k "scripted_user_func dh,open"[/b].
[*][b]Why Separate & Optional?[/b] Contains only [b]scripts/clientmenu.txt[/b] (preserving Valve's stock vote menus). [b]Zero conflict with B4BHUD 2.0, CSGO HUD, or any HUD mod[/b]—only conflicts with other clientmenu.txt mods such as Admin Menu.
[/list]
```
