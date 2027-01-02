local Carried = require("games.linden.economy.carried")
local Goods = require("games.linden.economy.goods")
local Grid = require("games.linden.economy.ui.grid")
local Items = require("games.linden.economy.ui.items")
local Layout = require("games.linden.economy.ui.layout")
local Luggage = require("games.linden.economy.luggage")
local Money = require("games.linden.economy.money")
local Needs = require("games.linden.economy.needs")
local Panel = require("games.linden.ui.panel")
local Pawn = require("games.linden.economy.pawn")
local Places = require("games.linden.economy.ui.places")
local Slots = require("games.linden.economy.slots")
local Weapons = require("games.linden.combat.weapons")
local icon = require("games.linden.economy.ui.icons")
local Menu = {}
local label = Panel.label

local function bind(ui, id, add)
    local free
    for i = 1, Slots.keys do
        if ui.state.quick[i] == id then
            return add("Taste " .. i .. " lösen", function() ui:send("bind " .. i .. " -") end)
        end
        if not free and not ui.state.quick[i] then free = i end
    end
    if free then add("Auf Taste " .. free .. " legen", function() ui:send("bind " .. free .. " " .. id) end) end
end

local function usage(good)
    if good.use then return good.use end
    if Weapons[good.id] then return "Ziehen oder wegstecken" end
    if good.kind == "Zigaretten" then return "1 Packung verbrauchen" end
    local use = good.food and "Essen" or (good.drink or good.kind == "Alkohol") and "Trinken" or "Konsumieren"
    return use .. " · 1 Stück"
end

