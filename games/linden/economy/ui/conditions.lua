local Goods = require("games.linden.economy.goods")
local label = require("games.linden.ui.panel").label
local circle, line, arc = overlay.circle, overlay.line, overlay.arc
local amber, red, mint = 0xffcd86, 0xff9285, 0x98e7cf

local function fork(c)
    for x = -7, -1, 3 do line(x, -8, x, -2, 1.65, c) end
    arc(-4, -2, 3.8, 1.8, 0, 180, c)
    line(-4, 0, -4, 8, 2, c)
    line(6, -8, 6, 8, 2, c)
    overlay.triangle(6, -8, 2, 2, 6, 2, c)
end

local function drop(c)
    overlay.triangle(0, -9, -5.2, 0, 5.2, 0, c)
    circle(0, 2, 5.7, c)
    arc(0, 2, 4, 1.5, 105, 175, 0x283b3c)
end

local function glass(c)
    line(-7, -7, 7, -7, 1.8, c)
    line(-7, -7, 0, 1, 1.8, c)
    line(7, -7, 0, 1, 1.8, c)
    line(0, 0, 0, 8, 1.8, c)
    line(-5, 8, 5, 8, 1.8, c)
    line(-4, -4, 4, -4, 1.8, c)
end

local function haze(c)
    for i = 0, 2 do
        local y = i*5-5
        line(-8, y+1, -3, y-1, 1.8, c)
        line(-3, y-1, 3, y+1, 1.8, c)
        line(3, y+1, 8, y-1, 1.8, c)
    end
end

-- Keep the top right free of permanent gauges. The phone and vehicle use the bottom edge.
return function(inbox, fonts)
    local c = inbox and not inbox.paused and inbox.conditions
    if not c then return end
    local w, h = window.size()
    local small = w < 850 or h < 570
    local size, pad, row = small and 14 or 17, small and 10 or 21, small and 29 or 36
    local right, y = w - pad, pad + row/2
    local edge = w
    local function badge(icon, title, tint, time)
        local width = math.ceil(fonts.bold:width(title, size, 0)) + 47 + (time and size*3.2 or 0)
        local x = right - width
        edge = math.min(edge, x)
        overlay.rect(x, y-row/2, width, row, row/2, 0xeb11232a)
        overlay.push(x+18, y, size/17)
        icon(tint)
        overlay.pop()
        label(fonts.bold, title, x+33, y, size, tint, width-43)
        if time then label(fonts.body, time, right-12, y, size-1, 0xfff9ee, size*3, "right") end
        y = y + row + 5
    end
    if c.hunger then badge(fork, c.hunger == 2 and "Starker Hunger" or "Hunger", c.hunger == 2 and red or amber) end
    if c.thirst then badge(drop, c.thirst == 2 and "Starker Durst" or "Durst", c.thirst == 2 and red or amber) end
    local good = Goods[c.effect]
    if good then
        local seconds = c.frozen or math.ceil(c.expires - clock.now())
        if seconds <= 0 then return edge end
        local drink = good.kind == "Alkohol"
        local time = ("%d:%02d"):format(math.floor(seconds / 60), seconds % 60)
        badge(drink and glass or haze, drink and "Betrunken" or good.name, mint, time)
    end
    return edge
end
