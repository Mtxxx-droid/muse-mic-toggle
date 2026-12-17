# 右Shift开关麦（muse-mic-toggle）

**轻点右 Shift，一键开关麦。** 为在 Mac 上用语音跟 AI 助手聊天的人做的物理麦克风开关。

**Tap the right Shift key to mute/unmute your mic.** A physical mic switch for voice chats with AI assistants on macOS.

> 非 Meta 官方项目，与 Meta 无关。Unofficial project, not affiliated with Meta.

---

## 这是什么 / What is this

跟 Muse（或任何语音 AI 助手）语音聊天时，总有想让它「听不见」的瞬间：旁边有人跟你说话、要咳嗽、要说一句私事。找按钮太慢，组合键要想。

muse-mic-toggle 的解法是：**轻点一下右 Shift** —— 麦克风立刻关闭，菜单栏出现红点「● Mic Off」；再点一下，恢复到关闭前的原音量，菜单栏变绿点「● Mic On」。手不离键盘，一下就完。

它在系统层面工作（调的是 macOS 系统输入音量），所以**与用哪个 AI 无关**：Muse、ChatGPT、Gemini 或任何语音应用都能用。默认配置是「仅当 Muse 运行时生效」，这个门控可以在配置里改成任意应用，或直接关掉。

When voice-chatting with Muse (or any AI assistant), there are moments you want it *not* to hear: someone talks to you, you cough, you say something private. muse-mic-toggle makes that a single tap on the **right Shift key**: the mic mutes instantly with a red "● Mic Off" menu bar indicator; tap again and your previous volume is restored with a green "● Mic On". It works at the system level (macOS input volume), so it is **not tied to any specific AI app**. By default the toggle only fires while Muse is running; the gate app is configurable, or can be disabled entirely.

## 功能 / Features

- 轻点右 Shift 开关麦：按下到松开小于 0.4 秒、且期间没按其他键才触发
- **正常打字完全不受影响**：按住 Shift 打字、Shift+字母、组合键都不会误触
- 菜单栏常驻状态指示：绿点 Mic On / 红点 Mic Off，每 2 秒自检刷新
- 关麦前自动保存原音量，开麦时精确恢复（不是粗暴拉满）
- 自带看门狗：macOS 偶尔会停用按键监听，每 5 秒自检并自动恢复
- 默认仅当 Muse 运行时生效（可配置：改应用名或关闭门控）

- Solo right-Shift tap toggles the mic (press-to-release < 0.4s, no other key in between)
- **Normal typing is never affected**: holding Shift, Shift+letters, and shortcuts don't trigger it
- Always-visible menu bar indicator (green Mic On / red Mic Off), refreshed every 2s
- Restores your exact previous input volume on unmute
- Watchdog revives the key listeners if macOS disables them (checks every 5s)
- Gated to Muse by default; configurable to any app, or no gate

## 快速安装 / Quick install

```bash
git clone https://github.com/Mtxxx-droid/muse-mic-toggle.git
cd muse-mic-toggle
./install.sh
```

安装脚本会自动：

1. 安装 Hammerspoon（有 Homebrew 用 brew 装；没有则下载官方 1.1.1 安装包）
2. 把本项目配置装进 `~/.hammerspoon`（你原有的 Hammerspoon 配置只会多一段带标记的托管代码，改前自动备份，绝不覆盖）
3. 把 Hammerspoon 设为开机自启并启动它
4. 打开系统「辅助功能」设置页

**最后一步必须你本人点**：在 系统设置 > 隐私与安全性 > 辅助功能 里，确认 Hammerspoon 已勾选。监听键盘需要这个授权，macOS 规定任何软件都不能替你完成——谁宣传「全自动零点击」都是不老实。授权后重载一次 Hammerspoon 配置即可使用。

卸载：`./uninstall.sh`，只移除本项目的托管段和文件，不动你的其他 Hammerspoon 配置。

The installer sets up Hammerspoon and this config for you. One step is yours by macOS design: grant Hammerspoon **Accessibility** permission in System Settings > Privacy & Security > Accessibility. No software can grant it programmatically.

## 使用 / Usage

