local Doors = require("games.linden.placements.schiebetueren")
local cabins = require("games.linden.placements.mode.haus.kabinen")
local floor = 0.012

local function seats(objects)
    for id, z in pairs({polizei_wc = 0.116, polizei_drehstuhl = 0.0725, autohaus_sessel = 0.0725,
                       mode_haus_bank = 0.04}) do
        local shape = objects.library[id] or objects:define(id, {})
        shape.seats = shape.seats or {{z = z}}
    end
end

local function office(site)
    local top = floor + 0.761
    site:place("polizei_schreibtisch", {x = 4.86, z = -15.36, lift = floor})
    site:place("polizei_drehstuhl", {x = 4.86, z = -16.34, lift = floor})
    site:place("autohaus_sessel", {x = 5.34, z = -14.27, yaw = 180, lift = floor})
    site:place("polizei_notebook", {x = 4.86, z = -15.38, yaw = 180, lift = top})
    site:place("polizei_schreibtischlampe", {x = 5.58, z = -15.12, yaw = -144, lift = top})
    site:place("polizei_becher", {x = 5.26, z = -15.53, lift = top})
    site:place("polizei_akten", {x = 4.31, z = -15.37, yaw = -12, lift = top})
    site:place("polizei_regal", {x = 3.28, z = -17.51, lift = floor})
    for row, count in ipairs({5, 3, 5, 4}) do
        for i = 1, count do
            site:place("polizei_ordner", {x = 2.64 + i * 0.105, z = -17.5, lift = floor + 0.19 + (row - 1) * 0.42})
        end
    end
    site:place("krankenhaus_gruenpflanze", {x = 6.12, z = -17.15, lift = floor})
    site:place("mode_haus_muster", {x = 2.35, z = -15.37, yaw = 90, lift = 1.17})
    site:place("polizei_wanduhr", {x = 4.87, z = -17.735, lift = 1.67, scale = 0.84})
end

-- Leave a clear approach to both the basin and the seat in each private washroom.
local function washroom(site, x)
    site:place("polizei_wc", {x = x - 0.59, z = -17.32, lift = floor})
    site:place("polizei_papierhalter", {x = x - 1.395, z = -16.84, yaw = 90, lift = 0.67})
    site:place("polizei_waschbecken", {x = x + 1.12, z = -14.47, yaw = -90, lift = floor})
    site:place("polizei_spiegel", {x = x + 1.395, z = -14.47, yaw = -90, lift = 1.19})
    site:place("krankenhaus_spender", {x = x + 1.395, z = -15.05, yaw = -90, lift = 1.37})
    site:place("motel_handtuchhalter", {x = x + 1.395, z = -13.6, yaw = -90, lift = 1.36})
    site:place("autohaus_treteimer", {x = x + 1.155, z = -15.35, yaw = -90, lift = floor})
end

local function booth(site, cabin, artwork)
    local x = cabin.x
    site:place("mode_haus_matte", {x = x, z = cabin.z, lift = floor})
    site:place("mode_haus_spiegel", {x = x, z = -17.734, lift = 0.11})
    site:place("mode_haus_bank", {x = x - 1.115, z = -16.94, yaw = 90, lift = floor})
    site:place("mode_haus_haken", {x = x + 1.41, z = -14.71, yaw = -90, lift = 1.51})
    site:place(artwork, {x = x - 1.418, z = -16.55, yaw = 90, lift = 1.34})
end

-- The office and staff doors slide left. The other four slide right into the wall.
return function(site, style, lamp)
    seats(site.world)
    local function room(x, sign)
        local panel = {x = x, z = -12.64, lift = floor, yaw = x < 2 and 0 or 180}
        Doors.place(site, "mode_haus_tuer_" .. style, panel, 1.24)
        site:place("mode_haus_schild_" .. sign, {x = x, z = -12.49, lift = 2.525})
        lamp("raumlicht", x, -15.25, 2.98, 4.26, 0.44)
    end
    room(-8.25, "kunden")
    washroom(site, -8.25)
    local artwork = "mode_haus_bild_" .. style
    site:place(artwork, {x = 2.625, z = -12.529, lift = 1.33})
    for i, cabin in ipairs(cabins) do
        room(cabin.x, "kabine_" .. i)
        booth(site, cabin, artwork)
    end
    room(4.5, "buero")
    office(site)
    room(8.25, "team")
    washroom(site, 8.25)
end
