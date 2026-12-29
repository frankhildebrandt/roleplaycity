local Lamps = require("games.linden.placements.lamps")

-- Warm pendants at the counter, neutral work lights above the sorting and folding stations.
return function(put)
    local lamps = {}
    local function light(item, dy, reach, radius, colour, power, open)
        lamps[#lamps + 1] = {
            x = item.x + reach * item.s, z = item.z + reach * item.c, y = item.y + dy,
            radius = radius, color = colour, power = power, open = open,
        }
    end
    for _, x in ipairs({-1.62, 1.62}) do
        light(put("shop_wandlampe", x, .269, 0, 1.89), .233, .48, 4.5, 0xffc475, .91, true)
    end
    for _, x in ipairs({-5.8, -3.16, -.2}) do
        light(put("polizei_deckenlicht", x, -2.94, 0, 2.892), -.105, 0, 4.9, 0xffddae, .76)
    end
    for _, x in ipairs({-5.17, -1.76}) do
        light(put("polizei_deckenlicht", x, -8.97, 0, 2.892), -.105, 0, 4.45, 0xffe6be, .78)
    end
    for _, p in ipairs({{4.45, -1.92}, {5.14, -4.18}, {1.69, -8.62}, {5.36, -8.62}}) do
        light(put("polizei_zellenlicht", p[1], p[2], 0, 3.3935), -.12, 0, 5.3, 0xfff1de, .92)
    end
    return Lamps.all(lamps)
end