- 轻点**右 Shift** 一下：关麦；再点一下：开麦（恢复原音量）
- 看菜单栏：绿点 = 麦开，红点 = 麦关
- 改门控应用：编辑 `~/.hammerspoon/muse-mic-toggle.lua` 顶部的 `GATE_APP`（填应用进程名；填 `""` 表示不门控），然后重载 Hammerspoon 配置

## 工作原理 / How it works

- Hammerspoon 的 `hs.eventtap` 监听右 Shift（keycode 60）的按下/松开和期间的其他按键，用「短按 + 无夹带键」判定一次点按
- 触发后运行一个 AppleScript：先读系统输入音量，>0 就存下来再置 0；=0 就读回存值恢复（存值异常时兜底 100）
- 菜单栏指示直接读默认输入设备的实时音量，所以在别处改音量它也能跟上
- 看门狗定时检查三个 eventtap 的 `isEnabled()`，被系统停用的自动重新启动

## 开发故事 / How it was built

这个小工具是 2026 年 12 月 9 日一晚上、在真实使用中迭代出来的，每一步都是被实际问题推出来的：

1. 最初想用 F9 或组合键，用户否了——聊天时低头找键、想组合键都太慢。最后定下**右 Shift 单点**：它就在小指边上，而且单独点按不承载任何打字功能。
2. 第一版能开关了，但**看不见状态**——不知道麦到底是开是关，不敢说话。于是加了菜单栏红绿点指示。
3. 用着用着右 Shift 突然没反应：进程活着、定时器活着，是 macOS 把 eventtap 监听停用了。于是加了**看门狗**，每 5 秒自检自愈。
4. 指示还遇到过被挤到菜单栏隐藏区的问题——图标太多时它会看不见，这条写进了下面的已知限制，不藏着。

Built in one evening of real use (2026-12-09): F9/combo keys were rejected as too slow mid-conversation in favor of a right-Shift tap; the menu bar indicator exists because the first version gave no visible state; the watchdog exists because macOS silently disabled the event tap once and the toggle "just stopped working".

## 经验泛化：这套办法还能用在哪 / Generalizing the pattern

本项目不只是一个开关麦工具，更是一个可迁移的模式。把经验抽成四段，换个场景照样成立：

### 1. 原理 / Principle

- **复用一个「闲置手势」**：单独点按修饰键不承载任何打字功能，于是把这个空位变成物理开关——不用找键、不用记组合键，手不离键盘。
- **用判定规则区分意图与日常输入**：短按（<0.4 秒）+ 期间无夹带键，才算一次有意点按；按住、组合、打字一律不触发。开关的可靠性来自判定，不来自按键本身。
- **在系统层切换状态，而非应用层**：调的是系统输入音量，所以对任何应用都成立，不被某一个应用的快捷键绑死。
- **保存—置零—恢复，而非粗暴开关**：关之前存下原值，开时精确恢复；开关不该破坏用户原来的设置。
- **状态必须可见、监听必须自愈**：红绿点指示解决「不知道现在是开是关」；看门狗自检解决「监听被系统悄悄停用」——无反馈、无自愈的开关，迟早变成不敢用的开关。
- **用上下文门控缩小误触面**：默认仅目标应用运行时生效，开关只在需要它的场景里活着。
- **验收要在用户看得见的那一面做**：日志与状态文件说「正常」，只证明程序自认为正常；指示若被菜单栏隐藏区吞掉，用户那一面等于没装。状态反馈的验收标准是用户一眼能看到，不是后台文件写对了——真实使用中就出现过日志一切正常、用户却找不到指示的情况。
- **状态权威只能有一个，异步回送只是过去的快照**：切换判定与状态指示必须认同一个权威。本项目的指示直接读设备实时音量，设备即权威，在别处改音量也能跟上；反过来，若切换判定去读一份由设备异步回送写成的缓存状态文件，迟到的旧回送会把刚切换的新状态盖回旧值，下一次点按便误判当前状态，表现为「连按一直显示开、不交替」（同族开关控制的真实故障）。修法：状态文件只在启动同步时采纳一次，之后以本地状态为准；或给回送带版本号/时间戳、只接受更新的；或回送只作校验、不作权威。

### 2. 场景族 / Scenario family

同一原理覆盖一整族「需要瞬间切换、且要确知当前状态」的开关：麦克风静音（本项目）、摄像头/屏幕共享开关、勿扰/专注模式、听写与录音启停、播放暂停、演示模式（隐藏通知与桌面）、隐私遮蔽（一键隐藏敏感窗口）、灯光等智能家居开关。共同点：切换频繁、时机敏感、误触或状态不明都有代价。

