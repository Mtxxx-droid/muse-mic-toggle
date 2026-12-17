# Changelog

## 未发布 / Unreleased — 2026-12-18（文档）

- 经验泛化失效边界补「判活探针本身会假阴性」：单一探针查不到不等于进程死了（实测 `pgrep` 查不到正在运行的 Hammerspoon，`ps`/`lsappinfo`/心跳均证明活着）；判活至少两个独立探针交叉，探针矛盾先怀疑探针、别直接重开宿主。排障第 2 步与英文摘要同步

- Generalizing-the-pattern failure boundaries: a single liveness probe can false-negative (`pgrep` observed missing a running Hammerspoon while `ps`, `lsappinfo` and the heartbeat showed it alive); cross-check with two independent probes and suspect the probe before relaunching the host. Troubleshooting step 2 and the English summary updated to match

## 未发布 / Unreleased — 2026-12-17（文档）

- 经验泛化失效边界补「宿主进程整体退出、看门狗同死」：监听、指示、看门狗同住一个宿主进程时，宿主退出三者一起静默停摆，进程内自愈救不了自己；机器在线不等于监听活着，判活看外部心跳/状态文件时间戳，恢复靠外部重开宿主应用。排障第 2 步同步补明

- Generalizing-the-pattern failure boundaries: when listener, indicator and watchdog share one host process, the host exiting kills all three silently and in-process self-healing cannot revive itself; a machine being online does not prove the listener is alive — judge by external heartbeat/state-file timestamps and relaunch the host app. Troubleshooting step 2 updated to match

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
