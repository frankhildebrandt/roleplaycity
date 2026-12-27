local warehouse = require("games.linden.placements.baudi.haus.lager")
local rooms = require("games.linden.placements.baudi.haus.raeume")
local lights = require("games.linden.placements.baudi.haus.licht")
local floor = 0.012

local function shell(site)
    site:place("baudi_haus_halle", {})
    site:place("baudi_haus_dach", {lift = 7.64})
    site:row("baudi_haus_oberlicht", {x = -21, z = -16.55, lift = 7.64, dx = 14, count = 4})
    site:row("baudi_haus_binder", {z = -3, lift = 5.8, dz = -6, count = 5})
    site:place("baudi_haus_binder", {z = -32.45, lift = 5.8})
    site:row("baudi_haus_luefter", {x = -20, z = -44.26, dx = 14, count = 2, lift = 6.264})
    site:place("baudi_haus_luefter", {x = 21.76, z = -44.26, lift = 3.833, yaw = 90})
end

local function signs(site)
    site:place("baudi_haus_schriftzug", {z = 0.317, lift = 4.82})
    site:place("baudi_haus_schriftzug", {x = 27.983, z = -12, yaw = 90, lift = 3.579, scale = 0.486})
    site:place("baudi_haus_werkzeug", {x = -17.1, z = 0.065, lift = 5.17})
    site:place("baudi_haus_gartenbild", {x = 17.1, z = 0.065, lift = 5.17})
    site:place("baudi_haus_eingang", {z = 1.898, lift = 3.481})
    site:place("baudi_haus_ausgang", {z = -0.529, yaw = 180, lift = 3.61})
    site:place("baudi_haus_garten", {x = 27.578, z = -12, yaw = -90, lift = 3.62})
    site:place("baudi_haus_lagerweg", {z = -32.829, lift = 4.445})
    site:place("baudi_haus_flur", {x = 15, z = -32.829, lift = 3.552})
    site:place("baudi_haus_bauzeichnung", {x = -15.1, z = -32.828, lift = 1.644})
    site:place("polizei_wanduhr", {x = 7.94, z = -32.827, lift = 3.012, scale = 1.87})
    site:row("baudi_haus_loescher", {x = -3.272, z = -32.757, lift = 0.714, dx = 6.544, count = 2})
    site:place("baudi_haus_raumplan", {x = 18.63, z = -32.825, lift = 1.271, scale = 0.86})
end

-- The island installs both automatic thresholds on the hall shell after furnishing all venues.
return function(objects, origin)
    local site = objects:group(origin)
    shell(site)
    signs(site)
    warehouse(site, floor)
    rooms(site, floor)
    return site, lights(site)
end
