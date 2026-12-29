local stock = require("games.linden.placements.shop_stock")

local pantry = {
    {{"nudeln", "nudeln"}, {"salz", "nudeln"}, {"muesli", "muesli"}, {"tee", "kaffee"}},
    {{"kakao", "kaffee"}, {"konfituere", "tee"}, {"kaffee", "kakao"}, {"muesli", "tee"}},
}
local drinks = {{"wasser", "apfelsaft"}, {"milch", "wasser"}, {"apfelsaft", "wasser"}, {"milch", "apfelsaft"}}

-- Each gondola has two back-to-back bays with a snack display facing the entrance.
local function aisle(site, side)
    local x = side * 2.15
    for _, face in ipairs({-1, 1}) do
        for i = 0, 1 do
            local bay = site:place("shop_regalfeld", {
                x = x + face*0.24, z = -6.55 - i*1.2, yaw = face*90, lift = 0.01,
            })
            stock.fill(site.world, bay, pantry[side == face and i+1 or 2-i])
        end
    end
    site:place("shop_regalblende", {x = x, z = -8.378, yaw = 180, lift = 0.01})
    site:place("shop_regalblende", {x = x, z = -5.922, lift = 0.01})
end

local function produce(site)
    site:place("shop_obststand", {x = -3.72, z = -2.55, lift = 0.01})
    site:row("shop_obstkiste", {x = -4.08, z = -2.55, lift = 0.204, count = 2, dx = 0.72})
    for i, fruit in ipairs({"shop_apfel", "shop_birne", "shop_orange"}) do
        local x = -3.72 + (i-2)*0.718
        site:place("shop_obstkiste", {x = x, z = -2.55, lift = 0.81})
        site:place("shop_kilopreis", {x = x, z = -2.32, lift = 0.9})
        for row = -1, 1 do
            site:row(fruit, {x = x-0.238, z = -2.55+row*0.119, lift = 0.836,
                             count = 5, dx = 0.119, yaw = 71*row})
        end
    end
end

-- Join the register and espresso counter, leaving a staff entrance on the right.
local function checkout(site)
    site:row("shop_kassenmodul", {x = 2.43, z = -3, lift = 0.01, count = 2, dx = 2.22})
    site:place("autohaus_terminal", {x = 3, z = -3.105, lift = 0.94})
    site:place("shop_kartenleser", {x = 3.09, z = -2.766, lift = 0.94, yaw = -12})
    site:place("shop_tee", {x = 1.91, z = -2.92, lift = 0.94, yaw = -9})
    site:place("shop_milch", {x = 2.17, z = -3.04, lift = 0.94})
    site:place("shop_papiertuete", {x = 2.51, z = -3.1, lift = 0.94, yaw = 8})
    site:place("baudi_markt_siebtraeger", {x = 4.76, z = -3, yaw = 180, lift = 0.94})
    site:place("kaffeemuehle", {x = 4.01, z = -3, yaw = 180, lift = 0.94})
    site:row("shop_kaffee", {x = 5.41, z = -2.83, count = 2, dx = 0.15, lift = 0.94})
end

return function(objects, origin)
    local site = objects:group(origin)
    site:place("shop_fussmatte", {z = -0.75, lift = 0.011})
    site:place("shop_korbstation", {x = -1.85, z = -0.83, lift = 0.01})
    site:place("shop_warenkorb", {x = -1.85, z = -0.83, lift = 0.57})
    checkout(site)
    produce(site)
    for _, side in ipairs({-1, 1}) do
        aisle(site, side)
        local cooler = site:place("shop_kuehlregal", {x = side*0.78, z = -11.42, lift = 0.01})
        stock.fill(objects, cooler, side > 0 and drinks or nil)
    end
    site:place("baudi_markt_brotregal", {x = -3.65, z = -11.42, lift = 0.01})
    site:place("baudi_markt_brottheke", {x = -6.17, z = -6.51, yaw = 90, lift = 0.01})
    site:row("baudi_haus_kartons", {x = 5.86, z = -10.94, yaw = -90, lift = 0.01, count = 3, dx = -0.86})
    site:place("shop_lieferschein", {x = 4.14, z = -10.94, lift = 1.214, yaw = 16})
end
