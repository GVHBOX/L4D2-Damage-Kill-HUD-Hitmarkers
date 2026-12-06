# Custom Settings Menu — Steam 创意工坊说明（v0.0.6）

- **Steam Workshop ID**：`3849992101`
- **发布产物**：`dist/Custom_Settings_Menu_v0.0.6.vpk`（仅含 `scripts/clientmenu.txt`，完整保留原版投票菜单）

---

## 中文简介（Steam BBCode）

```bbcode
[h1]🎯 当前版本 · v0.0.6[/h1]
[hr][/hr]
[h2]⚙️ 使用说明[/h2]
本包为 [url=https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006][b]3D Damage, Kills & Hitmarkers[/b][/url] 的[b]纯可选弹窗扩展[/b]（非必装，需配合[b]主包 v0.0.6[/b] 使用）。
按 [b]Y[/b] 输入 [b]!dh[/b] 或 [b]!dmghud[/b] 呼出左侧原生弹窗菜单，全程仅用数字键 [b]1–5[/b] 点选（[b]5[/b] 键固定返回/关闭），支持中/英文切换与自动永久保存：
[code]
1. 3D 伤害飘字     开关 / 显示内容（含「仅伤害」） / 生效目标 / 外观与样式
   └─ 1 → 4 → 4    样式 · 透明 · 速度（累计混合/抛物线 · 4档不透明度 · 3档速度）
2. 底部击杀计数栏  开关 / 预设位置 / 屏幕缩放 / ↑↓←→ 像素微调
3. 准星打击与音效  打击 X 开关 / 打击音效 5 档音量 / 燃烧瓶火烧反馈
4. 通用设置        菜单按键音 5 档音量 / 中英语言切换 / 战绩清零 / 恢复默认
[/code]

[h2]⚠️ 不兼容说明[/h2]
[quote][list]
[*]❌ 与 [b]Admin Menu / Admin Menu 2.0[/b] 及其他修改 [b]scripts/clientmenu.txt[/b] 的弹窗菜单 Mod [b]硬冲突[/b]（引擎仅加载其中一份）。装了此类菜单的玩家请勿订阅本包，只订主包并用 [b]!dh[/b] 聊天指令即可完整设置。
[*]❌ 部分会覆写全局脚本钩子的 Bot AI 整合包（如 Advanced Bot AI）可能导致菜单无响应。
[*]❌ 仅限[b]单人模式[/b]与[b]本地服务器房主[/b]（不支持 Valve 官方服务器及绝大多数第三方服）；请保持本包与主包同为 [b]v0.0.6[/b]。
[/list][/quote]

[h2]✅ 已实测兼容[/h2]
[list]
[*]纯原版单机 / 本地联机（零作弊 [b]sv_cheats 0[/b] 稳定点选，不依赖第三方框架）
[*]Admin System [VScript]、Aim Down Sight Addon [VScript]、LinGe 基础库/整合版
[*]B4BHUD 2.0 / CSGO HUD 等所有第三方 HUD（不碰 [b]hudlayout.res[/b]）
[/list]

[h2]🔗 相关链接[/h2]
[url=https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006][b]📦 ▸ 主包页面[/b][/url]　　[url=https://github.com/GVHBOX/L4D2-Damage-Kill-HUD-Hitmarkers][b]🐙 ▸ GitHub (MIT)[/b][/url]
```

---

## English Description (Steam BBCode)

```bbcode
[h1]🎯 Current Version · v0.0.6[/h1]
[hr][/hr]
[h2]⚙️ How to Use[/h2]
This is a [b]100% optional companion popup menu[/b] for [url=https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006][b]3D Damage, Kills & Hitmarkers[/b][/url] (not required; requires [b]Main Pack v0.0.6[/b]).
Press [b]Y[/b] and type [b]!dh[/b] or [b]!dmghud[/b] to open the native left-side popup menu. Every page uses only keys [b]1–5[/b] (key [b]5[/b] is always Back / Close), with instant EN/CN switching and permanent auto-save:
[code]
1. 3D Damage       Toggle / Content (incl. Damage Only) / Targets / Style & HP Ring
   └─ 1 → 4 → 4    Style, Opacity & Speed (Hybrid/Fountain · 4 Opacity · 3 Speed)
2. Bottom Kill HUD Toggle / Preset Anchor / Scale / ↑↓←→ Pixel Nudge
3. Hitmarker & SFX Hitmarker X / 5-Tier Hitmarker Volume / Fire DOT Feedback
4. System / Lang   5-Tier Menu UI Volume / EN↔CN Language / Reset Stats & Defaults
[/code]

[h2]⚠️ Compatibility Notes[/h2]
[quote][list]
[*]❌ [b]Hard conflict[/b] with [b]Admin Menu / Admin Menu 2.0[/b] and any other addon modifying [b]scripts/clientmenu.txt[/b] (the engine only loads one). If you use Admin Menu, do not subscribe to this addon—subscribe to the Main Pack only and use [b]!dh[/b] chat commands for full settings.
[*]❌ Certain Bot AI packs that forcibly overwrite global VScript hooks (e.g., Advanced Bot AI) may prevent the menu from responding.
[*]❌ [b]Singleplayer[/b] and [b]Local Server host[/b] only (not supported on official Valve servers or most dedicated servers); keep both this addon and the Main Pack on [b]v0.0.6[/b].
[/list][/quote]

[h2]✅ Tested & Compatible[/h2]
[list]
[*]Pure vanilla Singleplayer / Local Co-op (works reliably with [b]sv_cheats 0[/b], no external framework required)
[*]Admin System [VScript], Aim Down Sight Addon [VScript], and LinGe Base / All-in-One
[*]All third-party HUDs such as B4BHUD 2.0 / CSGO HUD (does not touch [b]hudlayout.res[/b])
[/list]

[h2]🔗 Links[/h2]
[url=https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006][b]📦 ▸ Main Pack Page[/b][/url]　　[url=https://github.com/GVHBOX/L4D2-Damage-Kill-HUD-Hitmarkers][b]🐙 ▸ GitHub (MIT)[/b][/url]
```
