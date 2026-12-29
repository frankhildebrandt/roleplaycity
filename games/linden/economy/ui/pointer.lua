local Goods = require("games.linden.economy.goods")
local Grid = require("games.linden.economy.ui.grid")
local Menu = require("games.linden.economy.ui.menu")
local Panel = require("games.linden.ui.panel")
local Shop = require("games.linden.economy.ui.shop")
local icon = require("games.linden.economy.ui.icons")
local Pointer = {}

local function target(ui, l, r, x, y)
    if r.kind == "stock" then
        if Panel.hit(l.basket, x, y) then return l.basket, "In den Korb" end
        return
    end
    local dst = l:hit(x, y)
    if not dst or dst.kind == "offer" then return end
    if dst.kind == "quick" then
        if r.kind == "locker" or r.index == dst.index then return end
        if r.kind == "quick" then return dst, dst.id and "Tauschen" or "Verschieben" end
        return dst, "Taste " .. dst.slot .. " belegen"
    end
    if r.kind == "quick" then return end
    return Grid.target(ui, l, r, dst, x, y)
end

local function drop(ui, r, dst)
    if not dst or dst.invalid then return end
    if r.kind == "stock" then return Shop.add(ui, r.id) end
    if r.kind == "quick" then return ui:send(("swap %d %d"):format(r.slot, dst.slot)) end
    if dst.kind == "quick" then
        if dst.id ~= r.id then return ui:send(("bind %d %s"):format(dst.slot, r.id)) end
        return
    end
    ui:send(("drop %s %d %s %d"):format(r.kind, r.slot, dst.kind, dst.slot))
end

function Pointer.choose(ui, l, r)
    if l.market then return Shop.press(ui, r) end
    if r.kind == "offer" then
        if ui.here == "shop" then return ui:select(4) end
        return ui:open("guide", "shop")
    end
    Menu.open(ui, r, r.cx, r.cy)
end

function Pointer.press(ui, l, x, y)
    local r = l:hit(x, y)
    if not r then return end
    ui.page.row, ui.note = r.index, nil
    if input.clicked(1) then
        if r.kind == "line" then return Shop.remove(ui, r.id, true) end
        if r.kind == "stock" then return Shop.remove(ui, r.id) end
        if not l.market and r.kind ~= "offer" then Menu.open(ui, r, x, y) end
        return
    end
    if r.kind == "offer" or l.market and r.kind ~= "stock" then return Pointer.choose(ui, l, r) end
    if not r.id or r.owned then return end
    if input.mouse(0) then
        ui.drag = {source = r, x = x, y = y, w = l.w, h = l.h}
    elseif r.kind == "stock" then
        Shop.add(ui, r.id)
    end
end

-- A release after a resize, focus loss or cancellation must never use the new target.
function Pointer.drag(ui, l, x, y)
    local drag = ui.drag
    if input.clicked(1) or input.pressed(key.escape) or drag.w ~= l.w or drag.h ~= l.h then
        ui.drag = nil
        return
    end
    drag.moved = drag.moved or (x-drag.x)^2 + (y-drag.y)^2 >= 16
    if input.mouse(0) then return end
    local r = drag.source
    local dst = drag.moved and target(ui, l, r, x, y)
    ui.drag = nil
    if drag.moved then
        return drop(ui, r, dst)
    elseif r.kind == "stock" and Panel.hit(r, x, y) then
        Shop.add(ui, r.id)
    end
end

function Pointer.hover(ui, l)
    local x, y = input.position()
    local drag = ui.drag
    if drag and drag.moved then return drag.source, target(ui, l, drag.source, x, y) end
    local selected = l.cells[ui.page.row]
    if ui.menu or ui.request or ui.pending or ui.page.keyX == x and ui.page.keyY == y then return selected end
    return l:hit(x, y) or selected
end

function Pointer.draw(ui, l, action, target)
    local r, fonts = ui.drag.source, ui.editor.fonts
    local w, h = l.small and 178 or 219, l.small and 56 or 68
    local mx, my = input.position()
    local x = math.max(6, math.min(mx+14, l.w-w-6))
    local y = math.max(6, math.min(my+14, l.h-h-6))
    if my+h+14 > l.h-6 then y = math.max(6, my-h-16) end
    local color = target and target.invalid and 0xff977e or target and 0x98e7c9 or 0xffc288
    overlay.rect(x+2, y+5, w, h, 11, 0x6100080e)
    overlay.rect(x, y, w, h, 11, color)
    overlay.rect(x+1.5, y+1.5, w-3, h-3, 10, 0x10232b)
    icon(r.id, x+h*.46, y+h*.5, h*.71)
    local name = r.name or Goods[r.id].name
    if r.count > 1 then name = r.count .. " × " .. name end
    Panel.label(fonts.bold, name, x+h, y+h*.34, l.small and 14 or 17, 0xfff9ee, w-h-8)
    Panel.label(fonts.body, action or "Zum Abbrechen loslassen", x+h, y+h*.69, l.small and 13 or 16, color, w-h-8)
end

return Pointer
