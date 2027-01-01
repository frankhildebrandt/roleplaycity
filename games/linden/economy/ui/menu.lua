local Goods = require("games.linden.economy.goods")
local Items = require("games.linden.economy.ui.items")
local Layout = require("games.linden.economy.ui.layout")
local Money = require("games.linden.economy.money")
local Panel = require("games.linden.ui.panel")
local Pawn = require("games.linden.economy.pawn")
local Slots = require("games.linden.economy.slots")
local Weapons = require("games.linden.combat.weapons")
local icon = require("games.linden.economy.ui.icons")
local Menu = {}
local label = Panel.label
local move = {pocket = "1 Stück in die Hosentaschen", pack = "1 Stück in den Rucksack", locker = "1 Stück einlagern"}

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
    if Weapons[good.id] then return "In die Hand nehmen oder wegstecken" end
    if good.care then return good.care.verb .. " · 1 Stück" end
    if good.kind == "Zigaretten" then return "1 Packung verbrauchen" end
    local use = good.food and "Essen" or (good.drink or good.kind == "Alkohol") and "Trinken" or "Konsumieren"
    return use .. " · 1 Stück"
end

local function actions(ui, r, add)
    local id, kind = r.id, r.kind
    if kind == "quick" then kind = ui.state.pocket[id] and "pocket" or "pack" end
    if kind ~= "locker" and r.count > 0 then
        add(usage(Goods[id]), function() Items.use(ui, kind, id, r.kind ~= "quick" and r.slot) end)
    end
    if r.kind ~= "quick" then
        if kind ~= "locker" and Pawn.open(ui.here) then
            add("Verkaufen · " .. Money.format(Pawn.price(id)), function()
                ui:send("pawn " .. kind .. " " .. id .. " " .. r.slot)
            end)
        end
        for _, target in ipairs({"pocket", "pack", "locker"}) do
            if target ~= kind and ui.state[target] and (target ~= "locker" or ui.here == "motel") then
                add(move[target], function()
                    ui:send("move " .. kind .. " " .. target .. " " .. id .. " " .. r.slot)
                end)
            end
        end
    end
    if kind ~= "locker" then bind(ui, id, add) end
end

function Menu.open(ui, r, x, y)
    if not r.id then return end
    local choices = {}
    actions(ui, r, function(name, action) choices[#choices+1] = {name = name, action = action} end)
    ui.menu = {id = r.id, row = 1, x = x, y = y, choices = choices}
end

-- Keep the whole menu clickable at the cursor, even at the last slot of a small window.
function Menu.layout(menu, l)
    local step, header, width = l.small and 33 or 43, l.small and 56 or 72, l.small and 250 or 309
    local height = #menu.choices * step + header + 6
    local x = math.max(6, math.min(menu.x, l.w-width-6))
    local y = math.max(6, math.min(menu.y, l.h-height-6))
    local box = Layout.box(x, y, width, height)
    box.rows, box.header = {}, header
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
        for i, area in ipairs(Menu.layout(menu, l).rows) do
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
    local box, good = Menu.layout(m, l), Goods[m.id]
    local x, y, w, h = box.x, box.y, box.w, box.h
    local size, head = l.small and 15 or 18, box.header
    overlay.rect(x+3, y+6, w, h, 12, 0x58050c12)
    overlay.rect(x, y, w, h, 12, 0x71b5a7)
    overlay.rect(x+1, y+1, w-2, h-2, 11, 0x10232b)
    icon(m.id, x+head/2, y+head/2, head*.73)
    label(fonts.bold, good.name, x+head, y+head*.34, size, 0xfff9ee, w-head-8)
    label(fonts.body, Items.describe(good), x+head, y+head*.68, size-1, 0xb8c9cd, w-head-8)
    for i, r in ipairs(box.rows) do
        local hover = Panel.row(r, i == m.row)
        label(fonts.bold, m.choices[i].name, r.x+12, r.cy, size, hover and 0x91e2c6 or 0xfff9ee, r.w-20)
    end
end

return Menu
