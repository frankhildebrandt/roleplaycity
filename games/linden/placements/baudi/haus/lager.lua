local Furniture = require("games.linden.placements.polizei.moebel")

-- A tenth of a millimetre keeps the collision boxes of deck and load apart despite rounding.
local reserve = 0.0001

-- Keep the beams empty where a full bundle takes the width of both pallet positions.
local function bay(site, x, z, yaw, floor, variant)
    local rack = Furniture.mount(site, "baudi_haus_hochregal", x, z, yaw, floor)
    for i, deck in ipairs({0.18, 1.68, 3.18}) do
        local lift = floor + deck + reserve
        local stock = (i + variant) % 4
        if stock == 0 then
            rack:place("baudi_haus_holzpaket", {lift = lift})
        else
            local sacks, cartons = stock == 1, floor + deck + 0.002
            rack:place(sacks and "baudi_haus_saecke" or "baudi_haus_kartons", {x = -0.681, lift = sacks and lift or cartons})
            if stock ~= 3 then rack:place("baudi_haus_kartons", {x = 0.681, lift = cartons}) end
        end
    end
end

local function dispatch(site, floor)
    site:place("polizei_schreibtisch", {x = 6.95, z = -36.1, yaw = -90, lift = floor})
    site:place("baudi_haus_monitor", {x = 7.08, z = -36.19, yaw = -90, lift = floor + 0.761})
    site:place("krankenhaus_tastatur", {x = 6.742, z = -36.19, yaw = -90, lift = floor + 0.761})
    site:place("baudi_haus_lieferschein", {x = 6.81, z = -35.55, yaw = -78, lift = floor + 0.761})
    site:place("polizei_wanduhr", {x = 7.842, z = -36.16, yaw = -90, lift = 1.98})
end

-- The full truck lane and the turn into the store stay free of props.
return function(site, floor)
    site:place("baudi_haus_lager", {z = -33})
    site:place("baudi_haus_rolltor", {x = -28, z = -41, yaw = -90})
    site:place("baudi_haus_schriftzug", {x = 7.766, z = -41, yaw = -90, lift = 3.222, scale = 0.66})
    site:place("baudi_haus_loescher", {x = -27.602, z = -37.006, yaw = 90, lift = 0.708})
    for i, x in ipairs({-23.53, -20.37, -17.21, -11.81, -8.65, -5.49}) do
        bay(site, x, -34.265, 180, floor, i)
        bay(site, x, -47.55, 0, floor, i + 2)
    end
    bay(site, 4.85, -47.55, 0, floor, 2)
    site:place("baudi_haus_hubwagen", {x = -14.48, z = -35.45, yaw = -18, lift = floor})
    site:place("baudi_haus_hubwagen", {x = 5.73, z = -43.22, yaw = 106, lift = floor})
    site:place("baudi_haus_holzpaket", {x = -21.87, z = -45.313, lift = floor})
    site:row("baudi_haus_kartons", {x = -11.93, z = -45.173, dx = 1.57, count = 3, lift = floor})
    site:row("baudi_haus_saecke", {x = -23.44, z = -36.436, dx = 1.54, count = 2, lift = floor})
    dispatch(site, floor)
end
