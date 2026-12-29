local Layout = require("games.linden.map.layout")
local Style = require("games.linden.map.style")
local Atlas = require("games.linden.island.atlas")
local Symbols = {}
local mint, gold, paper, ink = Style.mint, Style.gold, Style.paper, Style.ink

local function position(l, yaw, time)
    local x, y = l.px, l.py
    local dx, dy = -math.sin(yaw), -math.cos(yaw)
    overlay.circle(x, y, 14 + 2 * math.sin(time * 3), 0x6a8ce3c2)
    overlay.circle(x, y, 10, ink)
    overlay.triangle(x + dx * 8, y + dy * 8, x - dx * 5 + dy * 6, y - dy * 5 - dx * 6,
        x - dx * 5 - dy * 6, y - dy * 5 + dx * 6, mint)
end

local function label(font, l, pin, accent)
    if not pin then return end
    local item = pin.site or Layout.groups[pin.group][pin.index]
    local size = l.small and 14 or 16
    local w, h = font:width(item.name, size, 0) + 12, size + 7
    local side = pin.x > l.stage / 2 and 1 or -1
    for attempt = 1, 2 do
        local x = pin.x + side * (pin.radius + w / 2 + 6)
        if l:label(x, pin.y, w, h) then
            overlay.rect(x - w / 2, pin.y - h / 2, w, h, 5, accent or 0xc611232a)
            Style.center(font, item.name, x, pin.y, size, accent and ink or paper)
            return
        end
        side = -side
    end
end

-- Fuel pumps are landmarks. Keep the existing travel pins and their click targets free.
local function pumps(font, l, stations)
    for _, site in ipairs(stations or Atlas.stations) do
        local x, y = l:point(site)
        if y > 52 and l:label(x, y, 20, 20) then
            overlay.rect(x-10, y-10, 20, 20, 5, ink)
            overlay.rect(x-6, y-6, 8, 12, 1, gold)
            overlay.rect(x-5, y-5, 6, 4, 1, ink)
            overlay.rect(x-7, y+5, 10, 2, 0, gold)
            overlay.line(x+3, y-6, x+6, y-3, 2, mint)
            overlay.line(x+6, y-3, x+6, y+4, 2, mint)
            overlay.line(x+6, y+4, x+2, y+4, 2, mint)
            if l.zoom >= 3 then label(font, l, {site = site, x = x, y = y, radius = 10}) end
        end
    end
end

local function markers(map, l)
    local font, selected, hover = map.fonts.bold
    for _, pin in ipairs(l.pins) do
        local active = pin.group == map.group
        local accent = pin.group == 1 and paper or Style.accent(pin.group)
        if active and map.index == pin.index then selected, accent = pin, mint end
        if l.hoverGroup == pin.group and l.hover == pin.index then hover = pin end
        local x, y, r = pin.x, pin.y, pin.radius
        if x ~= pin.px or y ~= pin.py then overlay.line(x, y, pin.px, pin.py, 1.6, ink) end
        if pin == selected or pin == hover then overlay.circle(x, y, r + 6, 0x888ce3c2) end
        local corner = pin.group == 1 and r + 2 or 5
        overlay.rect(x - r - 2, y - r - 2, r * 2 + 4, r * 2 + 4, corner, ink)
        if active then
            Style.badge(font, pin.group, pin.index, x, y, r, accent, ink)
        else
            overlay.rect(x - r, y - r, r * 2, r * 2, corner, accent)
        end
    end
    label(font, l, selected, mint)
    if hover ~= selected then label(font, l, hover, paper) end
    if l.stage < 520 then return end
    for _, pin in ipairs(l.pins) do
        if pin.group == map.group and pin ~= selected and pin ~= hover then label(font, l, pin) end
    end
end

local function busIcon(x,y)
    overlay.rect(x-9,y-9,18,18,4,ink)
    overlay.rect(x-6,y-6,12,10,2,gold)
    overlay.rect(x-4,y-4,8,4,1,ink)
    for s=-1,1,2 do overlay.circle(x+4*s,y+5,1.5,gold) end
end

-- A transfer stop can share a corner with a map pin. Keep the route numbers beside it.
local offsets = {{0,0},{0,26},{0,-26},{26,0},{-26,0}}
local function rentals(font,l)
    local locations = require("games.linden.klint.rental.locations")
    for i=0,#locations.stations do
        local site = locations.stations[i] or locations.desk
        local x,y = l:point(site)
        if y>52 and y<l.bottom and x>0 and x<l.stage then
            for _,offset in ipairs(offsets) do
                local u,v = x+offset[1],y+offset[2]
                if l:label(u,v,22,22) then
                    overlay.rect(u-11,v-11,22,22,5,ink)
                    overlay.circle(u-4,v,4.6,gold)
                    overlay.circle(u-4,v,2.4,ink)
                    overlay.line(u,v,u+8,v,2.4,gold)
                    overlay.line(u+6,v,u+6,v+4,2.4,gold)
                    if l.zoom>=3 then
                        local name = i==0 and site.name or "Conway · "..site.name
                        label(font,l,{site={name=name},x=u,y=v,radius=11})
                    end
                    break
                end
            end
        end
    end
end

