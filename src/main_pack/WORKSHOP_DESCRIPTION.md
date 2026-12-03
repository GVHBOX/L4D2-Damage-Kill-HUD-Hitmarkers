# Steam 创意工坊发布说明文案（v0.0.2 二合一零 HUD 冲突 + `!dh` 菜单版）

发布产物：
- 二合一独立包：`dist/Damage_Kill_HUD_Hitmarker_Workshop_v0.0.2.vpk`
- 更新日志：`CHANGELOG.md`
- 静态备用封面：`preview.jpg`（打包内为 `addonimage.jpg`）
- 演示视频链接：
  - B 站：`https://www.bilibili.com/video/BV1h5kqz2Ewg`
  - YouTube：`https://youtu.be/IZUYw4plrf8`

---

## Steam 工坊中英合并简介（BBCode，直接全选复制粘贴）

**标题：**
`3D Damage, Kills & Hitmarkers | 3D伤害飘字 · 计数 · 打击反馈`

```bbcode
[h1]3D 伤害飘字 · 击杀计数 · 打击反馈 | 3D Damage · Kills · Hitmarkers[/h1]

[b]天才程序员 / Programmer[/b]：Gemini 4 Hydrogen & Neon　｜　[b]测试 / Tester[/b]：港村村长
[b]B站视频[/b]：[url=https://www.bilibili.com/video/BV1h5kqz2Ewg]BV1h5kqz2Ewg[/url]　｜　[b]YouTube[/b]：[url=https://youtu.be/IZUYw4plrf8]Watch Showcase[/url]

[hr][/hr]
[h1]中文简介[/h1]
订阅即用，120Hz 高刷丝滑体验，把现代 FPS 的打击感带进求生之路 2。
[list]
[*][b]3D 伤害飘字 & 圆形血环[/b]：白字普攻 / 红字爆头，击杀弹出绿/黄/粉连跳计数；特感、Tank、Witch 附带 360° 进度血环。
[*][b]三色骷髅计数 HUD[/b]：屏幕中下方常驻统计（绿 普感 · 黄 特感 · 粉 Boss），120Hz 弹跳动效，过关自动累计；开场相机动画期间自动隐藏。
[*][b]准星打击反馈 & 音效[/b]：常规白 X、爆头红 X、特感/Boss 击杀金双 X，支持燃烧瓶持续跳字与独立打击音效（支持单独静音，不压低原版枪声）。
[*][b]注意事项[/b]：仅限 [b]单人模式[/b] 与 [b]本地房主[/b]（官服不可用）；本地开黑时 [b]所有队友必须同步订阅[/b]；[b]不修改 hudlayout.res / soundmixers.txt / clientmenu.txt[/b]，可与 B4BHUD 2.0、CSGO HUD、Admin Menu、音效混音 Mod、枪皮、人物、地图零冲突混搭（仅与修改 hudscriptedmode.res 的极少数脚本 HUD 冲突）。
[/list]

[hr][/hr]
[h1]English[/h1]
Plug-and-play 120Hz combat feedback—bringing modern FPS impact feel into Left 4 Dead 2.
[list]
[*][b]3D Floating Damage & HP Ring[/b]: White normal hits / red headshots, green/yellow/pink kill popups, and a 360° circular HP ring on Special Infected, Tanks, and Witches.
[*][b]Triple-Skull Kill Counter HUD[/b]: Persistent bottom-center tracker (Green Common · Yellow SI · Pink Boss) with 120Hz bounce animations, carried across chapters and auto-hidden during opening camera cutscenes.
[*][b]3-Tier Hitmarkers & Custom SFX[/b]: White X for normal hits (incl. Molotov burn ticks), red X for headshots, and gold double-X for SI/Boss kills, with independent SFX toggle (preserves vanilla gunfire volume).
[*][b]Notes[/b]: [b]Singleplayer & Local Server host[/b] only (not Valve servers). [b]All teammates must subscribe[/b] in local co-op. [b]Does not override hudlayout.res, soundmixers.txt, or clientmenu.txt[/b]—zero conflict with B4BHUD 2.0, CSGO HUD, Admin Menu, audio/soundmixer mods, skins, and maps (only conflicts with rare mods modifying hudscriptedmode.res).
[/list]

[hr][/hr]
[h1]设置菜单 / Settings Menu (按 Y 输入 / Press Y · 设置自动永久保存 / Auto-Saved)[/h1]
[code]
!dmghud / !dh     -- 打开交互式设置菜单（支持中/英一键切换，输数字控制全部开关、音效、布局微调与恢复默认）
                     Open settings menu (CN/EN toggle, switches, SFX mute, HUD nudge & reset defaults; auto-saved)
!dmghud en / cn   -- 直接以英文 / 中文打开设置菜单
!hmsfx            -- 单独开关打击反馈音效（保留准星视觉 X） / Toggle Hitmarker SFX only
[/code]
*(仍兼容旧版快捷指令：!hm / !hmfire / !kills / !dmg reset；所有设置自动永久保存至 ems/aaa_dmg_hud_prefs.cfg，重开游戏不重置)*
```
