# L4D2 3D 伤害飘字 · 击杀计数 HUD · 打击反馈

**简体中文** | [English](README.en.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Steam Workshop Main](https://img.shields.io/badge/Steam%20Workshop-3849650006-1b2838.svg)](https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006)
[![Steam Workshop Menu](https://img.shields.io/badge/Custom%20Settings%20Menu-3849992101-1b2838.svg)](https://steamcommunity.com/sharedfiles/filedetails/?id=3849992101)

把现代 FPS 的高刷打击感带进《求生之路 2》——订阅即用，不用改游戏目录。

| 主包封面 | Custom Settings Menu 封面 |
| :---: | :---: |
| ![主包封面](assets_preview/main_pack_preview.jpg) | ![Custom Settings Menu 封面](assets_preview/popup_menu_preview.jpg) |

- **Steam 创意工坊（主包）**：https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006
- **Steam 创意工坊（Custom Settings Menu 可选 1–5 键弹窗菜单）**：https://steamcommunity.com/sharedfiles/filedetails/?id=3849992101
- **B 站演示视频**：https://www.bilibili.com/video/BV1h5kqz2Ewg
- **YouTube 演示视频**：https://youtu.be/IZUYw4plrf8
- **制作名单**：天才程序员：`Gemini 4 Hydrogen & Neon` · 测试：`港村村长 (GVHBOX)`

---

## 功能与体验亮点

- **打中就跳 3D 伤害，暴击击杀一眼分辨**
  - 普攻白字、爆头红字，120Hz 丝滑飘字不卡顿；击杀弹出连跳骷髅（绿＝普感、黄＝特感、粉＝Tank / Witch）。
  - 特感、Tank、Witch 自带 360° 圆形血环，残血一目了然；支持轻描边 / 粗描边 / 无描边以及小、中、大三档字号。
- **底部常驻三色骷髅计数栏，怎么摆你说了算**
  - 实时统计整场战役的普感、特感、高危 Boss 击杀数，带 120Hz 弹跳动效，过关自动累计。
  - 进图看开场过场动画时会自动隐藏，不挡画面；终章上救援载具撤离时计数照常保留、不归零。
  - 内置 5 种预设位置、4 档屏幕缩放（720p / 1080p / 2K / 4K），还支持 **`↑↓←→` 像素级微调**（`2/4/6/8/10/20px` 步进），随便避开任何第三方 HUD。
- **准星三阶打击反馈 + 定制打击音效**
  - 普攻白 X（支持燃烧瓶持续跳字）、爆头红 X、特感/Boss 击杀金双 X，120Hz 贴合准星不遮挡视野。
  - 自带 10 条无损定制打击音效，100% 保持原音色且**不压低原版枪声**；支持打击音效与菜单按键音 `0%(关) / 25% / 50%(默认) / 75% / 100%` 五档独立调节与实时试听。
- **进游戏直接调，改完永久记住**
  - 聊天框输入 `!dmghud` 或 `!dh` 即可打开设置菜单，首页直接中/英互切，每一步操作都有清脆的按键触感音效，所有分组都带一键恢复默认。
  - 所有设置改完自动保存，退出重开游戏或另开新局都不会重置。
  - 搭配**可选弹窗扩展包**后，全程只用键盘 **`1–5` 键**就能点选（选项和返回之间带横线分隔，所有子页固定按 `5` 返回、首页按 `5` 关闭），不用去控制台改键位。

---

## 兼容性、防冲突与服务器说明

| 维度 | 说明与涉及文件 |
| :--- | :--- |
| **HUD 兼容性（零冲突）** | 主包**不覆写** `scripts/hudlayout.res`；三阶准星 Hitmarker 合并为 91 帧贴图挂载于原生 `resource/ui/hud/hudscriptedmode.res` 的 `Elem00Im`（`HUD_LEFT_TOP`）槽位，与 **B4BHUD 2.0**、**CSGO HUD** 及绝大多数第三方 HUD / `itempickup.res` 自定义准星 **0 冲突**。 |
| **音效兼容性（零冲突）** | 主包**不覆写** `scripts/soundmixers.txt`；打击音效走原版内置 `LOUD` 混音通道（`sound/loud/aaa_hitmarker/*.mp3`），菜单按键音效走原版 `ui/` 纯干声通道（`sound/ui/aaa_dmg_hud/*.mp3`，`dsp=0`），与特感脚步增强、枪声平衡、自定义混音包 **0 冲突**。 |
| **弹窗菜单兼容性** | 主包**不含** `scripts/clientmenu.txt`，与 **Admin Menu** **0 冲突**。原生弹窗已拆为独立可选包（`Custom_Settings_Menu`，创意工坊 ID `3849992101`），仅修改 `scripts/clientmenu.txt`（完整保留原版投票菜单），仅与同类 `clientmenu.txt` Mod 冲突。 |
| **已知潜在冲突** | 仅与极少数同样修改 `resource/ui/hud/hudscriptedmode.res` 的脚本 HUD Mod 冲突。脚本入口方面，`aaa_dmg_hud.nut` 内置对 `aaa_hitmarker.nut` 的自动补载，可兼容部分覆写 `director_base_addon.nut` 的脚本 Mod。 |
| **单人 / 本地服 / 第三方服务器** | 本项目为纯 Steam 创意工坊 **VScript（Squirrel 2.2）** 方案，仅在**单人模式**与**本地主机（Local Host）**生效；本地联机时**所有队友必须同步订阅**。受引擎机制所限，**不支持官方服务器及未安装对应插件的第三方服务器**（如需服务器或客户端框架版，欢迎参考下方开源移植指南）。 |
| **零音频副作用小数同步与防漂移** | 特感/Boss 计数以纯小数（`0.XXXYYY`）写入 `dsp_player`，引擎音频层只读 `GetInt() == 0` 杜绝任何回声/发虚，同时避让原版水下/爆炸临时 DSP；开场过场自动隐藏 HUD，终章撤离 `finale_vehicle_leaving` 自动保数。 |
| **配置持久化路径** | 全部设置写入 L4D2 原生沙盒文件 `left4dead2/ems/aaa_dmg_hud_prefs.cfg`（仅修改设置时写入一次，平时战斗过程零磁盘 I/O）。 |

---

## 从源码构建

需要 **Python 3.10+**（纯 Python VPK v1 打包 + `imageio-ffmpeg` 内置 FFmpeg，无需额外安装 Valve `vpk.exe` 或外部 FFmpeg）：

```bash
pip install -r requirements.txt
python build_all.py
```

构建完成后，产物会输出至 `dist/`（同时在 `staging/` 生成未打包镜像）：
- `dist/Damage_Kill_HUD_Hitmarker_Workshop_v0.0.3.vpk` — 二合一主包
- `dist/Custom_Settings_Menu_v0.0.3.vpk` — 可选 `1–5` 键原生弹窗菜单扩展包（Custom Settings Menu）

---

## 目录结构

```text
├── build_all.py                                # 一键构建主包 + 弹窗包
├── requirements.txt                            # Python 依赖列表
├── CHANGELOG.md                                # 更新日志
├── vscripts_readable/                          # 可直接在线阅读的 Squirrel 2.2 VScript 源码
│   ├── aaa_dmg_hud.nut                         # 3D 飘字、血环、三色骷髅 HUD、菜单与持久化存盘
│   ├── aaa_hitmarker.nut                       # 三阶准星打击反馈 X 与 8 路鼓点音效控制
│   ├── director_base_addon.nut                 # 创意工坊独立入口加载器
│   └── scriptedmode_addon.nut                  # scriptedmode 独立入口加载器
├── src/
│   ├── shared/
│   │   ├── vpk_writer.py                       # 纯 Python VPK v1 打包与 CRC32 校验器
│   │   └── workshop_pack.py                    # Squirrel 2.2 语法校验与构建封装
│   ├── dmg_hud/
│   │   ├── build_dmg_hud_vpk.py                # 字体/骷髅/血环 VTF 渲染、UI DSP 音效合成与脚本生成
│   │   └── assets/                             # 矢量 skull.svg 与原版 hudscriptedmode.res 模板
│   ├── hitmarker/
│   │   ├── build_hitmarker_vpk.py              # 120Hz 三阶打击反馈 VTF 渲染、音频母带与脚本生成
│   │   └── assets/sfx/                         # 10 条 16-bit 44.1kHz 无损 WAV 打击音效源
│   ├── main_pack/                              # 二合一主包构建脚本与工坊简介文案
│   └── popup_menu/                             # 可选弹窗菜单构建脚本、原版基线与工坊简介文案
└── assets_preview/                             # 512x512 预览封面图
```

---

## 社区二创与服务器移植（Skeeto / SourceMod）

本项目采用 **MIT 协议** 开源，欢迎社区开发者直接复用本项目的美术素材、动画参数或音效，移植到 **Skeeto** 客户端框架或 **SourceMod** 第三方服务器插件中：

- **无损打击音效源**：[`src/hitmarker/assets/sfx/`](src/hitmarker/assets/sfx/)（`hm_body_3.wav`–`hm_body_10.wav`、`hm_head.wav`、`hm_sikill.wav`）
- **矢量与程序渲染参数**：
  - 骷髅矢量图标：[`src/dmg_hud/assets/skull.svg`](src/dmg_hud/assets/skull.svg)
  - 120Hz 三阶打击反馈几何与动画曲线：[`src/hitmarker/build_hitmarker_vpk.py`](src/hitmarker/build_hitmarker_vpk.py)
  - 3D 飘字 / 血环配色与描边参数：[`src/dmg_hud/build_dmg_hud_vpk.py`](src/dmg_hud/build_dmg_hud_vpk.py)
  - 可读版 VScript 逻辑：[`vscripts_readable/`](vscripts_readable/)
- **署名说明**：按 MIT 协议保留原作者版权声明，并附回本仓库及原 Steam 创意工坊链接（`3849650006`）即可。
