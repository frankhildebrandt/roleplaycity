local departments = {
    {-24.3, "holz", "balken", "platten"},
    {-19.5, "bau", "ziegel", "daemmung", "ziegel", "balken"},
    {-14.7, "boden", "fliesen", "rollen", "platten", "fliesen"},
    {-9.9, "farbe", "lack", "pinsel", "tapeten", "lack"},
    {9.9, "werkzeug", "maschinen", "handwerk", "handwerk", "arbeitsschutz"},
    {14.7, "eisen", "schrauben", "beschlag", "beschlag", "schrauben"},
    {19.5, "elektro", "leuchten", "kabel", "leuchten", "kabel"},
    {24.3, "wasser", "bad", "rohre", "duschen", "bad"},
}
local bays = {-16.43, -19.15, -24.21, -26.93}

local function islands(site, floor)
    site:place("baudi_markt_farbtheke", {x = -5.3, z = -15.85, lift = floor})
    site:place("baudi_markt_farbmischer", {x = -5.3, z = -19.29, lift = floor})
    site:place("baudi_markt_werkbank", {x = 5.3, z = -15.85, lift = floor})
    site:place("baudi_markt_kursregal", {x = 5.3, z = -19.29, lift = floor})
    site:place("baudi_markt_zuschnitt", {x = -24.3, z = -25.57, yaw = 90, lift = floor})
    site:place("baudi_markt_leitern", {x = -5.3, z = -25.57, yaw = 90, lift = floor})
    site:place("baudi_markt_mietpark", {x = 5.3, z = -25.57, yaw = -90, lift = floor})
end

-- The two pairs of bays leave a second east-west passage at z = -21.68.
return function(site, floor)
    islands(site, floor)
    for _, row in ipairs(departments) do
        site:place("baudi_markt_gang_" .. row[2], {x = row[1], z = -14.96, lift = floor})
        for i = 3, #row do
            site:place("baudi_markt_" .. row[i], {
                x = row[1], z = bays[i - 2], lift = floor, yaw = i < 5 and 90 or -90,
            })
        end
    end
end
