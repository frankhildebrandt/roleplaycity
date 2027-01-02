-- Clicks, drags and the small menu in the window of a trade.
local Goods = require("games.linden.economy.goods")
local Panel = require("games.linden.ui.panel")
local units = require("games.linden.economy.ui.units")
-- Seconds until the next click counts, so a double click lays a thing down once and takes only one row back.
local Pointer = {rest = 0.3}

local function put(ui, r, count)
    ui:ask(("put %s %d %d"):format(r.kind, r.slot, count or 0))
end

local function drop(ui, r)
    ui:ask(("drop %s %d"):format(r.key, r.slot))
end

local function opens(r)
    return r.key and not (Goods[r.id] or {}).sealed
end

-- What a stack or a bag can do. Somebody who has changed their mind about the count chooses again.
local function menu(ui, r, x, y)
    local choices
    if r.count > 1 then
        choices = units(r.count, function(count) put(ui, r, count) end)
    else
        choices = {{name = "Auf den Tisch legen", action = function() put(ui, r) end}}
    end
    if opens(r) then table.insert(choices, 1, {name = "Öffnen", action = function() ui:look(r) end}) end
    if r.laid then
        choices[#choices + 1] = {name = "Vom Tisch nehmen", action = function() drop(ui, {key = r.kind, slot = r.slot}) end}
    end
    local caption = r.count > 1 and "Wie viel bietest du an?" or nil
    ui.menu = {id = r.id, row = 1, x = x, y = y, choices = choices, caption = caption}
end

local actions = {}

function actions.confirm(ui, r)
    if r.off then return end
    ui:ask(ui.trade.mine.ready and "revoke" or "confirm " .. ui.trade.stamp)
end

function actions.abort(ui) ui:ask("close") end
function actions.cash(ui) ui.amount = "" end
function actions.mine(ui, r) drop(ui, r) end
function actions.theirs() end

-- One click lays a thing on the table with all its units and opens a bag.
local function click(ui, r)
    if ui.trade.acted and clock.now() - ui.trade.acted < Pointer.rest then return end
    ui.trade.acted = clock.now()
    if actions[r.kind] then return actions[r.kind](ui, r) end
    if opens(r) then return ui:look(r) end
    if not r.id then return end
    if r.laid then ui.note = "Das liegt schon auf dem Tisch." return end
    put(ui, r)
end

function Pointer.choose(ui, r)
    ui.note = nil
    if r.id and not actions[r.kind] and (opens(r) or r.count > 1) then return menu(ui, r, r.cx, r.cy) end
    click(ui, r)
end

function Pointer.press(ui, l, x, y)
    local r = l:hit(x, y)
    if not r then return end
    ui.page.row, ui.note = r.index, nil
    if input.clicked(1) then
        if r.id and not actions[r.kind] then menu(ui, r, x, y) end
    elseif r.id and r.kind ~= "theirs" and input.mouse(0) then
        ui.drag = {source = r, x = x, y = y, w = l.w, h = l.h}
    else
        click(ui, r)
    end
end

-- Whether a release here would lay the thing down or take it back.
function Pointer.target(ui, l, x, y)
    local inside = Panel.hit(l.mine, x, y) or Panel.hit(l.cash, x, y)
    if ui.drag.source.kind == "mine" then return not inside and "Zurücknehmen" end
    return inside and "Auf den Tisch legen"
end

-- A release after a resize or a cancellation must never use the new target.
function Pointer.drag(ui, l, x, y)
    local drag = ui.drag
    if input.clicked(1) or input.pressed(key.escape) or drag.w ~= l.w or drag.h ~= l.h then
        ui.drag = nil
        return
    end
    drag.moved = drag.moved or (x - drag.x)^2 + (y - drag.y)^2 >= 16
    if input.mouse(0) then return end
    local there = Pointer.target(ui, l, x, y)
    ui.drag = nil
    if not drag.moved then return click(ui, drag.source) end
    if not there then return end
    if drag.source.kind == "mine" then drop(ui, drag.source) else put(ui, drag.source) end
end

-- The thing below the cursor, or the one the keys have chosen.
function Pointer.hover(ui, l)
    local x, y = input.position()
    local selected = l.cells[math.min(ui.page.row, #l.cells)]
    if ui.drag or ui.menu or ui.page.keyX == x and ui.page.keyY == y then return selected end
    return l:hit(x, y) or selected
end

return Pointer
