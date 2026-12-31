-- The blocks of Klint from above, with Ravenmere Park and the Crosscut Expressway.
local Paint = require("games.linden.devices.scenes.paint")
local rect, line, circle = overlay.rect, overlay.line, overlay.circle

local function shore(y)
    return 46 + 18 * math.sin(y * 0.011) + 9 * math.sin(y * 0.031 + 1)
end

local function route(w, y)
    return w * 0.62 + 34 * math.sin(y * 0.009 + 0.4)
end

return function(ui)
    local w, h = ui.w, ui.h
    Paint.base(ui, 0x14243a)
    for row = 0, math.floor((h - 88) / 36) - 1 do
        local y = 44 + row * 36
        for column = 0, math.floor((w - 20) / 44) do
            local x = 10 + column * 44
            local width = math.min(38, w - 10 - x)
            local park = row >= 3 and row <= 5 and x > w * 0.28 and x < w * 0.55
            if x > shore(y) and width > 8 then
                rect(x, y, width, 30, 2, park and 0x285048 or (row * 3 + column * 5) % 7 < 2 and 0x343a5c or 0x2a3050)
            end
        end
    end
    for y = 36, h - 48, 12 do line(route(w, y), y, route(w, y + 12), y + 12, 4, 0xe0a552) end
    circle(route(w, h * 0.42), h * 0.42, 15, 0x50ffd08a)
    circle(route(w, h * 0.42), h * 0.42, 6, 0xffe3b4)
end
