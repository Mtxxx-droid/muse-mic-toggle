# Changelog

## 未发布 / Unreleased — 2026-12-13（文档）

- 经验泛化补「状态权威只能有一个」：异步回送是过去的快照，迟到旧回送盖回新状态会让开关连按不交替；本项目以设备实时音量为权威，缓存状态文件只宜启动同步一次、或带版本只接受更新的回送。失效边界同步补「状态双权威」一条

- Generalizing-the-pattern: one state authority only — a stale async echo overwriting a fresh toggle makes it stop alternating; sync cached state once at startup, or accept only newer versioned echoes. Matching failure-boundary entry added

## 未发布 / Unreleased — 2026-12-11（文档）

- README 新增「排障 / Troubleshooting」：点按没反应、看不到指示、红绿点对不上时按顺序自查（门控应用、Hammerspoon 进程、辅助功能授权、`taps-state.txt` / `indicator-state.txt` / `watchdog.log`）
- 经验泛化「原理」补一条：验收要在用户看得见的那一面做，日志正常不等于指示可见

- README: new Troubleshooting section (gate app, Hammerspoon process, Accessibility permission, state files under `~/.muse-mic-toggle/`)
- Generalizing-the-pattern: verify state feedback where the user actually looks; a correct log file is not a visible indicator

## v0.1.0 — 2026-12-09

首个公开版本 / First public release.

- 轻点右 Shift 开关麦（短按 <0.4 秒、无夹带键判定），正常打字不受影响
- 菜单栏红绿点状态指示（Mic On / Mic Off），2 秒刷新
- 关麦保存原音量、开麦精确恢复
- eventtap 看门狗：每 5 秒自检，被 macOS 停用的监听自动恢复
- 门控应用可配置（默认 Muse，可改任意应用或关闭）
- 一键安装/卸载脚本：自动安装 Hammerspoon、托管段并入 init.lua（先备份）

- Solo right-Shift tap toggles the system input volume; normal typing unaffected
- Menu bar Mic On/Off indicator, 2s refresh
- Saves and restores your exact previous input volume
- Event tap watchdog (5s self-check, auto-restart)
- Configurable gate app (Muse by default; any app, or none)
- One-command install/uninstall; Hammerspoon auto-install, managed init.lua block with backup