local function busStops(font,l)
    if l.zoom < 2 then return end
    for _,p in ipairs(require("games.linden.klint.transit.routes").points) do
        local x,y = l:point(p)
        if (not p.platform or p.platform==1) and y>52 and y<l.bottom and x>0 and x<l.stage then
            for _,offset in ipairs(offsets) do
                local u,v = x+offset[1],y+offset[2]
                if l:label(u,v,19,19) then
                    busIcon(u,v)
                    if l.zoom>=3 then
                        local lines = (p.platform or #p.lines==6) and "01 - 06" or "0"..table.concat(p.lines,"  0")
                        label(font,l,{site={name=lines},x=u,y=v,radius=10})
                    end
                    break
                end
            end
        end
    end
end

local function streetNames(font, l)
    if l.zoom < 2 then return end
    local function caption(name, color, x, y, slope)
        local width = font:width(name, 14, 0) + 10
        local offset = slope and width/4 or 0
        for side = -1, 1, 2 do
            local cx = x - side*(slope or 0)*offset
            local cy = y + side*(16+8*l.scale+offset)
            if l:label(cx, cy, width, 20) then
                overlay.rect(cx-width/2, cy-10, width, 20, 4, 0xe811232a)
                Style.center(font, name, cx, cy, 14, color)
                return
            end
        end
    end
    caption("Klint Beltway",0xffaf73,l:point({x=586,z=11688}))
    caption("Ironhook Spur",0xffaf73,l:point({x=24,z=12480}))
    for _, road in ipairs(Atlas.klint.expressways) do caption(road.name,0xffaf73,l:point(road)) end
    for _, bridge in ipairs(Atlas.klint.bridges) do caption(bridge.name, gold, l:point(bridge)) end
    for _, link in ipairs(Atlas.klint.links) do
        local x, y = l:point(link.a)
        local u, v = l:point(link.b)
        local slope = v ~= y and (u-x)/(v-y) or nil
        caption(link.name, gold, (x+u)/2, (y+v)/2, slope)
    end
    if l.zoom < 3 then return end
    for _, lane in ipairs(Atlas.klint.lanes) do
        local middle = lane.points[math.ceil(#lane.points/2)]
        caption(lane.name, paper, l:point(middle))
    end
end

local function guide(font, l)
    local size, height = l.small and 14 or 17, l.h - l.bottom
    local y = l.h - height / 2
    overlay.rect(0, l.h - height, l.stage, height, 0, ink)
    local width = math.min(l.stage, 510)
    local x = (l.stage - width) / 2 + width * 0.075
    overlay.triangle(x, y - 6, x - 5, y + 5, x + 5, y + 5, mint)
    font:draw("Du", x + 11, y - size / 2, size, paper, 0)
    x = x + width * 0.17
    overlay.line(x, y, x + 16, y, 3, gold)
    font:draw(l.klint and "Brücken" or "Nord-Süd", x + 22, y - size / 2, size, paper, 0)
    x = x + width * 0.33
    for i = 0, 2 do overlay.line(x + i * 7, y, x + i * 7 + 4, y, 2, Style.blue) end
    font:draw("Fähre", x + 22, y - size / 2, size, paper, 0)
    if l.klint and l.stage>=395 then
        x = x+width*0.244
        busIcon(x,y)
        font:draw("Bus · N",x+13,y-size/2,size,paper,0)
    end
    Style.center(font, "N", 24, 17, size, paper)
    overlay.triangle(24, 27, 18, 42, 30, 42, paper)
    local meters = l.scale > 5 and 5 or l.scale > 1 and 20 or l.scale > 0.5 and 50
        or l.scale > 0.25 and 100 or l.scale > 0.1 and 500 or 1000
    local length = meters * l.scale
    Style.center(font, Style.distance(meters), 46 + length / 2, 22, size, paper)
    overlay.rect(46, 34, length, 2, 0, paper)
    for _, s in ipairs({46, 46 + length}) do overlay.rect(s, 30, 2, 6, 0, paper) end
    local hint = l.zoom > 1 and "Rechtsklick · Zurück" or "Mausrad · Zoom"
    if l.stage > 520 then hint = "Pfeile · Auswahl     " .. hint end
    local w = font:width(hint, size, 0) + 20
    overlay.rect(l.stage - w - 12, 12, w, size + 12, 9, 0xce11232a)
    Style.center(font, hint, l.stage - w / 2 - 12, 18 + size / 2, size, Style.soft)
end

function Symbols.draw(map, layout, player, time)
    markers(map, layout)
    if layout.klint then
        rentals(map.fonts.bold,layout)
        pumps(map.fonts.bold,layout,require("games.linden.island.stations").klint)
        busStops(map.fonts.bold,layout)
        streetNames(map.fonts.bold, layout)
    else
        pumps(map.fonts.bold, layout)
    end
    position(layout, player.yaw, time)
    guide(map.fonts.bold, layout)
    if map.pin then
        local x, y = layout:point(map.pin)
        if x < 0 or x >= layout.stage or y < 0 or y >= layout.bottom then return end
        local color = 0xff7767
        overlay.triangle(x, y, x-10, y-15, x+10, y-15, color)
        overlay.circle(x, y-19, 12, color)
        overlay.circle(x, y-19, 5, 0xfffcf4)
        local name, font = map.pin.name, map.fonts.bold
        local w = font:width(name, 16, 0) + 24
        local cx = math.min(layout.stage-w/2-2, math.max(w/2+2, x))
        overlay.rect(cx-w/2, y-60, w, 26, 10, 0x7d302b)
        Style.center(font, name, cx, y-47, 16, 0xffffff)
    end
end

return Symbols
