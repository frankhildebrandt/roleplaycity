-- The conference table uses three standard two-metre bays with 7 + 7 + 1 seats.
local Furniture = require("games.linden.placements.polizei.moebel")

local function tablePlaces(site, x, z)
    site:row("polizei_besprechungstisch", {x = x, z = z - 2.12, count = 3, dz = 2.12})
    for _, side in ipairs({-1, 1}) do
        site:row("polizei_stuhl", {x = x + 1.06*side, z = z - 2.70, count = 7, dz = .9, yaw = -side*90})
        for i = -3, 3 do
            local y = z + .9*i
            site:place("polizei_formular", {x = x + side*.349, z = y, lift = .761, yaw = 90*side + i})
            site:place("polizei_becher", {x = x + side*.262, z = y + side*.279, lift = .761, yaw = 83*side})
        end
    end
    site:place("polizei_stuhl", {x = x, z = z - 3.658})
    site:place("polizei_notebook", {x = x, z = z - 2.944, lift = .761, yaw = 180})
    site:place("polizei_aufnahmegeraet", {x = x, z = z + .177, lift = .761})
end

local function briefing(site)
    site:place("polizei_besprechung", {x = -2.352, z = -2.76, yaw = -90, lift = 2.64})
    tablePlaces(site, 2.66, -5.548)
    site:place("polizei_lagebild", {x = 2.66, z = -.126, lift = 1.216, yaw = 180})
    site:place("polizei_pinnwand", {x = -2.139, z = -6.89, lift = 1.41, yaw = 90})
    site:place("polizei_wanduhr", {x = -2.139, z = -4.81, lift = 1.95, yaw = 90})
    Furniture.archive(site, -.977, -10.68, 0)
    Furniture.plant(site, 6.93, -10.26)
    Furniture.plant(site, -.935, -.993, true)
    for _, x in ipairs({.728, 4.592}) do
        site:row("polizei_deckenlicht", {x = x, z = -2.1, count = 3, dz = -3.53, lift = Furniture.upperLamp})
    end
end

local function office(site)
    site:place("polizei_leitung", {x = -3.27, z = -5.948, lift = 2.64})
    Furniture.desk(site, -5.078, -8.632, 180, true)
    site:place("polizei_tischschild", {x = -5.21, z = -8.281, lift = .761})
    Furniture.archive(site, -6.431, -6.452, 180)
    site:place("polizei_revierkarte", {x = -2.363, z = -8.875, lift = 1.32, yaw = -90})
    site:place("polizei_wanduhr", {x = -4.851, z = -6.16, lift = 1.91, yaw = 180})
    site:place("polizei_deckenlicht", {x = -5.1, z = -8.535, lift = Furniture.upperLamp})
    Furniture.plant(site, -7.016, -10.391)
    Furniture.plant(site, -3.031, -10.413, true)
end

return function(site)
    site:place("polizei_leitungsetage", {})
    site:place("polizei_wanduhr", {z = .862, lift = .833, scale = 2.69})
    site:place("polizei_fuehrung", {x = -5.171, z = -1.65, lift = .484})
    site:place("polizei_deckenlicht", {x = -3.169, z = -3.695, lift = Furniture.upperLamp})
    briefing(site)
    office(site)
end
