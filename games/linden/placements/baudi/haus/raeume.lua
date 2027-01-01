local Doors = require("games.linden.placements.schiebetueren")
local office = require("games.linden.placements.baudi.haus.buero")
local seating = require("games.linden.placements.seating")

local function washroom(site, back, floor)
    site:place("polizei_wc", {x = 9.012, z = back + 0.415, lift = floor})
    site:place("polizei_papierhalter", {x = 8.162, z = back + 1.069, yaw = 90, lift = 0.685})
    site:place("krankenhaus_haltegriff", {x = 8.162, z = back + 0.502, yaw = 90, lift = 0.806})
    site:place("polizei_waschbecken", {x = 11.84, z = back + 0.293, lift = floor})
    site:place("polizei_spiegel", {x = 11.84, z = back + 0.041, lift = 1.189})
    site:place("krankenhaus_spender", {x = 12.509, z = back + 0.028, lift = 1.31})
    site:place("autohaus_treteimer", {x = 12.64, z = back + 0.32, lift = floor})
    site:place("motel_handtuchhalter", {x = 10.96, z = back + 0.041, lift = 1.639})
    site:place("shop_waschhinweis", {x = 8.154, z = back + 3.218, yaw = 90, lift = 1.286})
end

local function doorway(site, x, z, side, sign)
    local pose = {x = x, z = z, lift = 0.014, yaw = 90 * side}
    Doors.place(site, "baudi_haus_schiebetuer", pose, 1.484 * side)
    site:place("baudi_haus_" .. sign, {x = x + 0.131 * side, z = z, lift = 2.682, yaw = pose.yaw})
end

return function(site, floor)
    seating(site.world, {"polizei_wc", "polizei_stuhl", "polizei_drehstuhl", "polizei_wartebank",
                         "polizei_umkleidebank"})
    site:place("baudi_haus_nebenraum", {x = 15, z = -33})
    doorway(site, 13.5, -35.7, 1, "kunden_wc")
    doorway(site, 13.5, -41.1, 1, "team_wc")
    doorway(site, 16.5, -38.4, -1, "buero")
    site:place("baudi_haus_schriftzug", {x = 15, z = -43.59, lift = 1.884, scale = 0.216})
    site:place("krankenhaus_gruenpflanze", {x = 15.94, z = -42.956, lift = floor})
    washroom(site, -38.28, floor)
    washroom(site, -43.68, floor)
    office(site, floor)
end
