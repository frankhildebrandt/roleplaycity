local mark = require("games.linden.klint.houses.marks")
local Materials = require("games.linden.scenery.materials")
local awning = require("games.linden.klint.houses.front.awning")
local Paints = require("games.linden.klint.houses.front.paints")
local Shops = {}
-- Whoever sells food or flowers shades the goods.
local shaded = {sun=true,loaf=true,bloom=true,crate=true,bowl=true,cup=true}

local function brand(name, color, ink, font, mark, stock)
    return {name = name, color = color, ink = ink, font = font, mark = mark, stock = stock}
end

Shops.list = {
    finance = {
        brand("Langford Trust", 0x18272b, 0xd7b67f, "serif", "steps", 17),
        brand("Ledger News", 0x462e32, 0xe7d8b8, "bold", "sheet", 10),
    },
    luxury = {
        brand("Keene Footwear", 0x332323, 0xe4c3a0, "serif", "heel", 5),
        brand("Sterling Florist", 0x28413b, 0xf2d5a5, "serif", "bloom", 15),
    },
    tenement = {
        brand("Union Grocery", 0x682f29, 0xd9bf8c, "bold", "sun", 13),
        brand("Vega Cycle Repair", 0x26373e, 0xcba365, "bold", "wheel", 9),
        brand("Bennett Bakery", 0x533832, 0xe7b175, "serif", "loaf", 8),
    },
    estate = {
        brand("Malik Foods", 0x29433a, 0xeed3a0, "bold", "crate", 13),
        brand("Ninth St. Diner", 0x884431, 0xfae8bd, "bold", "bowl", 6),
    },
    loft = {
        brand("Benton Press", 0x212531, 0xd89677, "bold", "press", 10),
        brand("Signal Records", 0x312f3d, 0xc4d2ba, "bold", "bars", 17),
        brand("Dyer Gallery", 0x403934, 0xffe6c6, "serif", "frame", 17),
    },
    mill = {
        brand("Holt Structural Steel", 0x303c40, 0xe0b56d, "bold", "girder", 14),
        brand("Kent Foundry", 0x60352c, 0xf4c59a, "bold", "kiln", 14),
    },
    quay = {
        brand("Mercer Marine", 0x193143, 0xf0cd91, "serif", "oar", 14),
        brand("Pier Coffee", 0x254244, 0xf4cec0, "bold", "cup", 6),
    },
}

local fascia = 3.47

function Shops.draw(k, b)
    local shop, z = b.shop, b.d/2
    local w = math.min(b.w-1.6, 13)
    k:box(0, 1.94, z, w, 3.88, 0.32, Materials.iron + shop.color)
    for s = -1, 1, 2 do
        local x = s*(w+2)/4
        local tint = (s < 0 and Materials.lit or Materials.glass) + 0x3f5e60 + shop.stock
        local a, y, d = (w-2.8)/4, 0.52, z+0.18
        local lower, upper = Materials.window(tint)
        k:tri(x-a,y,d, x+a,y,d, x+a,2.95,d, lower)
        k:tri(x-a,y,d, x+a,2.95,d, x-a,2.95,d, upper)
        k:box(x, 0.49, d, 2*a+0.18, 0.083, 0.24, Materials.iron+shop.color)
        k:box(x, 2.46, d, 2*a, 0.07, 0.16, shop.color)
        if k.detail < 2 then
            k:panel(x, 0.235, z+0.175, 2*a, 0.4, Paints.tiles[shop.stock%#Paints.tiles+1])
            k:panel(x, 2.72, d+0.012, 2*a, 0.45, Materials.iron+shop.color+0x0c0c0c)
        end
        if k.detail == 0 then
            for i = -1.5, 1.5 do k:panel(x+i*a/2, 2.72, d+0.02, a/2-0.16, 0.3, Materials.glass+0x59625a) end
        end
        for i = -1, 1 do k:box(x+i*a/2, 1.74, d, 0.063, 2.46, 0.13, shop.color) end
    end
    k:box(0, fascia, z+0.18, w+0.1, 0.95, 0.36, shop.color)
    k:box(0, fascia-0.44, z+0.37, w, 0.052, 0.05, shop.ink)
    if shaded[shop.mark] then awning(k, 0, 3, z+0.34, w-0.5, Materials.wear+shop.color+0x141414, shop.stock) end
    mark(k, shop, -w/2+0.85, fascia, z+0.37)
    k:panel(0, 1.57, z+0.19, 1.52, 2.6, Materials.glass + 0x32414b)
    k:box(0, 1.38, z+0.24, 0.064, 2.81, 0.14, shop.ink)
    k:box(0, 2.43, z+0.23, 1.56, 0.062, 0.088, shop.color)
    for s = -1, 1, 2 do
        k:box(s*0.17, 1.06, z+0.29, 0.046, 0.46, 0.082, shop.ink)
        k:box(s*0.38, 0.16, z+0.23, 0.72, 0.23, 0.06, Materials.iron + 0x726958)
    end
end

function Shops.label(fonts, b, x, z)
    local shop, s = b.shop, b.facing
    if not shop then return end
    local font = fonts[shop.font]
    local size = math.min(0.55, 8/font:width(shop.name, 1, 0.04))
    font:sign(shop.name, x, b.y+fascia, z+s*(b.d/2+0.4), size, s == 1 and 0 or math.pi, shop.ink, 0.04)
end

return Shops
