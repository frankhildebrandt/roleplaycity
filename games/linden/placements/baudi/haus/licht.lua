-- Place the sources with their visible fixtures, independent of the site's world orientation.
return function(site)
    local lamps = {}
    local function light(id, x, z, lift, yaw, radius, power)
        local item = site:place(id, {x = x, z = z, lift = lift, yaw = yaw})
        lamps[#lamps + 1] = {x = item.x, y = item.y - 0.09, z = item.z, radius = radius, power = power}
    end

    for _, x in ipairs({-21, -7, 7, 21}) do
        for _, z in ipairs({-3, -15, -27}) do
            light("baudi_haus_lichtband", x, z, 5.268, 0, 14.4, 0.54)
        end
    end
    for _, x in ipairs({-24, -16, -8, 0, 6}) do
        for _, z in ipairs({-37.25, -44.75}) do
            light("baudi_haus_lichtband", x, z, 4.969, 90, 10.2, 0.56)
        end
    end
    for _, x in ipairs({10.778, 15, 19.59, 25.01}) do
        for _, z in ipairs({-35.745, -41.092, -46.244}) do
            light("baudi_haus_deckenfeld", x, z, 3.458, 90, 6.34, 0.49)
        end
    end
    for _, x in ipairs({-4.311, 4.311}) do
        light("baudi_haus_deckenfeld", x, 1.006, 3.204, 0, 6.1, 0.47)
    end

    -- The renderer has eight light slots. Pick the nearest fixtures within their radius.
    local nearby = {}
    local function nearer(a, b)
        return a.distance < b.distance
    end

    return function(renderer, _, player)
        local count = 0
        for _, lamp in ipairs(lamps) do
            local d = (player.x - lamp.x)^2 + (player.z - lamp.z)^2
            if d < lamp.radius^2 then
                count = count + 1
                lamp.distance = d
                nearby[count] = lamp
            end
        end
        for i = #nearby, count + 1, -1 do nearby[i] = nil end
        if count > 8 then table.sort(nearby, nearer) end
        for i = 1, math.min(8, count) do
            local p = nearby[i]
            renderer:light(p.x, p.y, p.z, p.radius, 0xffe6bc, p.power)
        end
    end
end
