# Steam 创意工坊发布说明文案（v0.0.6 主包）

- **Steam Workshop ID**：`3849650006`
- **发布产物**：`dist/Damage_Kill_HUD_Hitmarker_Workshop_v0.0.6.vpk`
- **更新日志**：`CHANGELOG.md`
- **演示视频**：
  - B 站：`https://www.bilibili.com/video/BV1h5kqz2Ewg`
  - YouTube：`https://youtu.be/IZUYw4plrf8`

---

## 中文简介（Steam BBCode）

```bbcode
[h1]🎯 当前版本 · v0.0.6[/h1]
[hr][/hr]
[h2]⚙️ 游戏内设置[/h2]
按 [b]Y[/b] 打开聊天框，输入 [b]!dh[/b] 或 [b]!dmghud[/b] 查看指令列表（支持中/英一键切换，所有修改自动永久保存；近身贴脸自动缩字防挡视野）。
直接输入 [b]!dh 编号[/b]（注意中间有空格）即可随时切换对应开关：
[code]
!dh / !dmghud     打开设置指令列表
──────────────────────────────────────────────────────────
!dh 1             开关 3D 伤害飘字（关闭后底部计数栏照常计数）
!dh 2             3D 显示内容（伤害+骷髅 / 仅伤害 / 仅击杀+1 / 纯骷髅，或 !dh skull）
!dh 3             3D 生效目标（全部 / 仅特感与Boss / 仅普通感染者）
!dh 4             特感/Boss 圆形血环（渐出[默认] / 瞬消 / 关）
!dh 5             数字描边样式（轻描边 / 粗描边 / 无描边）
!dh 6             3D 飘字字号（小 / 中 / 大）
!dh 15            3D 飘字样式（累计混合[默认] / 抛物线）
!dh 16            3D 飘字不透明度（自动近淡[默认] / 100% / 75% / 50%）
!dh 17            3D 飘字速度（标准[默认] / 快 / 慢）
──────────────────────────────────────────────────────────
!dh 7             开关底部击杀计数栏（开启后强制接管并永久保存）
!dh 8             计数栏位置（中下 / 下偏上 / 中上 / 右上 / 左上）
!dh 9             计数栏缩放（720p / 1080p / 2K / 4K）
!dh u / d / l / r 像素级微调底部计数栏（上 / 下 / 左 / 右）
──────────────────────────────────────────────────────────
!dh 10            开关准星打击反馈 X
!dh 11            打击音效音量（0% 关 / 25% / 50% / 75% / 100%）
!dh 12            开关燃烧瓶/火焰持续跳字反馈
!dh 13            菜单按键音效音量（0% 关 / 25% / 50% / 75% / 100%）
!dh 14            切换菜单语言（中文 ↔ English）
──────────────────────────────────────────────────────────
!dh 0             清零本局击杀与伤害统计
!dh reset         全部设置恢复默认
!kills            查看当前局击杀与伤害战绩
[/code]

[h2]⚠️ 可选扩展与不兼容说明[/h2]
[quote][list]
[*]📌 [url=https://steamcommunity.com/sharedfiles/filedetails/?id=3849992101][b]Custom Settings Menu（自定义弹窗设置菜单）[/b][/url] 为[b]纯可选配套包[/b]——仅在主包基础上增加按键弹窗（不装也能用 [b]!dh[/b] 聊天指令完整设置；主包与该菜单包请同步保持同版本）。[b]仅该可选菜单包[/b]与 Admin Menu / Admin Menu 2.0 冲突；使用管理员菜单的玩家只订阅主包即可。
[*]❌ 不支持 Valve 官方服务器与多数第三方服务器（仅限[b]单人模式[/b]与[b]本地服务器房主[/b]）。本地联机开黑时[b]所有玩家必须同步订阅主包并重启一次游戏[/b]，未订阅或未重启的队友会看到准星半透明黑框/贴图缺失（紫黑格子）且听不到打击音效。
[*]❌ 极少数修改 hudscriptedmode.res 的脚本 HUD，以及暴力覆写全局钩子的部分 Bot AI / 整合脚本包（引擎机制限制）。
[/list][/quote]

[h2]✅ 已实测兼容[/h2]
[list]
[*]原版 30-Tick 与 100-Tick 本地房（全显示器帧率丝滑插值）
[*]B4BHUD 2.0 / CSGO HUD 等第三方 HUD 与自定义准星
[*]Aim Down Sight Addon [VScript]（机瞄）与 Admin System [VScript]
[*]LinGe VScripts Base / LinGe 整合版（HUD 冲突时自动礼让，输入 [b]!dh 7[/b] 可强制开启覆盖）
[*]各类音效/混音、枪皮、人物模型与第三方战役地图
[/list]

[h2]🔗 相关链接[/h2]
[url=https://www.bilibili.com/video/BV1h5kqz2Ewg][b]📺 ▸ B站演示视频[/b][/url]　　[url=https://youtu.be/IZUYw4plrf8][b]▶ ▸ YouTube 演示[/b][/url]　　[url=https://github.com/GVHBOX/L4D2-Damage-Kill-HUD-Hitmarkers][b]🐙 ▸ GitHub 开源 (MIT)[/b][/url]
```

