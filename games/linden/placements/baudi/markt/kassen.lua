local function checkout(site, floor, number, x)
    local z = -6.54
    site:place("baudi_markt_kasse", {x = x, z = z, lift = floor})
    site:place("baudi_markt_kasse_" .. number, {x = x + 0.398, z = z - 0.227, lift = floor + 0.912})
    site:place("baudi_markt_terminal", {x = x + 0.198, z = z - 0.66, yaw = -90, lift = floor + 0.918})
    site:place("baudi_markt_kartenleser", {x = x - 0.331, z = z + 0.116, yaw = -90, lift = floor + 0.912})
    site:place("shop_hocker", {x = x + 1.061, z = z - 0.427, yaw = -90, lift = floor})
    if number == 1 then
        site:place("baudi_markt_einkauf", {x = x, z = z - 1.336, lift = floor + 0.918})
    elseif number == 3 then
        site:place("baudi_hof_giesskanne", {x = x - 0.108, z = z - 1.229, yaw = -68, lift = floor + 0.918})
    end
end

local function returns(site, floor)
    local x, z = 23.425, -5.4
    site:place("baudi_markt_service", {x = x, z = z, lift = floor})
    site:place("baudi_markt_terminal", {x = x - 0.85, z = z - 0.122, lift = floor + 1.02})
    site:place("baudi_markt_kartenleser", {x = x - 0.647, z = z + 0.253, lift = floor + 1.02})
    site:place("shop_hocker", {x = x - 0.85, z = z - 1.092, lift = floor})
    site:place("baudi_markt_abholung", {x = x, z = -8.68, lift = floor})
    site:place("krankenhaus_gruenpflanze", {x = 26.118, z = z, lift = floor})
end

return function(site, floor)
    for i, x in ipairs({5.56, 9.82, 14.08, 18.34}) do checkout(site, floor, i, x) end
    returns(site, floor)
end
