local home = os.getenv("HOME")
local executable = home .. "/.config/aerospace/universes"
local aerospace = "/opt/homebrew/bin/aerospace"

local function switchUniverse(universe)
  hs.task.new(executable, nil, { universe }):start()
end

local function startSwipe(swipe, fingers)
  local currentSwipe, fired
  swipe:start(fingers, function(direction, distance, id)
    if id ~= currentSwipe then currentSwipe, fired = id, false end
    if not fired and distance > 0.20 then
      if direction == "left" then
        fired = true
        switchUniverse("travail")
      elseif direction == "right" then
        fired = true
        switchUniverse("perso")
      end
    end
  end)
end

universeSwipe = hs.loadSpoon("Swipe")
startSwipe(universeSwipe, 4)

local paper = hs.loadSpoon("PaperWM")
paper.swipe_fingers = 3
paper.default_width = 0.75

local function secondaryScreen()
  local primary = hs.screen.primaryScreen()
  for _, screen in ipairs(hs.screen.allScreens()) do
    if screen:id() ~= primary:id() then return screen end
  end
end

local function readState(name)
  local file = io.open(home .. "/Library/Caches/aerospace-universes/" .. name, "r")
  if not file then return nil end
  local result = file:read("*l")
  file:close()
  return result
end

local function recoverWindows()
  if secondaryScreen() then return end
  local universe = readState("last-universe")
  local target = universe == "travail" and readState("travail") or readState("perso")
  if not target or not target:match("^T?%d$") then target = "1" end
  hs.task.new(aerospace, function(code, stdout)
    if code ~= 0 or secondaryScreen() then return end
    for id in stdout:gmatch("%d+") do
      hs.task.new(aerospace, nil, { "move-node-to-workspace", "--window-id", id, target }):start()
    end
  end, { "list-windows", "--workspace", "AUX", "--format", "%{window-id}" }):start()
end

local activeScreen
local knownWindows = {}
local function syncWindows()
  if not activeScreen or not secondaryScreen() then return end
  local currentWindows = {}
  for _, window in ipairs(paper.window_filter:getWindows()) do
    currentWindows[window:id()] = window
  end
  local affectedSpaces = {}
  for id, window in pairs(knownWindows) do
    if not currentWindows[id] and paper.state.windowIndex(window) then
      local space = paper.windows.removeWindow(window, true)
      if space then affectedSpaces[space] = true end
    end
  end
  paper.windows.refreshWindows()
  for space in pairs(affectedSpaces) do
    local columns = paper.state.windowList(space)
    local anchor = columns and columns[1] and columns[1][1]
    if anchor then paper:tileSpace(space, anchor) end
  end
  knownWindows = currentWindows
end

local function updateSecondary()
  local screen = secondaryScreen()
  local id = screen and screen:getUUID() or nil
  if id == activeScreen then return end
  local hadScreen = activeScreen ~= nil
  if hadScreen then paper:stop() end
  knownWindows = {}
  activeScreen = id
  if screen then
    paper.window_filter:setScreens({ id })
    paper:start()
    syncWindows()
  elseif hadScreen then
    hs.timer.doAfter(2, recoverWindows)
  end
end

secondaryWindowSync = hs.timer.doEvery(1.5, syncWindows)

secondaryScreenWatcher = hs.screen.watcher.new(function()
  if secondaryUpdateTimer then secondaryUpdateTimer:stop() end
  secondaryUpdateTimer = hs.timer.doAfter(1, updateSecondary)
end):start()
updateSecondary()
