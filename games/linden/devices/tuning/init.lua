-- The app of Tiefgang 12 on the tablet: the cars nearby, their fuel, damage and history, and the log of all changes.
local Reach = require("games.linden.garage.reach")
local Field = require("games.linden.devices.field")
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
    c.page = c.pages[#c.pages]
    if c.page.name == "log" and not c.garage.reads then c.pages, c.page = {{name = "near"}}, {name = "near"} end
    c.car = c.page.car and view.world.vehicles.list[c.page.car]
    return c
end

local function go(c, page)
    c.hud.scroll = 0
    c.pages[#c.pages + 1] = page
end

-- Fetch a log once and keep it until a change makes it old. An answer that got lost is asked for again.
local function fetch(c, place)
    local logs, since = c.garage.logs, clock.now() - (c.askedAt or -9)
    if logs[place] or since < 0.5 or c.asked == place and c.known == logs and since < 3 then return logs[place] end
    c.asked, c.known, c.askedAt = place, logs, clock.now()
    c.hud:send("garage " .. place)
end

local function toast(ui, c)
    local reply = c.garage.reply
    if not reply or clock.now() - reply.at > 4 then return end
    local text = reply.reason or "Erledigt und protokolliert."
    local w = math.min(ui.w - 270, ui.fonts.bold:width(text, 16, 0) + 32)
    overlay.rect(ui.w - 64 - w, 40, w, 34, 11, Screen.color)
    ui:text(text, ui.w - 64 - w / 2, 57, 16, reply.reason and 0xff9aae or Screen.ink, w - 20, "center", "bold")
end

function Screen.available(view)
    return view.inbox ~= nil and view.inbox.garage ~= nil and view.inbox.garage.role ~= nil
end

function Screen.back(hud)
    local c = hud:sheet("tuning")
    if not c.pages or #c.pages < 2 then return "home" end
    table.remove(c.pages)
    hud.scroll = 0
    return "tuning"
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
    pages[c.page.name].draw(ui, {x = 26, y = top, w = ui.w - 52, h = ui.h - 36 - top}, c, fetch)
    toast(ui, c)
end

local presses = {}

function presses.tab(value, c)
    c.pages, c.hud.scroll = {{name = tabs[tonumber(value)]}}, 0
end

function presses.car(value, c) go(c, {name = "car", car = tonumber(value)}) end

function presses.entry(value, c)
    for _, log in pairs(c.garage.logs) do
        for _, entry in ipairs(log.rows) do
            if entry.id == tonumber(value) then return go(c, {name = "entry", entry = entry}) end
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
