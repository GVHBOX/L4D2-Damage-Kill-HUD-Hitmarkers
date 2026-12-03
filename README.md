# L4D2 3D 伤害飘字 · 击杀计数 HUD · 打击反馈

**简体中文** | [English](README.en.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Steam Workshop](https://img.shields.io/badge/Steam%20Workshop-3849650006-1b2838.svg)](https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006)

适用于《求生之路 2》（Left 4 Dead 2）的 **120Hz 3D 悬浮伤害飘字、三色骷髅计数 HUD、特感/Boss 圆形血环、MW19 风格三阶准星打击反馈与定制战术音效**（纯原生 VScript 方案，零 HUD / 音效冲突）。

| 主包封面 | 可选弹窗菜单封面 |
| :---: | :---: |
| ![主包封面](assets_preview/main_pack_preview.jpg) | ![弹窗菜单封面](assets_preview/popup_menu_preview.jpg) |

- **Steam 创意工坊（主包）**：https://steamcommunity.com/sharedfiles/filedetails/?id=3849650006
- **B 站演示视频**：https://www.bilibili.com/video/BV1h5kqz2Ewg
- **YouTube 演示视频**：https://youtu.be/IZUYw4plrf8
- **制作名单**：天才程序员：`Gemini 4 Hydrogen & Neon` · 测试：`港村村长 (GVHBOX)`

---

## 核心特性

- **120Hz 3D 悬浮伤害飘字 & 圆形血环**：白字普攻 / 红字爆头，击杀弹出绿（普感）/ 黄（特感）/ 粉（Tank & Witch）连跳骷髅计数；特感、Tank、Witch 附带 360° 进度血环；支持轻描边 / 粗描边 / 无描边与小/中/大字号。
- **120Hz 三色骷髅常驻计数 HUD**：屏幕底部常驻统计，过关自动累计；开场过场动画自动隐藏（兼容官图与三方图 `point_viewcontrol*`），终章救援撤离不丢数；支持 5 种预设位置、4 档分辨率缩放（720p / 1080p / 2K / 4K）与 **`↑↓←→` 像素级微调（2/4/6/8/10/20px）**。
- **120Hz 三阶准星打击反馈 X & 定制战术音效**：常规白 X（含燃烧瓶持续跳字）、爆头红 X、特感/Boss 击杀金双 X；10 条无损源软限幅母带打击音效（走原版 `LOUD` 满格通道，不压低原版枪声），支持独立开关静音。
- **零冲突架构**：主包**完全不修改** `scripts/hudlayout.res`、`scripts/soundmixers.txt`、`scripts/clientmenu.txt`，可与 **B4BHUD 2.0**、**CSGO HUD**、**Admin Menu** 及绝大多数音效/混音/皮肤 Mod 零冲突共存。
- **统一 `!dmghud`（`!dh`）设置菜单 + 永久存盘**：首页一键切换中/英文，配备程序 DSP 合成的 5 种按键触感音效，所有偏好自动保存至 `left4dead2/ems/aaa_dmg_hud_prefs.cfg`（重开游戏或新开战役不重置）。配套**可选轻量弹窗扩展包**，纯 `1–5` 键操作（横线分割，固定 `5` 键返回/关闭，无需绑定 `slot6/7`）。
- **适用范围**：纯 Steam 创意工坊 VScript 方案，仅限**单人模式与本地主机（Local Host）**；本地开黑时队友需同步订阅。

---

## 从源码构建

需要 **Python 3.10+**（纯 Python VPK v1 打包 + `imageio-ffmpeg` 内置 FFmpeg，无需额外安装 Valve `vpk.exe` 或外部 FFmpeg）：

```bash
pip install -r requirements.txt
python build_all.py
```

构建完成后，产物会输出至 `dist/`（同时在 `staging/` 生成未打包镜像）：
- `dist/Damage_Kill_HUD_Hitmarker_Workshop_v0.0.2.vpk` — 二合一主包
- `dist/Damage_Kill_HUD_Popup_Menu_Optional_v0.0.1.vpk` — 可选 `1–5` 键原生弹窗菜单扩展包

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