### 3. 路径变体 / Path variants

每一项都可以替换，原理不变：

- **触发载体**：右 Shift（本项目）；或 Caps Lock、Fn、鼠标侧键、脚踏开关、桌面小按钮——选「手边闲置、单独动作无其他含义」的那个。
- **判定方式**：短按无夹带（本项目）；或双击、长按——长按适合防误触，双击适合与单击功能共存。
- **执行层**：系统音量（本项目）；或应用快捷键、AppleScript、快捷指令（Shortcuts）、设备 API——层越低，覆盖面越广；层越高，控制越精确。
- **状态反馈**：菜单栏指示（本项目）；或提示音、实体灯、屏幕角标——反馈通道要选用户当时真能感知到的。
- **门控条件**：指定应用运行中（本项目）；或会议进行中、特定时段、无门控全时生效。

### 4. 失效边界 / Failure boundaries

这些情况下别用这套模式，或必须先补强：

- **状态被硬件锁死**：增益锁在硬件上的专业声卡，软件置零无效——执行层够不着状态时，开关只是个摆设，须改走硬件控制。
- **需要分应用精确控制**：系统层开关对所有应用一刀切；只想静音某一个应用时，要下沉到应用层。
- **触发手势与日常习惯冲突**：触发键被其他软件占用、或用户打字习惯会频繁单独点按它，误触率会高到不可用——换载体，别调阈值硬撑。
- **权限与监听不可靠且无自愈**：辅助功能授权被收回、监听被系统停用时开关会静默失效；没有看门狗和可见状态，用户会以为「关了」其实没关——隐私场景下这是最危险的失效。
- **宿主进程整体退出、看门狗同死**：监听、指示与看门狗同住一个宿主进程（如 Hammerspoon）时，宿主退出会让三者一起静默停摆，进程内自愈救不了自己；机器在线不等于监听活着，判活要看外部可读的心跳或状态文件时间戳是否新鲜，恢复靠外部重开宿主应用（真实发生过：宿主停摆约一小时，同住功能全停，外部重开后积压才被消费）。
- **判活探针本身会假阴性**：单一探针查不到，不等于进程死了——实测 `pgrep` 查不到正在运行的 Hammerspoon，而进程表（`ps`）、应用注册表（`lsappinfo`）与外部心跳时间戳都证明它活着。判活至少用两个相互独立的探针交叉（进程/应用注册表一类，状态文件时间戳/可见指示一类）；探针互相矛盾时先怀疑探针，别直接重开宿主——重开会打断正在跑的监听与同住的队列。
- **误触代价不可逆**：发送、删除、付款这类动作不该用单键无确认触发；本模式只适合可逆、低代价的二值状态切换。
- **状态指示看不见**：指示被菜单栏隐藏区吞掉时等于没有反馈；反馈通道被遮挡的场景要换通道（如声音或实体灯）。
- **状态双权威、异步回送覆盖新状态**：本地切换与设备/服务端异步回送同时写状态时，旧快照覆盖新状态必然回跳，开关会不交替；状态可能被外部改动（如手动在设备面板上改）时，纯本地为准又会与真实脱节，须在重启/重新同步时校准，或检测到外部改动信号时重新采纳。

In short: reuse an idle gesture (a solo modifier tap carries no typing meaning), separate intent from everyday input with a strict tap rule, toggle state at the system layer, save-and-restore instead of clobbering, make state visible, self-heal the listener, and gate by context. The same pattern fits camera/screen-share toggles, Do Not Disturb, dictation, presentation mode, and privacy blanking — and it fails when state is hardware-locked, per-app precision is required, the gesture collides with typing habits, permissions/listener death goes unnoticed, the action is irreversible, or the state indicator can't be seen, or two competing sources of state let a stale async echo overwrite a fresh toggle so it stops alternating (keep one state authority: sync once at startup, then trust local state, or accept only newer versioned echoes).

## 排障 / Troubleshooting

按顺序查，先查最常见、最便宜的，不要一上来重装：

**点右 Shift 没反应**

