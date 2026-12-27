local Doors = require("games.linden.placements.schiebetueren")
local Rooms = {}

-- Face the entrance across a clear lane between the door swing and the counter.
function Rooms.reception(site, design, floor)
    local x, top = design.side * (design.halfWidth - 2.32), floor + 1.04
    site:place("friseur_empfang", {x = x, z = -2.57, lift = floor})
    site:place("restaurant_klingel", {x = x - 1.02, z = -2.41, lift = top})
    site:place("friseur_terminal", {x = x - .58, z = -2.37, yaw = -15, lift = top})
    site:place("friseur_terminbuch", {x = x + .08, z = -2.57, yaw = 173, lift = top})
    site:place("restaurant_stift", {x = x + .195, z = -2.59, yaw = -7, lift = top + .053})
    if design.id == "stich" then
        site:place("kneipe_windlicht", {x = x + 1.02, z = -2.57, lift = top})
        site:place("kneipe_rettungsring", {x = 5.397, z = -2.58, yaw = -90, lift = floor + 2.01})
    else
        site:place("motel_krug", {x = x + 1, z = -2.57, lift = top})
        site:place("motel_strauss", {x = x + 1, z = -2.57, lift = top + .252})
        site:place("krankenhaus_uhr", {x = -5.097, z = -2.57, yaw = 90, lift = floor + 2.11})
    end
    site:place("mode_haus_haken", {x = design.side * (design.halfWidth - .003), z = -4.44,
                                   yaw = -90 * design.side, lift = floor + 1.53})
end

function Rooms.waiting(site, design, floor)
    if design.id == "stich" then
        site:place("kneipe_polsterbank", {x = -4.9, z = -2.2, yaw = 90, lift = floor})
        site:place("friseur_couchtisch", {x = -3.1, z = -2.2, lift = floor})
        site:place("krankenhaus_zeitschrift", {x = -3.17, z = -2.22, yaw = -66, lift = floor + .484})
        site:place("kneipe_wasserglas", {x = -2.89, z = -2.1, lift = floor + .484})
        site:place("kneipe_kuestenbild", {x = -5.397, z = -2.2, yaw = 90, lift = floor + 2.03})
    else
        site:place("motel_sessel", {x = 4.43, z = -1.23, yaw = -104, lift = floor})
        site:place("motel_sessel", {x = 4.43, z = -3.18, yaw = -78, lift = floor})
        site:place("motel_beistelltisch", {x = 4.38, z = -2.21, lift = floor})
        site:place("krankenhaus_zeitschrift", {x = 4.38, z = -2.21, yaw = 78, lift = floor + .557})
        site:place("friseur_spiegel", {x = 5.097, z = -2.21, yaw = -90, lift = floor + 1.14})
    end
end

-- Slide away from the visitor into the outer part of the partition. No overlap with the basin.
function Rooms.wc(site, design, floor)
    local s, w = design.side, design.halfWidth
    local x = (w - 2.68) * s
    Doors.place(site, "friseur_schiebetuer", {x = x, z = -7.09, lift = floor, yaw = s < 0 and 180 or 0}, 1.42)
    site:place("friseur_wcschild", {x = x, z = -6.936, lift = floor + 2.67})
    site:place("polizei_wc", {x = (w - .74) * s, z = -9.66, lift = floor})
    site:place("polizei_papierhalter", {x = (w - .043) * s, z = -9.25, yaw = -90*s, lift = floor + .64})
    site:place("polizei_waschbecken", {x = x, z = -9.82, lift = floor})
    site:place("polizei_spiegel", {x = x, z = -10.096, lift = floor + 1.18})
    site:place("krankenhaus_spender", {x = x + s*.54, z = -10.096, lift = floor + 1.4})
    site:place("autohaus_treteimer", {x = x + s*.69, z = -9.72, lift = floor})
    site:place("motel_handtuchhalter", {x = (w - 3.596) * s, z = -9.17, yaw = 90*s, lift = floor + 1.52})
end

return Rooms
