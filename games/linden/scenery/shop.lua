local Materials = require("games.linden.scenery.materials")
local Props = require("games.linden.scenery.props")
local interior = require("games.linden.scenery.interior")
local wear = require("games.linden.scenery.shop_wear")
local cream, frame, trim = 0xffedcd, 0x273c3e, 0xe9c999
local colors = {0x9a5245, 0x176058, 0x365374}
local opening = 12.8 - 2 * 0.24

-- Share the exact edge between stripes and stop at the neighbouring storefront.
local function awning(g, x, accent)
    local stripe = 5.4 / 11
    for i = 1, 11 do
        local px = x + (i - 6) * stripe
        local color = i % 2 == 0 and cream or accent
        g:box(px, 2.998, 0.995, stripe, 0.066, 1.77, color, 0, 0.243)
        local first = g:vertexCount()
        g:box(px, 2.671, 1.84, stripe, 0.24, 0.07, color)
        g:hem(first, 2.791, 0)
    end
    for _, sign in ipairs({-1, 1}) do
        local dx = x + sign * 2.61
        g:tube(dx, 2.31, 0.24, dx, 2.76, 1.81, 0.034, 0.034, 6, frame)
    end
end

local function display(g, x, accent)
    local post, width = 2.49, 0.39
    local span = 2 * post - width
    g:box(x, 0.275, 0, span, 0.55, 0.34, Materials.planks + accent)
    g:box(x, 0.6, 0, span, 0.1, 0.44, Materials.lacquer + trim)
    g:box(x, 2.38, 0, span, 0.11, 0.26, accent)
    for i = -1, 1 do g:box(x + i * 1.26, 1.87, 0, 0.083, 2.51, 0.18, accent) end
    for _, side in ipairs({-1, 1}) do
        local px = x + side * post
        g:box(px, 1.66, 0, width, 3.32, 0.46, accent)
        g:box(px, 0.27, 0, 0.56, 0.54, 0.59, Materials.iron + frame)
        g:box(px, 1.67, 0.241, 0.23, 1.88, 0.037, 0x284540)
        g:box(px, 2.92, 0, 0.57, 0.21, 0.6, cream)
    end
    g:box(x, 1.865, 0, span - 0.1, 2.45, 0.012, Materials.pane + 0xf2f6f4)
    awning(g, x, accent)
end

local function board(g)
    g:box(2.15, 0.6, 1.25, 0.8, 1.08, 0.12, 0xb77642)
    g:box(2.15, 0.62, 1.322, 0.68, 0.89, 0.028, 0x254344)
    for _, offset in ipairs({-0.347, 0.347}) do
        g:box(2.15 + offset, 0.52, 1.067, 0.068, 1.1, 0.06, 0xa26447, 0, 0.31)
    end
    g:box(2.15, 0.76, 1.345, 0.4, 0.015, 0.008, 0xe0b277)
end

local function coffeeSign(g)
    g:box(-1.42, 3.08, 0.72, 0.077, 0.085, 1.4, frame)
    g:box(-1.42, 2.89, 1.29, 0.048, 0.38, 0.048, frame)
    g:tube(-1.42, 2.45, 1.26, -1.42, 2.45, 1.34, 0.39, 0.39, 24, 0xd79c54)
    g:tube(-1.42, 2.45, 1.34, -1.42, 2.45, 1.361, 0.342, 0.342, 24, frame)
    g:box(-1.46, 2.414, 1.38, 0.24, 0.14, 0.02, cream)
    g:box(-1.42, 2.295, 1.38, 0.4, 0.024, 0.02, cream)
    g:box(-1.304, 2.436, 1.38, 0.09, 0.075, 0.02, cream)
    for i = -1, 1 do g:box(-1.46 + i * 0.065, 2.578, 1.38, 0.022, 0.093, 0.02, cream, 0, 0, 0.2) end
end

return function(g, shop, detail)
    local x, accent = shop.x, colors[shop.index]
    g:box(x, 2, -11, 12.8, 4.12, 0.28, Materials.plaster + 0xd2ae89)
    g:box(x, 3.52, 0, opening, 1.08, 0.42, accent)
    g:box(x, 3.63, 0.26, 6.72, 0.89, 0.15, frame)
    g:box(x, 4.04, 0.36, 6.7, 0.046, 0.07, trim)
    g:box(x, 3.21, 0.36, 6.7, 0.046, 0.07, trim)
    for _, side in ipairs({-1, 1}) do
        g:box(x + side * 6.28, 2.025, -5.38, 0.24, 4.07, 10.96, Materials.plaster + 0xe7c39a)
        if detail == 0 then
            display(g, x + side * 3.7, accent)
            Props.plant(g, x + side * 5.75, 0, 0.55, 1.06, shop.index * 2 + side)
            g:box(x + side * 0.976, 1.5, 0, 0.118, 3, 0.34, frame)
            g:box(x + side * 0.976, 1.49, 0.175, 0.029, 2.98, 0.03, trim)
        end
    end
    if detail > 0 then
        g:box(x, 1.65, 0, opening, 1.98, 0.23, Materials.glass + 0x45646b)
        g:box(x, 0.3, 0.1, opening, 0.72, 0.23, accent)
        g:box(x, 2.82, 0.52, 12.65, 0.36, 1.91, accent)
        return
    end
    for _, spot in ipairs(shop.tables) do Props.table(g, spot.x, spot.z, accent) end
    interior(g, shop, accent)
    wear(g, shop)
    if shop.index == 2 then
        board(g)
        coffeeSign(g)
    end
end
