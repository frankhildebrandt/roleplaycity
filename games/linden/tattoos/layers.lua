local Catalog = require("games.linden.tattoos.catalog")
local Gallery = require("games.linden.tattoos.gallery")
local UI = require("games.linden.ui.panel")
local label, rect, circle = UI.label, overlay.rect, overlay.circle
local dark, paper, soft, tile, border = 0x10232b, 0xfff9eb, 0xaac6c8, 0x1e363e, 0x395158
local Layers = {rows = 4}

-- The list shows the top layer first, as it lies on the skin.
local function first(studio)
    local count = #studio.stencils
    return math.max(0, math.min(count-Layers.rows, studio.scroll or 0))
end

local function area(x, y, w, h)
    return {x=x, y=y, w=w, h=h, cx=x+w/2, cy=y+h/2}
end

function Layers.layout(l, studio, row)
    local top = row(148, 36)
    l.balance = {area=top, bar=area(top.cx, top.y, top.w/2-10, top.h)}
    l.stencils = {}
    local count, offset = #studio.stencils, first(studio)
    for i = 1, math.min(Layers.rows, count) do
        local r = row(191+(i-1)*43, 39)
        local step = r.h*0.8
        local item = {area=r, index=count-offset-i+1, up=area(r.x+r.w-2*step, r.y, step, r.h), down=area(r.x+r.w-step, r.y, step, r.h)}
        item.bar = area(r.cx, r.y, item.up.x-r.cx-6, r.h)
        l.stencils[i] = item
    end
end

local function share(bar, x)
    return math.max(0, math.min(1, (x-bar.x)/bar.w))
end

local function strongest(studio)
    local value = 5
    for _, design in ipairs(studio.stencils) do value = math.max(value, design.strength) end
    return value
end

-- Continue a held bar or a held row until the button is released.
function Layers.hold(studio, l, x, y)
    local held = studio.held
    if not input.mouse(0) then studio.held = nil return end
    if held.kind == "strength" then
        local value = 5+5*math.floor(19*share(held.bar, x)+0.5)
        if studio:edit("strength", value, held.changed) then held.changed = true end
    elseif held.kind == "balance" then
        local value = 5+5*math.floor(19*share(held.bar, x)+0.5)
        if studio:balance(held.base, value-held.top, held.changed) then held.changed = true end
    else
        for _, item in ipairs(l.stencils) do
            if UI.hit(item.area, x, y) and item.index ~= studio.active then
                if studio:reorder(item.index, held.changed) then held.changed = true end
                return
            end
        end
    end
end

function Layers.control(studio, l, click, x, y)
    local wheel = input.wheel()
    if wheel ~= 0 and y > l.balance.area.y and y < l.colors[1].y then
        studio.scroll = math.max(0, math.min(#studio.stencils-Layers.rows, first(studio)+(wheel > 0 and -1 or 1)))
        return true
    end
    if not click then return end
    if UI.hit(l.balance.bar, x, y) then
        local base = {}
        for i, design in ipairs(studio.stencils) do base[i] = design.strength end
        studio.held = {kind="balance", bar=l.balance.bar, base=base, top=strongest(studio)}
        Layers.hold(studio, l, x, y)
        return true
    end
    for _, item in ipairs(l.stencils) do
        if UI.hit(item.area, x, y) then
            local design = studio.stencils[item.index]
            studio:select(item.index)
            if UI.hit(item.up, x, y) then
                studio:reorder(studio.active+1)
            elseif UI.hit(item.down, x, y) then
                studio:reorder(studio.active-1)
            elseif studio.design == design then
                studio.held = UI.hit(item.bar, x, y) and {kind="strength", bar=item.bar} or {kind="row"}
                Layers.hold(studio, l, x, y)
            end
            return true
        end
    end
end

local function gauge(fonts, bar, value, text, accent, on)
    local y = bar.y+bar.h*0.7
    label(fonts.bold, value.." %", bar.x+bar.w, bar.y+bar.h*0.32, text, on and dark or paper, bar.w, "right")
    rect(bar.x, y-1.5, bar.w, 3, 1.5, on and 0x40102329 or border)
    rect(bar.x, y-1.5, bar.w*(value-5)/95, 3, 1.5, on and dark or accent)
    circle(bar.x+bar.w*(value-5)/95, y, 5, on and dark or accent)
end

local function arrow(r, way, color)
    local s = r.h*0.13
    overlay.line(r.cx-s*1.4, r.cy+way*s, r.cx, r.cy-way*s, 2, color)
    overlay.line(r.cx+s*1.4, r.cy+way*s, r.cx, r.cy-way*s, 2, color)
end

function Layers.draw(studio, l, fonts, accent)
    local text, mx, my = l.small and 11 or 14, input.position()
    local top = l.balance
    rect(top.area.x, top.area.y, top.area.w, top.area.h, 7, tile)
    label(fonts.bold, "Stärke aller Schablonen", top.area.x+12, top.area.cy, text, paper, top.area.w/2-24)
    gauge(fonts, top.bar, strongest(studio), text-1, accent)
    for _, item in ipairs(l.stencils) do
        local design, r = studio.stencils[item.index], item.area
        local on = item.index == studio.active
        rect(r.x, r.y, r.w, r.h, 7, on and accent or UI.hit(r, mx, my) and border or tile)
        local size = r.h*0.86
        rect(r.x+r.h*0.62, r.y+r.h*0.07, size, size, 5, 0xe9e5d9)
        label(fonts.bold, tostring(item.index), r.x+r.h*0.31, r.cy, text, on and dark or soft, r.h*0.5, "center")
        Gallery.swatch(studio, design.motif, design.dye, r.x+r.h*0.62+1, r.y+r.h*0.07+1, size-2)
        local x = r.x+r.h*1.62
        local width = item.bar.x-x-8
        label(fonts.bold, Catalog.names[design.motif], x, r.cy-r.h*0.19, text, on and dark or paper, width)
        label(fonts.body, design.face and design.size.." mm" or "Noch nicht gesetzt", x, r.cy+r.h*0.2, text-1, on and dark or soft, width)
        gauge(fonts, item.bar, design.strength, text-1, accent, on)
        local count = #studio.stencils
        arrow(item.up, 1, item.index == count and border or on and dark or paper)
        arrow(item.down, -1, item.index == 1 and border or on and dark or paper)
    end
    Gallery.colors(studio, l)
    local hidden = #studio.stencils-Layers.rows
    if hidden > 0 then
        local track = Layers.rows*43*l.scale
        local h = track*Layers.rows/#studio.stencils
        rect(l.x+l.size+4, 191*l.scale+(track-h)*first(studio)/hidden, 3, h, 1.5, soft)
    end
end

return Layers
