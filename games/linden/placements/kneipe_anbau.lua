-- Local origin at the old back door. This wing can also attach to another flat facade.
local furniture = require("games.linden.placements.polizei.moebel")
local Doors = require("games.linden.placements.schiebetueren")

local function doorway(wing, x, sign)
    wing:place(sign, {x = x, lift = 2.746, z = -1.757})
    Doors.place(wing, "restaurant_schiebetuer", {x = x, z = -1.85, yaw = 180}, -1.29)
end

local function washroom(wing)
    doorway(wing, -0.36, "kneipe_wc_schild")
    wing:place("polizei_sichtschutz", {x = 0.42, z = -2.539, yaw = 90, lift = 0.014})
    wing:place("polizei_wc", {x = 1.759, z = -4.227, lift = 0.014})
    wing:place("polizei_papierhalter", {x = 2.432, z = -3.945, yaw = -90, lift = 0.624})
    wing:place("polizei_waschbecken", {x = -0.396, z = -4.348, lift = 0.014})
    wing:place("motel_spiegel", {x = -0.396, z = -4.565, lift = 1.674, scale = 1.14})
    wing:place("kneipe_seifenspender", {x = -0.12, z = -4.468, lift = 0.908})
    wing:place("motel_handtuchhalter", {x = -1.163, z = -3.406, yaw = 90, lift = 1.315})
    wing:place("kneipe_kuestenbild", {x = 1.417, z = -4.635, lift = 2.01, scale = 0.778})
end

local function office(wing)
    doorway(wing, 3.66, "kneipe_bueroschild")
    wing:place("kneipe_teppich", {x = 5.376, z = -3.016, lift = 0.012, scale = 0.937})
    local desk = furniture.mount(wing, "polizei_schreibtisch", 5.884, -4.104, 0, 0.011)
    desk:place("polizei_drehstuhl", {z = 0.94, yaw = 180, lift = 0.021})
    desk:place("kneipe_reservierungsbuch", {x = -0.051, z = 0.104, yaw = -7, lift = 0.772})
    desk:place("polizei_becher", {x = 0.433, z = 0.138, yaw = 9, lift = 0.772})
    desk:place("polizei_schreibtischlampe", {x = -0.697, z = -0.217, yaw = 42, lift = 0.772})
    desk:place("kneipe_dienstplan", {z = -0.532, lift = 1.616})
    local shelf = furniture.mount(wing, "polizei_regal", 3.606, -4.355, 0, 0.011)
    for i, count in ipairs({8, 4, 6, 3}) do
        shelf:row("polizei_ordner", {x = -0.517, z = 0.01, dx = 0.101, lift = 0.201 + (i - 1) * 0.42, count = count})
    end
    shelf:place("kneipe_wappen", {x = 0.346, z = -0.146, lift = 1.663, scale = 0.228})
    wing:place("kneipe_pflanzfass", {x = 7.198, z = -4.177})
    wing:place("kneipe_strandhafer", {x = 7.198, z = -4.177, lift = 0.51})
end

return function(site, x, z, yaw)
    furniture.register(site.world)
    local wing = furniture.mount(site, "kneipe_anbau", x, z, yaw)
    wing:place("kneipe_tuer", {x = -1.477, z = -1.52, yaw = 180})
    wing:place("kneipe_hausschild", {x = -1.443, z = -3.437, yaw = -90, lift = 2.317, scale = 0.317})
    wing:place("kneipe_rettungsring", {x = -1.443, z = -3.437, yaw = -90, lift = 1.432})
    wing:place("kneipe_wc_schild", {z = 0.137, lift = 2.793})
    wing:place("kneipe_rettungsring", {x = 7.595, z = -0.94, yaw = -90, lift = 1.616})
    washroom(wing)
    office(wing)
    return wing
end