-- Everywhere this thing could go: free places on the body and every container within reach.
local function destinations(ui, r)
    local e, list = ui.state, {}
    local function offer(name, to, slot)
        local status = Grid.try(ui, r, to, slot)
        if status == "moved" or status == "lifted" then list[#list+1] = {name = name, to = to, slot = slot} end
    end
    local function container(bag, name)
        if bag and bag.key ~= r.kind and bag.key ~= r.key then offer(name or Goods[bag.id].name, bag.key, 0) end
    end
    container(e.pocket, Luggage.pocket.name)
    for slot, place in ipairs(Luggage.places) do
        local thing = e.worn.slots[slot]
        if not thing and r.kind ~= "worn" then offer(Places.names[place], "worn", slot) end
        if thing and thing.slots then container(thing, Goods[thing.id].name .. " · " .. Places.names[place]) end
    end
    if r.kind == "worn" then
        for _, hand in ipairs({"left", "right", "back", "hip"}) do
            local slot = Luggage.places[hand]
            if not e.worn.slots[slot] then offer(Places.names[hand], "worn", slot) end
        end
    end
    if ui.here == "motel" then container(e.locker, Luggage.locker.name) end
    local good = e.ground and Goods[e.ground.id]
    container(e.ground, good and good.name .. " am Boden" or ui.shelf and ui.shelf.name)
    return list
end

local function request(r, place, one)
    if r.kind == "ground" then return ("lift %s %s %d"):format(r.key, place.to, place.slot) end
    return ("drop %s %d %s %d%s"):format(r.kind, r.slot, place.to, place.slot, one and " one" or "")
end

-- A second menu with the destinations replaces the first one.
local function repack(ui, r, one)
    local places = destinations(ui, r)
    if #places == 0 then ui.note = "Dafür ist gerade nirgends Platz." return end
    local choices = {}
    for i, place in ipairs(places) do
        choices[i] = {name = place.name, action = function() ui:send(request(r, place, one)) end}
    end
    ui.menu = {
        id = r.id, row = 1, x = ui.menuX, y = ui.menuY, choices = choices,
        caption = one and "1 Stück umpacken nach" or "Umpacken nach",
    }
end

local function stowed(ui, r, add)
    if r.key and not (Goods[r.id] or {}).sealed then add("Öffnen", function() ui:look(r) end) end
    if r.kind == "ground" then add("Aufheben", function() ui:send("lift " .. r.key .. " worn 0") end) end
    local own = r.kind ~= "ground" and not ui:foreign(r)
    local useful = own and not r.key and Needs.usable(Goods[r.id])
    if useful then
        add(usage(Goods[r.id]), function() Items.use(ui, r.kind, r.slot, r.id) end)
    end
    add("Umpacken ...", function() repack(ui, r) end)
    if r.count > 1 then add("1 Stück umpacken ...", function() repack(ui, r, true) end) end
    if r.key and r.kind ~= "ground" and ui:root(r) ~= "ground" then
        add("Auf den Boden legen", function() ui:send(("lay %s %d"):format(r.kind, r.slot)) end)
    end
    if own and Pawn.open(ui.here) and Pawn.price(r.id) > 0 then
        add("Verkaufen · " .. Money.format(Pawn.price(r.id)), function()
            ui:send(("pawn %s %d"):format(r.kind, r.slot))
        end)
    end
    if useful then bind(ui, r.id, add) end
end

-- A key uses the first article of its kind, wherever it is stowed.
local function shortcut(ui, r, add)
    local place = Carried.find(ui.state, r.id)
    if place and Needs.usable(Goods[r.id]) then add(usage(Goods[r.id]), function() Items.use(ui, place.bag.key, place.slot, r.id) end) end
    bind(ui, r.id, add)
end

function Menu.open(ui, r, x, y)
    if not r.id then return end
    local choices = {}
    local build = r.kind == "quick" and shortcut or stowed
    build(ui, r, function(name, action) choices[#choices+1] = {name = name, action = action} end)
    ui.menuX, ui.menuY = x, y
    ui.menu = {id = r.id, row = 1, x = x, y = y, choices = choices}
end

-- Keep the whole menu clickable at the cursor, even at the last slot of a small window.
function Menu.layout(ui, l)
    local menu, good = ui.menu, Goods[ui.menu.id]
    local step, head, width = l.small and 33 or 43, l.small and 56 or 72, l.small and 250 or 309
    local size = l.small and 14 or 17
    local lines = Items.lines(good, menu.caption or Items.describe(good), ui.editor.fonts.body, size, width-head-8, 4)
    local header = head + math.max(0, #lines-1) * (size+2)
    local height = #menu.choices * step + header + 6
    local x = math.max(6, math.min(menu.x, l.w-width-6))
    local y = math.max(6, math.min(menu.y, l.h-height-6))
    local box = Layout.box(x, y, width, height)
    box.rows, box.head, box.size, box.lines = {}, head, size, lines
    for i = 1, #menu.choices do
        box.rows[i] = Layout.box(x+6, y+header+(i-1)*step, width-12, step-2)
    end
    return box
end

function Menu.control(ui, l, x, y)
    local menu = ui.menu
    local function choose(i)
        ui.menu = nil
        return menu.choices[i].action()
    end
    if input.pressed(key.escape) or input.clicked(1) then ui.menu = nil return end
    if input.clicked(0) then
        for i, area in ipairs(Menu.layout(ui, l).rows) do
            if Panel.hit(area, x, y) then return choose(i) end
        end
        ui.menu = nil
        return
    end
    if input.pressed(key.up) or input.wheel() > 0 then menu.row = (menu.row-2) % #menu.choices + 1 end
    if input.pressed(key.down) or input.wheel() < 0 then menu.row = menu.row % #menu.choices + 1 end
    if input.pressed(key.enter) or input.pressed(key.space) then return choose(menu.row) end
end

function Menu.draw(ui, l)
    local m, fonts = ui.menu, ui.editor.fonts
    local box, good = Menu.layout(ui, l), Goods[m.id]
    local x, y, w, h = box.x, box.y, box.w, box.h
    local size, head = box.size+1, box.head
    overlay.rect(x+3, y+6, w, h, 12, 0x58050c12)
    overlay.rect(x, y, w, h, 12, 0x71b5a7)
    overlay.rect(x+1, y+1, w-2, h-2, 11, 0x10232b)
    icon(m.id, x+head/2, y+head/2, head*.73)
    label(fonts.bold, good.name, x+head, y+head*.34, size, 0xfff9ee, w-head-8)
    for i, line in ipairs(box.lines) do
        label(fonts.body, line, x+head, y+head*.68+(i-1)*(box.size+2), box.size, 0xb8c9cd, w-head-8)
    end
    for i, r in ipairs(box.rows) do
        local hover = Panel.row(r, i == m.row)
        label(fonts.bold, m.choices[i].name, r.x+12, r.cy, size, hover and 0x91e2c6 or 0xfff9ee, r.w-20)
    end
end

return Menu
