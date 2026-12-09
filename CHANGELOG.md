# Changelog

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
