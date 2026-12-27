local function boundary(site, paving)
    for _, z in ipairs({-1.294, -31.706}) do
        site:row("baudi_hof_zaun", {x = 29.74, z = z, dx = 3.36, count = 5, lift = paving})
    end
    site:row("baudi_hof_zaun", {x = 44.774, z = -3.06, dz = -3.36, count = 9, yaw = 90, lift = paving})
    site:place("baudi_hof_gartenschild", {x = 36.46, z = -1.192, lift = 1.02})
    site:place("baudi_hof_gartenschild", {x = 44.67, z = -12, yaw = -90, lift = 1.02})
end

local function tableStock(site, paving, x, z, first, second)
    local angle = z > -12 and 180 or 0
    site:place("baudi_hof_pflanztisch", {x = x, z = z, yaw = angle, lift = paving})
    site:place("baudi_hof_" .. first, {x = x - 0.591, z = z, yaw = angle, lift = paving + 0.82})
    site:place("baudi_hof_" .. second, {x = x + 0.591, z = z, yaw = angle, lift = paving + 0.82})
end

local function nursery(site, paving, citrus)
    site:row("baudi_hof_pergola", {x = 32.55, z = -27.5, dx = 7.9, count = 2, lift = paving})
    site:place("baudi_hof_obstschild", {x = 32.55, z = -24.45, lift = paving + 2.49})
    site:place("baudi_hof_erdschild", {x = 40.45, z = -24.45, lift = paving + 2.49})
    site:place("bank", {x = 32.55, z = -30.25, lift = paving})
    for _, s in ipairs({-1, 1}) do
        site:row("baudi_hof_blumenampel", {
            x = 32.55 + s * 2.048, z = -25.72, dx = 7.9, count = 2, lift = paving + 2.33,
        })
        for i = 0, 2 do citrus(site, 32.55 + s * 1.76, -25.72 - i * 1.81, s * (29 + 49 * i)) end
        local x = 40.45 + s * 1.352
        site:row("baudi_hof_erde", {x = x, z = -27.71, dz = -1.72, count = 2, lift = paving})
        site:place("baudi_hof_toepfe", {x = x, z = -25.81, lift = paving})
    end
end

-- Keep the entire transfer aisle at Z = -14 .. -10 free for the garden entrance.
return function(site, paving, flowers, citrus)
    site:place("baudi_hof_gartenboden", {x = 36.5, z = -16.5})
    boundary(site, paving)
    nursery(site, paving, citrus)
    for _, s in ipairs({-1, 1}) do
        local x, edge = 36.5 + s * 3.95, 36.5 + s * 7.36
        site:place("bank", {x = x, z = -2.05, yaw = 180, lift = paving})
        site:place("baudi_hof_saatgut", {x = edge, z = s == 1 and -18.58 or -5.81, yaw = -s * 90, lift = paving})
        site:row("baudi_hof_leuchte", {x = 36.5 + s * 6.92, z = -9.09, dz = -5.82, count = 2, lift = paving})
        for _, z in ipairs({-4.1, -7.37, -16.66, -20.47}) do flowers(site, edge, z, -s * 90) end
        for _, z in ipairs({-8.12, -16.72}) do
            site:row("baudi_hof_giesskanne", {x = x - 0.74, z = z, dx = 0.64, count = 3, lift = paving + 0.321})
        end
        tableStock(site, paving, x, -4.92, "margeriten", "petunien")
        tableStock(site, paving, x, -8.12, "sonnenhut", "lavendel")
        tableStock(site, paving, x, -16.72, "petunien", "margeriten")
        tableStock(site, paving, x, -20.47, "lavendel", "sonnenhut")
    end
end
