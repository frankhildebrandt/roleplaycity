local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Hotbar = require("games.linden.economy.ui.hotbar")
local Items = require("games.linden.economy.ui.items")
local Places = require("games.linden.economy.ui.places")
local label = require("games.linden.ui.panel").label
local icon = require("games.linden.economy.ui.icons")
local mint, paper, soft, amber = 0x98e7c9, 0xfff9ee, 0xb5cdd0, 0xffc288

local function caption(ui, l, group)
    local fonts, size = ui.editor.fonts, l.small and 14 or 19
    local full = Bags.load(group.bag) > .9 * group.kind.load
    label(fonts.bold, group.kind.name, group.captionX, group.captionY, size, paper, group.width*.4)
    label(fonts.body, Items.capacity(group.bag), group.captionX+group.width, group.captionY, size-1,
        full and amber or soft, group.width*.58, "right")
end

local function empty(r, selected)
    overlay.rect(r.x, r.y, r.w, r.h, 4, selected and mint or 0x274249)
    overlay.rect(r.x+1, r.y+1, r.w-2, r.h-2, 3, selected and 0x254a4c or 0x122931)
end

local function units(fonts, r, size)
    local px = math.min(size, r.h*.42)
    local x, y = r.x+r.w-px*.78, r.y+r.h-px*.66
    overlay.rect(x-px*.59, y-px*.55, px*1.18, px*1.11, 4, 0xf20c222a)
    label(fonts.bold, tostring(r.count), x, y, px, mint, px, "center")
end

-- A bag shows its open flap in the corner once something is inside.
local function content(r)
    local size = math.min(9, r.w*.2)
    overlay.triangle(r.x+r.w-size-2, r.y+2, r.x+r.w-2, r.y+size+2, r.x+r.w-2, r.y+2, amber)
end

local function tile(fonts, l, r, selected, source)
    if not r.id then return empty(r, selected) end
    local w, h, edge = r.w, r.h, selected and 2 or 1
    local good = Goods[r.id]
    overlay.rect(r.x, r.y, w, h, 6, selected and mint or good.rank and 0x7d9a8c or 0x4e6971)
    overlay.rect(r.x+edge, r.y+edge, w-2*edge, h-2*edge, 5, selected and 0x254a4c or 0x1e3942)
    local px = l.small and 12 or 15
    local name = w >= 84 and h >= 64
    local foot = name and px*1.4 or 0
    icon(r.id, r.cx, r.cy-foot*.45, math.min(w*(good.h > good.w and 1.2 or .86), (h-foot)*.9, 136))
    if name then label(fonts.bold, good.name, r.cx, r.y+h-foot*.62, px, paper, w-10, "center") end
    if r.count > 1 then units(fonts, r, px) end
    if r.key and next(r.thing.slots) then content(r) end
    if source then overlay.rect(r.x, r.y, w, h, 6, 0x9910232b) end
end

return function(ui, l, focus, target)
    local fonts, m = ui.editor.fonts, l.main
    local size = l.small and 13 or 19
    caption(ui, l, l.group)
    for _, r in ipairs(l.group.cells) do tile(fonts, l, r, r == focus, Hotbar.source(ui, r)) end
    Places.draw(ui, l, focus, target and (target.row == true and l.places[target.key] or target.row))
    if target and not target.row and target.kind ~= "quick" then
        local x, y, w, h = target.x, target.y, target.w, target.h
        overlay.rect(x, y, w, h, 6, target.invalid and 0xff977e or mint)
        overlay.rect(x+2, y+2, w-4, h-4, 5, target.invalid and 0x723e37 or 0x26554e)
        icon(target.id, target.cx, target.cy, math.min(w, h)*.84)
    end
    label(fonts.bold, "Schnellleiste", m.x, l.quickY, size, paper, m.w*.4)
    label(fonts.body, "Artikel auf 1 bis 8 ziehen", m.x+m.w, l.quickY, size-1, soft, m.w*.58, "right")
    for _, r in ipairs(l.quick) do Hotbar.draw(fonts, r, r == focus or r == target) end
end
