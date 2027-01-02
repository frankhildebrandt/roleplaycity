local Carried = require("games.linden.economy.carried")
local Goods = require("games.linden.economy.goods")
local Hotbar = require("games.linden.economy.ui.hotbar")
local Layout = require("games.linden.economy.ui.layout")
local Luggage = require("games.linden.economy.luggage")
local Panel = require("games.linden.ui.panel")
local icon = require("games.linden.economy.ui.icons")
-- The list next to the grid: everything that holds something. A row opens its bag, takes what is dropped on it and can
-- be dragged itself as long as it is not part of the body or the building.
local Places = {names = {back = "Rücken", hip = "Hüfte", left = "Linke Hand", right = "Rechte Hand"}}
local label = Panel.label
local mint, paper, soft = 0x98e7c9, 0xfff9ee, 0xb5cdd0
-- The closest bags on the ground. The rest is one step away.
local nearby = 4

local function worn(state, slot)
    local thing = state.worn.slots[slot]
    local place = Places.names[Luggage.places[slot]]
    return {kind = "worn", slot = slot, thing = thing, id = thing and thing.id, key = thing and thing.key,
        count = thing and (thing.count or 1), name = thing and Goods[thing.id].name or place, place = thing and place}
end

-- The bags between a row and the container that stands open, one step to the right each.
local function nested(state, rows, row)
    local chain, key = {}, state.open
    local function within(bag)
        for slot, thing in pairs(bag.slots) do
            if thing.slots and (thing.key == key or within(thing)) then
                table.insert(chain, 1, {kind = bag.key, slot = slot, thing = thing, id = thing.id, key = thing.key,
                    count = 1, name = Goods[thing.id].name})
                return true
            end
        end
    end
    local bag = Carried.container(state.e, row.key)
    if not bag or not within(bag) then return end
    for depth, inner in ipairs(chain) do
        inner.depth, rows[#rows+1] = depth, inner
    end
end

local function collect(ui)
    local e, rows = ui.state, {}
    local function add(row)
        rows[#rows+1] = row
        if row.key and row.key ~= ui.container then nested({e = e, open = ui.container}, rows, row) end
    end
    add({kind = "place", key = "pocket", name = Luggage.pocket.name})
    for slot = 1, #Luggage.places do add(worn(e, slot)) end
    if ui.here == "motel" and e.locker then add({kind = "place", key = "locker", name = Luggage.locker.name}) end
    local open = e.ground and e.ground.id == "cupboard" and ui.shelf
    for _, store in ipairs(ui.stores or {}) do
        add({kind = "ground", key = open and open.id == store.id and e.ground.key or store.key, name = store.name})
    end
    add({kind = "floor", name = "Boden"})
    for i = 1, math.min(nearby, #ui.near) do
        local spot = ui.near[i].spot
        add({kind = "ground", key = ui.near[i].key, id = spot.id, count = 1, name = Goods[spot.id].name, depth = 1})
    end
    return rows
end

function Places.layout(ui, l, width, height)
    local m, rows = l.main, collect(ui)
    local gap = l.small and 3 or 6
    local step = math.min(l.small and 34 or 50, (height+gap) / #rows)
    l.places = {}
    for i, row in ipairs(rows) do
        local shift = (row.depth or 0) * (l.small and 9 or 14)
        local r = Layout.box(m.x+shift, m.y+(i-1)*step, width-shift, step-gap)
        for key, value in pairs(row) do r[key] = value end
        r.row = true
        l.places[row.kind == "worn" and Luggage.places[row.slot] or row.key or row.kind] = l:add(r)
    end
end

-- Only what somebody carries, as tiles in lines of three above the grid. Returns the height of the lines.
function Places.tray(ui, l, x, y, width)
    local rows = {}
    for _, row in ipairs(collect(ui)) do
        if row.kind == "place" and row.key == "pocket" or row.id and row.kind ~= "ground" then rows[#rows+1] = row end
    end
    local gap, height = l.small and 3 or 6, l.small and 24 or 40
    local step = (width+gap) / 3
    for i, row in ipairs(rows) do
        local r = Layout.box(x+(i-1)%3*step, y+math.floor((i-1)/3)*(height+gap), step-gap, height)
        for key, value in pairs(row) do r[key] = value end
        r.row, r.place = true, nil
        l:add(r)
    end
    return math.ceil(#rows/3) * (height+gap)
end

local function draw(ui, l, r, focus, source)
    local fonts, size = ui.editor.fonts, math.min(l.small and 14 or 17, r.h*.72)
    local open = r.key and r.key == ui.container
    overlay.rect(r.x, r.y, r.w, r.h, 7, focus and mint or open and 0x5f9c8c or 0x2d4b52)
    overlay.rect(r.x+1, r.y+1, r.w-2, r.h-2, 6, focus and 0x254a4c or open and 0x23484a or r.id and 0x1e3942 or 0x122931)
    local x, right = r.x+8, r.x+r.w-8
    if r.id then
        icon(r.id, r.x+r.h*.55, r.cy, r.h*.82)
        x = r.x+r.h*1.1
    end
    local filled = r.id or r.key
    local name = r.count and r.count > 1 and r.count .. " × " .. r.name or r.name
    if r.place and r.w > 150 then
        label(fonts.body, r.place, right, r.cy, size-2, soft, (right-x)*.42, "right")
        right = right-(right-x)*.44
    end
    label(fonts.bold, name, x, r.cy, size, open and mint or filled and paper or soft, right-x)
    if source then overlay.rect(r.x, r.y, r.w, r.h, 7, 0x9910232b) end
    if r.laid then overlay.rect(r.x+8, r.y+r.h-3, r.w-16, 3, 1, mint) end
end

function Places.draw(ui, l, focus, target)
    for _, r in ipairs(l.cells) do
        if r.row then draw(ui, l, r, r == focus or r == target, Hotbar.source(ui, r)) end
    end
end

return Places
