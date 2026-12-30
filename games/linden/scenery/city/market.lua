local Wares = require("games.linden.scenery.city.wares")
local Market = {colors = {fruit = 0xb34333, flowers = 0x247468, bread = 0xcd8a31}}
local dark, wood, cream = 0x684735, 0xa5663b, 0xf8e5be

-- Only the counters and the shelving obstruct movement. Players can enter from either end.
function Market.colliders(solid, x, z)
    solid(x, z + 0.79, 4.25, 0.86, 1.2)
    solid(x, z - 1.01, 4.25, 0.4, 1.16)
end

local function awning(g, x, z, detail, color)
    local count = detail == 2 and 5 or 13
    local width = 4.85 / count
    for i = 1, count do
        local u = x + (i - (count + 1) / 2) * width
        local tint = i % 2 == 0 and cream or color
        for s = -1, 1, 2 do
            g:box(u, 2.84, z + s * 0.765, width, 0.066, 1.64, tint, 0, s * 0.35)
        end
        if detail <= 1 then
            local first = g:vertexCount()
            g:box(u, 2.454, z + 1.515, width, 0.254, 0.06, tint)
            if detail == 0 then
                g:oval(u, 2.33, z + 1.51, width * 0.504, 0.126, 0.039, 6, tint)
            end
            g:hem(first, 2.581, 0)
        end
    end
    if detail == 2 then return end
    g:box(x, 3.13, z, 4.91, 0.08, 0.12, dark)
    for s = -1, 1, 2 do
        g:box(x, 2.62, z + s * 1.02, 4.36, 0.14, 0.14, dark)
        for t = -1, 1, 2 do
            g:box(x + t * 2.04, 2.795, z + s * 0.59, 0.12, 0.105, 1.3, wood, 0, s * 0.35)
        end
    end
end

function Market.draw(g, x, z, detail, item)
    local color = Market.colors[item.kind]
    awning(g, x, z, detail, color)
    g:box(x, 0.43, z + 0.79, 4.18, 0.86, 0.77, wood)
    g:box(x, 0.89, z + 0.79, 4.32, 0.108, 0.91, 0xc48e57)
    g:box(x, 0.53, z - 1.01, 4.19, 1.06, 0.4, dark)
    for s = -1, 1, 2 do
        for t = -1, 1, 2 do
            g:box(x + s * 2.04, 1.36, z + t * 1.02, 0.134, 2.72, 0.134, dark)
        end
    end
    if detail == 2 then return end
    g:box(x, 0.49, z + 1.191, 3.94, 0.675, 0.048, color)
    g:box(x, 0.239, z + 1.222, 3.94, 0.043, 0.027, cream)
    g:box(x, 1.076, z - 1.01, 4.29, 0.096, 0.48, wood)
    for i = 1, 4 do
        local u = x + (i - 2.5) * 0.967
        Wares[item.kind](g, u, z + 0.79, detail, i)
        g:box(u, 1.29, z - 1.01, 0.82, 0.34, 0.42, 0xbc8550)
        if detail == 0 then
            g:box(u, 1.34, z - 1.01, 0.78, 0.051, 0.429, dark)
            g:box(u, 1.232, z - 1.01, 0.78, 0.051, 0.429, dark)
        end
    end
    if detail ~= 0 then return end
    for s = -1, 1, 2 do
        g:box(x + s * 1.77, 2.34, z + 1.02, 0.094, 0.78, 0.11, dark, s * 0.75)
        g:box(x + s * 1.34, 2.44, z + 1.02, 0.026, 0.34, 0.034, dark)
        g:oval(x + s * 1.34, 2.241, z + 1.02, 0.092, 0.126, 0.092, 6, 0x01ffdda1)
    end
end

return Market