---

## English Description (Steam BBCode)

```bbcode
[h1]🎯 Current Version · v0.0.6[/h1]
[hr][/hr]
[h2]⚙️ In-Game Settings[/h2]
Press [b]Y[/b] to open chat and type [b]!dh[/b] or [b]!dmghud[/b] to view the command list (instant EN/CN toggle, all changes auto-saved permanently; close-range popups auto-shrink to keep your view clear).
Type [b]!dh <number>[/b] (with a space in between) to toggle any option on the fly:
[code]
!dh / !dmghud     Open settings command list
──────────────────────────────────────────────────────────
!dh 1             Toggle 3D Damage Popups (Kill HUD keeps counting when OFF)
!dh 2             3D Content (Dmg+Skulls / Damage Only / Kill +1 / Skulls Only, or !dh skull)
!dh 3             3D Targets (All / SI & Boss Only / Common Only)
!dh 4             SI / Boss Circular HP Ring (Fade [Default] / Instant / OFF)
!dh 5             Text Outline Style (Light / Bold / None)
!dh 6             3D Text Size (Small / Medium / Large)
!dh 15            3D Popup Style (Hybrid [Default] / Fountain)
!dh 16            3D Popup Opacity (Auto Fade Near [Default] / 100% / 75% / 50%)
!dh 17            3D Popup Speed (Normal [Default] / Fast / Slow)
──────────────────────────────────────────────────────────
!dh 7             Toggle Bottom Kill Counter HUD (forces override & saves permanently)
!dh 8             Kill HUD Position (Bottom / Lower / Top / Top-Right / Top-Left)
!dh 9             Kill HUD Scale (720p / 1080p / 2K / 4K)
!dh u / d / l / r Pixel-nudge Bottom Kill HUD (Up / Down / Left / Right)
──────────────────────────────────────────────────────────
!dh 10            Toggle Crosshair Hitmarker X
!dh 11            Hitmarker SFX Volume (0% OFF / 25% / 50% / 75% / 100%)
!dh 12            Toggle Molotov / Fire DOT feedback
!dh 13            Menu UI SFX Volume (0% OFF / 25% / 50% / 75% / 100%)
!dh 14            Switch Menu Language (English ↔ 中文)
──────────────────────────────────────────────────────────
!dh 0             Reset current match kill & damage stats
!dh reset         Reset all settings to defaults
!kills            Show current match kill & damage summary
[/code]

[h2]⚠️ Optional Addon & Compatibility Notes[/h2]
[quote][list]
[*]📌 [url=https://steamcommunity.com/sharedfiles/filedetails/?id=3849992101][b]Custom Settings Menu[/b][/url] is a [b]100% optional companion addon[/b]—it only adds a 1–5 key popup menu on top of the main pack (you still get every setting via [b]!dh[/b] chat commands without it; keep both packs on the same version). [b]Only this optional menu addon[/b] conflicts with Admin Menu / Admin Menu 2.0—if you use Admin Menu, simply subscribe to the Main Pack only.
[*]❌ Not supported on official Valve servers or most third-party dedicated servers ([b]Singleplayer[/b] and [b]Local Server host[/b] only). In local co-op, [b]all players must subscribe to the Main Pack and restart the game once[/b]; teammates who haven't subscribed or restarted will see a translucent dark square / missing textures (purple-black checkerboard) and won't hear hitmarker SFX.
[*]❌ Rare scripted HUDs that override hudscriptedmode.res, and certain Bot AI / script packs that forcibly overwrite global VScript hooks (engine limitation).
[/list][/quote]

[h2]✅ Tested & Compatible[/h2]
[list]
[*]Vanilla 30-Tick and 100-Tick Local Servers (full display-FPS native client interpolation)
[*]Third-party HUDs & custom crosshairs such as B4BHUD 2.0 / CSGO HUD
[*]Aim Down Sight Addon [VScript] and Admin System [VScript]
[*]LinGe VScripts Base / LinGe All-in-One (auto-yields on HUD conflict; type [b]!dh 7[/b] to force-enable override)
[*]Audio / soundmixer packs, weapon skins, survivor/infected models, and custom campaigns
[/list]

[h2]🔗 Links[/h2]
[url=https://youtu.be/IZUYw4plrf8][b]▶ ▸ YouTube Showcase[/b][/url]　　[url=https://www.bilibili.com/video/BV1h5kqz2Ewg][b]📺 ▸ Bilibili Showcase[/b][/url]　　[url=https://github.com/GVHBOX/L4D2-Damage-Kill-HUD-Hitmarkers][b]🐙 ▸ GitHub Source (MIT)[/b][/url]
```
