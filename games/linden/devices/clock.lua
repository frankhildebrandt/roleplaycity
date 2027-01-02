-- Alarm clock in island time, timer and stopwatch in real time. All three keep running while the phone is put away.
local Widgets = require("games.linden.devices.widgets")
local Clock = {title = "Novak Time", kind = "Uhr", icon = "clock", color = 0xd9c38b, ink = 0x213a39}
local presets = {1, 3, 5, 10, 15, 30}

local function sheet(hud)
    local state = hud:sheet("clock")
    state.tab, state.minutes = state.tab or 1, state.minutes or 5
    return state
end

local function alert(hud, inbox, title, detail)
    inbox:notify(title, detail, "clock")
    hud:chime("wecker")
end

local function minute(stamp)
    return stamp and math.floor(stamp / 60) % 1440
end

-- The alarm rings when the island clock reaches its minute, once per day. A game master may turn the clock back. Then it
-- neither rings on the way nor a second time for the same minute.
function Clock.tick(hud, view)
    local state, now = sheet(hud), minute(view.stamp)
    if state.ends and clock.now() >= state.ends then
        state.ends = nil
        alert(hud, view.inbox, "Timer", ("%d Minuten sind um"):format(state.minutes))
    end
    if now ~= state.minute then
        local due, stamp = tonumber(hud.memory:get("alarm")), math.floor((view.stamp or 0) / 60)
        if state.minute and now == due and hud.memory:get("armed") == "1" and stamp > state.stamp and stamp ~= state.rung then
            state.rung = stamp
            alert(hud, view.inbox, "Wecker", ("Es ist %02d:%02d"):format(math.floor(due / 60), due % 60))
        end
        state.minute, state.stamp = now, stamp
    end
end

local function span(seconds)
    return ("%02d:%02d"):format(math.floor(seconds / 60), seconds % 60)
end

local function stepper(ui, id, label, value, x, y)
    Widgets.quiet(ui, "@" .. id .. " 1", "+", x - 38, y, 76, 36)
    ui:text(value, x, y + 70, 54, ui.theme.ink, 100, "center", "bold")
    Widgets.quiet(ui, "@" .. id .. " -1", "-", x - 38, y + 104, 76, 36)
    ui:text(label, x, y + 158, 15, ui.theme.soft, 90, "center")
end

local function alarm(ui, view, hud, top)
    local due, armed = tonumber(hud.memory:get("alarm")), hud.memory:get("armed") == "1"
    local x, w = Widgets.column(ui, 320)
    ui:text("Inselzeit " .. ui.time, ui.w / 2, top + 12, 16, ui.theme.soft, w, "center")
    stepper(ui, "hour", "Stunde", ("%02d"):format(math.floor(due / 60)), ui.w / 2 - 58, top + 34)
    stepper(ui, "minute", "Minute", ("%02d"):format(due % 60), ui.w / 2 + 58, top + 34)
    ui:button("@arm", armed and "Wecker ausschalten" or "Wecker stellen", x, top + 212, w, 44,
        armed and ui.theme.danger or nil)
end

local function timer(ui, state, top)
    local x, w = Widgets.column(ui, 320)
    local left = state.ends and math.max(0, math.ceil(state.ends - clock.now())) or state.minutes * 60
    ui:text(span(left), ui.w / 2, top + 58, 62, ui.theme.ink, w, "center", "bold")
    if state.ends then
        return ui:button("@stop", "Abbrechen", x, top + 212, w, 44, ui.theme.danger)
    end
    local width = (w - 16) / 3
    for i, minutes in ipairs(presets) do
        local chosen = minutes == state.minutes
        ui:button("@take " .. minutes, minutes .. " min", x + (i - 1) % 3 * (width + 8),
            top + 110 + math.floor((i - 1) / 3) * 46, width, 38,
            not chosen and ui.theme.quiet or nil, not chosen and ui.theme.ink or nil)
    end
    ui:button("@run", "Starten", x, top + 212, w, 44)
end

local function elapsed(state)
    return (state.spent or 0) + (state.since and clock.now() - state.since or 0)
end

local function stopwatch(ui, state, top)
    local x, w = Widgets.column(ui, 320)
    local time = elapsed(state)
    ui:text(span(math.floor(time)) .. (",%d"):format(math.floor(time * 10) % 10), ui.w / 2, top + 58, 58, ui.theme.ink, w,
        "center", "bold")
    ui:button("@toggle", state.since and "Anhalten" or time > 0 and "Weiter" or "Starten", x, top + 158, w, 44)
    if time > 0 and not state.since then Widgets.quiet(ui, "@clear", "Zurücksetzen", x, top + 212, w, 44) end
end

function Clock.draw(ui, view, hud)
    local state = sheet(hud)
    local top = Widgets.tabs(ui, {"Wecker", "Timer", "Stoppuhr"}, state.tab, 97)
    if state.tab == 1 then alarm(ui, view, hud, top)
    elseif state.tab == 2 then timer(ui, state, top)
    else stopwatch(ui, state, top) end
end

local actions = {}

function actions.tab(state, _, value) state.tab = value end
function actions.take(state, _, value) state.minutes = value end
function actions.run(state) state.ends = clock.now() + state.minutes * 60 end
function actions.stop(state) state.ends = nil end
function actions.clear(state) state.spent = nil end

function actions.toggle(state)
    state.spent, state.since = elapsed(state), not state.since and clock.now() or nil
end

function actions.hour(_, memory, value)
    memory:set("alarm", (memory:get("alarm") + value * 60) % 1440)
end

function actions.minute(_, memory, value)
    memory:set("alarm", (memory:get("alarm") + value * 5) % 1440)
end

function actions.arm(_, memory)
    memory:set("armed", memory:get("armed") == "1" and 0 or 1)
end

function Clock.press(action, _, hud)
    local verb, value = action:match("^(%a+) ?(%-?%d*)$")
    if actions[verb] then actions[verb](sheet(hud), hud.memory, tonumber(value)) end
end

return Clock
