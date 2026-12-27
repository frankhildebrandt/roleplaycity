-- Leave the middle lane in both shelters free for people returning a trolley.
local function shelter(site, side, paving)
    local angle = -side * 90
    site:place("baudi_hof_wagenbox", {x = side * 6.5, z = 26.42, yaw = angle, lift = paving})
    site:row("baudi_hof_transportwagen", {
        x = side * 7.13, z = 25.39, yaw = angle, dz = 2.06, count = 2, lift = paving,
    })
    site:place("baudi_hof_transportwagen", {x = side * 5.68, z = 26.42 - side * 1.03, yaw = angle, lift = paving})
end

return function(site, paving, flowers, citrus)
    site:place("baudi_hof_parkplatz", {z = 15.5})
    site:place("baudi_hof_einfahrt", {x = 19.32, z = 27.66, lift = paving})
    site:place("baudi_hof_ausfahrt", {x = -19.32, z = 27.66, lift = paving})
    site:place("autohaus_kuestenwagen", {x = -13.875, z = 6.75, lift = paving})
    site:place("baudi_hof_kastenwagen", {x = 16.625, z = 19.25, yaw = 180, lift = paving})
    for _, s in ipairs({-1, 1}) do
        shelter(site, s, paving)
        for _, z in ipairs({3.46, 9.02, 17.04, 21.64}) do
            site:place("baudi_hof_poller", {x = s * 3.12, z = z, lift = paving})
        end
        site:place("baudi_hof_leuchte", {x = s * 3.12, z = 19.25, yaw = 90, lift = paving})
        site:place("baudi_hof_leuchte", {x = s * 7.04, z = 3.46, yaw = 90, lift = paving})
        site:place("baudi_hof_leuchte", {x = s * 21.55, z = 5.15, yaw = 90, lift = paving})
        site:place("bank", {x = s * 10.43, z = 3.46, yaw = 180, lift = paving})
        site:place("bank", {x = s * 12.65, z = 27.66, yaw = 180, lift = paving})
        for _, x in ipairs({8.33, 12.55, 18.5}) do flowers(site, s * x, 3.49, 180) end
        for _, x in ipairs({11.91, 13.39}) do flowers(site, s * x, 29.09, 0) end
        citrus(site, s * 5.86, 3.24, 27 * s)
        citrus(site, s * 10.72, 27.72, 81 * s)
        citrus(site, s * 14.58, 27.72, -36 * s)
    end
end
