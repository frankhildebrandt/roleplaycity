local Doors = require("games.linden.placements.schiebetueren")

-- Each 1.32 m leaf slides away from the shampoo alcove into a 26 cm wall.
local function doorway(site, side, sign, floor)
    Doors.place(site, "friseur_schiebetuer", {
        x = 3.72 * side, z = -9.48, lift = floor, yaw = side < 0 and 180 or 0,
    }, 1.42)
    site:place(sign, {x = 3.72 * side, z = -9.34, lift = floor + 2.679})
end

local function kitchen(site, floor)
    local top = floor + 0.916
    site:row("polizei_kuechenblock", {x = -5.41, z = -12.308, lift = floor, count = 2, dx = 1.2})
    site:place("polizei_spuele", {x = -4.21, z = -12.308, lift = top})
    site:place("polizei_kaffeeautomat", {x = -5.44, z = -12.32, lift = top})
    site:place("polizei_becher", {x = -5.836, z = -12.138, lift = top, yaw = 31})
    site:row("polizei_schliessfach", {x = -6.31, z = -11.611, lift = floor, count = 2, dz = 0.596, yaw = 90})
    site:place("restaurant_stuhl", {x = -5.832, z = -10.322, lift = floor, yaw = 90})
    site:place("friseur_couchtisch", {x = -4.879, z = -10.322, lift = floor})
    site:place("polizei_becher", {x = -5.013, z = -10.353, lift = floor + 0.484, yaw = -33})
    site:place("krankenhaus_zeitschrift", {x = -4.776, z = -10.281, lift = floor + 0.484, yaw = -96})
end

local function wc(site, floor)
    site:place("polizei_wc", {x = 5.923, z = -12.259, lift = floor})
    site:place("polizei_papierhalter", {x = 6.647, z = -11.816, lift = floor + 0.66, yaw = -90})
    site:place("polizei_waschbecken", {x = 4.051, z = -12.371, lift = floor})
    site:place("polizei_spiegel", {x = 4.051, z = -12.637, lift = floor + 1.158})
    site:place("krankenhaus_spender", {x = 4.729, z = -12.637, lift = floor + 1.321})
    site:place("autohaus_treteimer", {x = 4.758, z = -12.348, lift = floor})
    site:place("motel_handtuchhalter", {x = 2.681, z = -12.082, lift = floor + 1.42, yaw = 90})
    site:place("krankenhaus_gruenpflanze", {x = 6.022, z = -10.295, lift = floor})
end

return function(site, floor)
    doorway(site, -1, "friseur_personalschild", floor)
    doorway(site, 1, "friseur_wcschild", floor)
    kitchen(site, floor)
    wc(site, floor)
end