1. 门控应用在运行吗？默认只有 Muse 运行时才触发（`GATE_APP`，见上「使用」）；目标应用没开时点按无反应是设计如此，不是坏了。
2. Hammerspoon 在运行吗？菜单栏或活动监视器里确认进程活着；没活就启动它。注意看门狗住在 Hammerspoon 进程内，进程整体退出时它不会自己复活，菜单栏红绿点也会一起消失——红绿点不见了先查这一条。用命令行查时别只靠 `pgrep`（实测会对正在运行的 Hammerspoon 假阴性），以活动监视器、`ps` 或 `lsappinfo` 与状态文件时间戳交叉确认，两个探针都说不在才算真不在。
3. 辅助功能授权还在吗？系统设置 > 隐私与安全性 > 辅助功能，确认 Hammerspoon 已勾选；系统升级或重装后授权可能被收回。
4. 看监听自检文件 `~/.muse-mic-toggle/taps-state.txt`：时间戳应在最近几秒内（看门狗每 5 秒刷新一次），且三个 tap 都应为 `true`。时间戳停住 = Hammerspoon 配置没在跑，重载一次配置；某个 tap 反复变 `false`，看同目录 `watchdog.log` 的重启记录。

**看不到菜单栏红绿点**

1. 先点开菜单栏的溢出/隐藏区找找——图标太多时 macOS 会把指示挤进去，程序一切正常、只是你看不见（真实使用中发生过）。
2. 看 `~/.muse-mic-toggle/indicator-state.txt`：`inbar=true` 说明指示确实在菜单栏里，是被挤到隐藏区了；清理或隐藏几个不常用的菜单栏图标腾位，可尝试按住 Command 拖动图标调序。
3. `inbar=false` 或文件时间戳不刷新（正常每 2 秒刷新）：重载 Hammerspoon 配置，再回头查上面「没反应」的第 2、3 步。

**红绿点与实际状态对不上**

指示读的是**默认输入设备**的实时音量（见 `indicator-state.txt` 里的 `vol=`）。刚切换过耳机/声卡时，先确认系统默认输入设备是不是你以为的那台；增益锁在硬件上的专业声卡软件置零无效，指示会一直显示开——这类设备请用硬件静音，见「已知限制」。

In short: if a tap does nothing, check the gate app is running, Hammerspoon is alive, Accessibility permission is still granted, then read `~/.muse-mic-toggle/taps-state.txt` (fresh timestamp, all taps `true`). If you can't see the indicator, check the menu bar overflow area first and `indicator-state.txt` (`inbar=true` means it exists but is hidden). If the color looks wrong, the indicator follows the default input device's volume — check which device is default, and remember hardware-locked interfaces can't be muted in software. If the indicator vanished entirely, suspect the host process itself: the watchdog lives inside it and cannot revive it, so relaunch the host app — a machine being online does not prove the listener is alive; check heartbeat/state-file timestamps from outside. And distrust a single liveness probe: `pgrep` has been observed missing a running Hammerspoon while `ps`, `lsappinfo` and the heartbeat all showed it alive — cross-check with two independent probes before relaunching anything.

## 已知限制 / Known limitations

- 关的是 **macOS 系统输入音量**，生效期间对**所有应用**生效，不只目标 AI 应用
- 只对「输入音量可由软件控制」的设备有效；某些专业声卡把增益锁在硬件上，软件置零无效，这类设备请用其硬件静音
- 菜单栏图标过多时，指示可能被 macOS 挤进隐藏区，需要点开菜单栏溢出区才能看到——保持菜单栏清爽可缓解
- 仅 macOS；触发键目前固定为右 Shift（可在 Lua 里改 keycode）

- It mutes the **system** input volume, so all apps are muted, not just the AI app
- Only works with devices whose input volume is software-controllable; pro interfaces with hardware-locked gain need their hardware mute
- On a crowded menu bar, macOS may push the indicator into the hidden overflow area
- macOS only; the trigger key is fixed to right Shift (change the keycode in the Lua file)

## 隐私 / Privacy

不联网、不录音、不上传任何数据。只监听一个键的按下与松开，不记录任何按键内容。状态与日志文件只写在本机 `~/.muse-mic-toggle/`。

No network, no audio recording, no telemetry. It listens to one key's down/up events only and never logs key contents.

## License

MIT © 2026 Mtxxx-droid
