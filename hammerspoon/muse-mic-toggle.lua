-- muse-mic-toggle.lua
-- Tap the right Shift key to toggle the microphone (macOS system input volume).
-- Loaded from ~/.hammerspoon/init.lua via the managed block added by install.sh.
--
-- How it works:
--   * A solo right-Shift tap (press + release < 0.4s, no other key in between)
--     runs mic-toggle.applescript, which saves the current input volume and
--     sets it to 0, or restores the saved volume on the next tap.
--   * A menu bar item shows the live state: green "● Mic On" / red "● Mic Off".
--   * A watchdog checks every 5s that the event taps are still enabled
--     (macOS sometimes disables them) and restarts any that were stopped.

-- ===== Config =====
-- GATE_APP: only toggle while this app is running (its process name).
-- Default "Muse" — the toggle was built for voice chats with Muse.
-- It works with any voice AI assistant (or any app): change the name, or
-- set it to "" / nil to toggle regardless of which app is running.
local GATE_APP = "Muse"
local TAP_MAX = 0.4   -- seconds; press-to-release shorter than this = a tap
local RSHIFT = 60     -- keycode of the right Shift key

local HOME = os.getenv("HOME")
local STATE_DIR = HOME .. "/.muse-mic-toggle"
local TOGGLE_SCRIPT = hs.configdir .. "/mic-toggle.applescript"
hs.fs.mkdir(STATE_DIR)

-- ===== Right Shift tap listener =====
-- flagsChanged tells us when Shift goes down/up; keyDown marks the tap as
-- "used" if any other key is pressed while Shift is held, so normal typing
-- (Shift + letter, shortcuts, ...) never triggers the toggle.
local downAt = nil
local used = false

local keyTap = hs.eventtap.new({ hs.eventtap.event.types.keyDown }, function(e)
  if downAt ~= nil then used = true end
  return false
end)
keyTap:start()

local flagTap = hs.eventtap.new({ hs.eventtap.event.types.flagsChanged }, function(e)
  if e:getKeyCode() ~= RSHIFT then return false end
  if e:getFlags().shift then
    downAt = hs.timer.secondsSinceEpoch()
    used = false
  else
    if downAt ~= nil then
      local dur = hs.timer.secondsSinceEpoch() - downAt
      if dur < TAP_MAX and not used then
        hs.task.new("/usr/bin/osascript", nil, { TOGGLE_SCRIPT, GATE_APP or "" }):start()
      end
    end
    downAt = nil
  end
  return false
end)
flagTap:start()

hs.printf("muse-mic-toggle: right-shift tap listener loaded")

-- ===== Menu bar microphone indicator =====
-- Green ● "Mic On" = default input volume > 0; red ● "Mic Off" = volume 0.
local micMenu = hs.menubar.new()

local function micVol()
  local dev = hs.audiodevice.defaultInputDevice()
  if not dev then return 0 end
  return dev:inputVolume() or 0
end

local function refreshMicMenu()
  if not micMenu then return end
  local vol = micVol()
  local on = vol > 0
  local col = on and { red = 0.15, green = 0.8, blue = 0.3, alpha = 1 }
                  or { red = 0.95, green = 0.2, blue = 0.2, alpha = 1 }
  local label = on and "● Mic On" or "● Mic Off"
  micMenu:setTitle(hs.styledtext.new(label, { color = col, font = { size = 13 } }))
  micMenu:setMenu({
    { title = on and ("Microphone: on (volume " .. math.floor(vol + 0.5) .. ")") or "Microphone: off", disabled = true },
    { title = "Tap right Shift to toggle", disabled = true },
  })
  local f = io.open(STATE_DIR .. "/indicator-state.txt", "w")
  if f then
    local fr = micMenu:frame()
    local frs = fr and ("x=" .. tostring(fr.x) .. " y=" .. tostring(fr.y) .. " w=" .. tostring(fr.w) .. " h=" .. tostring(fr.h)) or "noframe"
    f:write((on and "on" or "off") .. " vol=" .. tostring(vol) .. " inbar=" .. tostring(micMenu:isInMenuBar()) .. " frame: " .. frs .. " at " .. os.date("%Y-%m-%d %H:%M:%S"))
    f:close()
  end
end

-- Refresh once at load, then poll every 2s (catches volume changes made elsewhere)
refreshMicMenu()
local micMenuTimer = hs.timer.doEvery(2, refreshMicMenu)

-- Refresh promptly after a toggle: shortly after right Shift is released
local micRefreshTap = hs.eventtap.new({ hs.eventtap.event.types.flagsChanged }, function(e)
  if e:getKeyCode() == RSHIFT and not e:getFlags().shift then
    hs.timer.doAfter(0.6, refreshMicMenu)
    hs.timer.doAfter(1.5, refreshMicMenu)
  end
  return false
end)
micRefreshTap:start()

hs.printf("muse-mic-toggle: menubar indicator loaded")

-- ===== Event tap watchdog =====
-- macOS can silently disable an event tap (slow callback, secure input, ...).
-- Every 5s, check all three taps and restart any that were disabled.
local function writeTapState(extra)
  local f = io.open(STATE_DIR .. "/taps-state.txt", "w")
  if f then
    f:write(string.format("at %s keyTap=%s flagTap=%s micRefreshTap=%s %s",
      os.date("%Y-%m-%d %H:%M:%S"),
      tostring(keyTap:isEnabled()), tostring(flagTap:isEnabled()), tostring(micRefreshTap:isEnabled()),
      extra or ""))
    f:close()
  end
end

local micTapWatchdog = hs.timer.doEvery(5, function()
  local fixed = {}
  if not keyTap:isEnabled() then keyTap:start(); table.insert(fixed, "keyTap") end
  if not flagTap:isEnabled() then flagTap:start(); table.insert(fixed, "flagTap") end
  if not micRefreshTap:isEnabled() then micRefreshTap:start(); table.insert(fixed, "micRefreshTap") end
  if #fixed > 0 then
    local msg = "restarted: " .. table.concat(fixed, ",")
    hs.printf("muse-mic-toggle watchdog: " .. msg)
    local f = io.open(STATE_DIR .. "/watchdog.log", "a")
    if f then f:write(os.date("%Y-%m-%d %H:%M:%S") .. " " .. msg .. "\n"); f:close() end
    writeTapState(msg)
  else
    writeTapState("")
  end
end)
writeTapState("watchdog-loaded")
hs.printf("muse-mic-toggle: watchdog loaded")
