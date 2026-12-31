-- The app of Tiefgang 12 on the tablet: the cars nearby, their fuel, damage and history, and the log of all changes.
local Reach = require("games.linden.garage.reach")
local Field = require("games.linden.devices.field")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Screen = {title = "Tiefgang 12", label = "Tiefgang", kind = "Werkstatt", icon = "tuning", color = 0x212134, ink = 0x52ead2,
                device = "tablet"}

local pages = {
    near = require("games.linden.devices.tuning.near"), car = require("games.linden.devices.tuning.car"),
    log = require("games.linden.devices.tuning.log"), entry = require("games.linden.devices.tuning.entry"),
}
local tabs = {"near", "log"}

-- What the pages work with. The stack of pages stays on the tablet when it is put away.
local function context(view, hud, time)
    local c = hud:sheet("tuning")
    c.pages, c.search = c.pages or {{name = "near"}}, c.search or Field.new(32)
    c.view, c.hud, c.time, c.garage = view, hud, time, view.inbox.garage
    c.store, c.prefix = c.garage, "garage"
    c.page = c.pages[#c.pages]
    if c.page.name == "log" and not c.garage.reads then c.pages, c.page = {{name = "near"}}, {name = "near"} end
    c.car = c.page.car and view.world.vehicles.list[c.page.car]
    return c
end

function Screen.available(view)
    return view.inbox ~= nil and view.inbox.garage ~= nil and view.inbox.garage.role ~= nil
end

function Screen.back(hud)
    local c = hud:sheet("tuning")
    return c.pages and Stack.back(c) and "tuning" or "home"
end

function Screen.field(hud, view)
    local c = context(view, hud)
    return c.page.name == "log" and c.search or nil
end

function Screen.draw(ui, view, hud, time)
    local c = context(view, hud, time)
    local top = 96
    if #c.pages == 1 and c.garage.reads then
        top = Widgets.tabs(ui, {"In der Nähe", "Protokoll"}, c.page.name == "log" and 2 or 1, top)
    end
    pages[c.page.name].draw(ui, {x = 26, y = top, w = ui.w - 52, h = ui.h - 36 - top}, c, Stack.fetch)
    Stack.toast(ui, c, "Erledigt und protokolliert.", Screen)
end

local presses = {}

function presses.tab(value, c)
    Stack.open(c, {name = tabs[tonumber(value)]})
end

function presses.car(value, c) Stack.go(c, {name = "car", car = tonumber(value)}) end

function presses.entry(value, c)
    for _, log in pairs(c.garage.answers) do
        for _, entry in ipairs(log.rows) do
            if entry.id == tonumber(value) then return Stack.go(c, {name = "entry", entry = entry}) end
        end
    end
end

-- A page of a log begins after the last entry of the page before it.
function presses.older(value, c) c.page.before, c.hud.scroll = tonumber(value), 0 end
function presses.newest(_, c) c.page.before, c.hud.scroll = nil, 0 end

function presses.build(_, c)
    if c.car and Reach.still(c.car) then c.hud:tune(c.car, c.view.inbox) end
end

function presses.fuel(value, c)
    if c.car then c.hud:send(("garage fuel %d %d"):format(c.car.id, tonumber(value))) end
end

function presses.repair(_, c)
    if c.car then c.hud:send("garage repair " .. c.car.id) end
end

function Screen.press(action, view, hud)
    local verb, value = action:match("^(%l+) ?(.*)$")
    if presses[verb] then presses[verb](value, context(view, hud)) end
end

function Screen.submit(view, hud)
    local c = context(view, hud)
    c.page.text, c.page.before, hud.scroll = c.search.value, nil, 0
end

return Screen
