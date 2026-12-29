local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Hotbar = require("games.linden.economy.ui.hotbar")
local Money = require("games.linden.economy.money")
local Space = require("games.linden.economy.space")
local label = require("games.linden.ui.panel").label
local icon = require("games.linden.economy.ui.icons")
local mint, paper, soft, amber = 0x98e7c9, 0xfff9ee, 0xb5cdd0, 0xffc288

local function caption(ui, l, group)
    local fonts, kind = ui.editor.fonts, group.kind
    local limit, bag = Bags[kind], ui.state[kind]
    local x, y = l.main.x, group.cy
    local w = group.x-x-2*l.gap
    local px = l.small and 14 or 19
    local step = math.min(px*1.52, group.height/4.2)
    label(fonts.bold, limit.name, x, y-step*1.46, px+1, paper, w)
    if not bag then
        label(fonts.body, "6 × 2 Felder", x, y-step*.23, px, soft, w)
        label(fonts.body, "Bis zu 6 kg", x, y+step*.79, px, soft, w)
        return
    end
    local grams, types = Bags.load(bag)
    local fields = Space.area(bag)
    local info = group.legacy and "Altbestand" or ("%d / %d Felder"):format(fields, 2*limit.columns)
    label(fonts.bold, info, x, y-step*.39, px, group.legacy and amber or mint, w)
    label(fonts.body, ("%d / %d Sorten"):format(types, limit.columns), x, y+step*.6, px-1, soft, w)
    label(fonts.body, ("%d / %d g"):format(grams, limit.grams), x, y+step*1.57, px-1, soft, w)
end

local function offer(fonts, l, r, selected)
    local size = math.min(r.h*.68, r.w*.32, 96)
    local x, space = r.x + size + 2*l.gap, r.w - size - 4*l.gap
    local px = l.small and 14 or 19
    overlay.rect(r.x, r.y, r.w, r.h, 10, selected and 0x30524f or 0x1a363d)
    icon("pack", r.x+size/2+l.gap, r.cy, size)
    label(fonts.bold, "Bei Korn & Koje", x, r.cy-px*.62, px, paper, space)
    label(fonts.bold, Money.format(Bags.pack.price), x, r.cy+px*.68, px, mint, space)
end

local function tile(fonts, l, r, selected, source)
    local w, h = r.w, r.h
    local radius = l.small and 6 or 10
    local edge = selected and 2 or 1
    local frame = selected and mint or r.id and 0x4e6971 or 0x2d4b52
    local fill = selected and 0x254a4c or r.id and 0x1e3942 or 0x122931
    overlay.rect(r.x, r.y, w, h, radius, frame)
    overlay.rect(r.x+edge, r.y+edge, w-2*edge, h-2*edge, radius-1, fill)
    if not r.id then
        overlay.line(r.cx-3, r.cy, r.cx+3, r.cy, 1.5, 0x46656c)
        overlay.line(r.cx, r.cy-3, r.cx, r.cy+3, 1.5, 0x46656c)
        return
    end
    local px = l.small and 12 or 16
    local name = w >= 74 and h >= 72
    local foot = name and (l.small and 17 or 24) or 0
    local good = Goods[r.id]
    local size = math.min(w*(good.h == 2 and 1.43 or .81), (h-foot)*.87, 136)
    if r.count > 1 then size = size*.8 end
    icon(r.id, r.cx, r.cy-foot*.45, size)
    if name then label(fonts.bold, good.name, r.cx, r.y+h-foot*.64, px, paper, w-10, "center") end
    if r.count > 1 then
        local x, y = r.x+w-px*.72, r.y+px*.68
        overlay.rect(x-px*.59, y-px*.55, px*1.18, px*1.11, 5, 0xf20c222a)
        label(fonts.bold, tostring(r.count), x, y, px, mint, px, "center")
    end
    if source then overlay.rect(r.x, r.y, w, h, radius, 0x9910232b) end
end

return function(ui, l, focus, target)
    local fonts, m = ui.editor.fonts, l.main
    local size = l.small and 14 or 19
    for _, group in ipairs(l.groups) do
        caption(ui, l, group)
        if not ui.state[group.kind] then offer(fonts, l, l.pack, l.pack == focus) end
        for _, r in ipairs(group.cells) do
            local source = ui.drag and ui.drag.moved and ui.drag.source.index == r.index
            tile(fonts, l, r, r == focus, source)
        end
    end
    if target and target.kind ~= "quick" then
        local x, y, w, h = target.x, target.y, target.w, target.h
        overlay.rect(x, y, w, h, 7, target.invalid and 0xff977e or mint)
        overlay.rect(x+2, y+2, w-4, h-4, 6, target.invalid and 0x723e37 or 0x26554e)
        icon(target.id, target.cx, target.cy, math.min(w*.8, h*.8))
    end
    label(fonts.bold, "Schnellleiste", m.x, l.quickY, size, paper, m.w*.4)
    label(fonts.body, "Artikel auf 1 bis 8 ziehen", m.x+m.w, l.quickY, size-1, soft, m.w*.58, "right")
    for _, r in ipairs(l.quick) do Hotbar.draw(fonts, r, r == focus or r == target) end
end
