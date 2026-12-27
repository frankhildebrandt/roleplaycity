local function coffee(site, x, z, top)
    site:place("cappuccino", {x = x, z = z, lift = top})
end

local function pastry(site, x, z, top)
    site:place("dessertteller", {x = x, z = z, lift = top})
    site:place("croissant", {x = x, z = z, lift = top + 0.012, yaw = 22})
end

local function tables(site, floor)
    local top = floor + 0.772
    for i, p in ipairs({{-16.56, -3.27}, {-20.683, -3.27}, {-18.17, -7.43}}) do
        local x, z = unpack(p)
        site:place("baudi_markt_bistro", {x = x, z = z, lift = floor})
        for _, s in ipairs({-1, 1}) do
            site:place("baudi_markt_stuhl", {x = x + s * 0.945, z = z, yaw = -s * 90, lift = floor})
        end
        coffee(site, x - 0.252, z + 0.063, top)
        if i == 2 then coffee(site, x + 0.292, z, top) else pastry(site, x + 0.199, z, top) end
    end
    local x, z = -23.71, -6.876
    site:place("baudi_markt_stammtisch", {x = x, z = z, lift = floor})
    for _, s in ipairs({-1, 1}) do
        site:row("baudi_markt_stuhl", {x = x - 0.684, z = z + s, yaw = s == 1 and 180 or 0,
                                        dx = 1.368, count = 2, lift = floor})
        coffee(site, x + s * 0.724, z - s * 0.262, top)
    end
    site:place("blumenvase", {x = x, z = z, lift = top})
    site:place("tulpen", {x = x, z = z, lift = top + 0.084})
    site:place("baudi_markt_pinnwand", {x = -26.34, z = -4.821, yaw = 90, lift = floor})
    site:place("krankenhaus_blumenkasten", {x = -23.98, z = -2.296, lift = floor})
    site:place("krankenhaus_blumenkasten", {x = -18.17, z = -9.186, lift = floor})
    for _, p in ipairs({{-25.823, -2.296}, {-14.797, -8.787}}) do
        site:place("krankenhaus_gruenpflanze", {x = p[1], z = p[2], lift = floor})
    end
end

local function bakery(site, floor)
    local x, z, back = -10.64, -5.985, -8.817
    site:place("baudi_markt_brottheke", {x = x - 0.934, z = z, lift = floor})
    site:place("baudi_markt_backkasse", {x = x + 1.897, z = z, lift = floor})
    site:place("baudi_markt_baguettekorb", {x = -13.13, z = -5, lift = floor, yaw = 14})
    site:place("baudi_markt_brotregal", {x = x - 0.934, z = back, lift = floor})
    site:place("baudi_markt_kaffeebar", {x = x + 1.897, z = back, lift = floor})
    local top = floor + 1.02
    site:place("baudi_markt_terminal", {x = x + 1.779, z = z - 0.103, lift = top})
    site:place("baudi_markt_kartenleser", {x = x + 2.163, z = z + 0.292, yaw = 15, lift = top})
    site:place("baudi_markt_siebtraeger", {x = x + 1.926, z = back + 0.026, lift = top})
    site:place("kaffeemuehle", {x = x + 1.214, z = back + 0.051, lift = top})
    return site:place("baudi_markt_backdach", {x = x, z = z, lift = floor})
end

-- Keep the warm counter lighting local to the canopy, leaving room for the hall lights.
return function(site, floor)
    tables(site, floor)
    local roof = bakery(site, floor)
    return function(renderer, _, player)
        if (player.x - roof.x)^2 + (player.z - roof.z)^2 > 7^2 then return end
        for i = -1, 1 do
            local x = roof.x + i * 1.953 * roof.c + 0.326 * roof.s
            local z = roof.z - i * 1.953 * roof.s + 0.326 * roof.c
            renderer:light(x, roof.y + 2.173, z, 3.6, 0xffd698, 0.39)
        end
    end
end
