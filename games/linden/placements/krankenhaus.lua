-- Local origin at the main threshold. +Z points out, +X towards the side entrance.
local Lamps = require("games.linden.placements.lamps")
local seating = require("games.linden.placements.seating")
local eastWing = require("games.linden.placements.krankenhaus_ostfluegel")
local hall, room, paving = 0.012, 0.017, 0.008

-- Keep both roofs, the walls and the sign together when the camera moves away.
local function exterior(objects)
    for _, key in ipairs({"haus", "dach", "vorplatz", "vordach", "schriftzug", "emblem",
                          "ostfluegel", "ostdach", "ostweg"}) do
        local id = "krankenhaus_" .. key
        local model = objects.library[id] or objects:define(id, {})
        model.range = model.range or 550
    end
end

local function building(site)
    site:place("krankenhaus_haus", {})
    site:place("krankenhaus_dach", {lift = 3.64})
    site:place("krankenhaus_vorplatz", {})
    site:place("krankenhaus_vordach", {})
    site:place("krankenhaus_schriftzug", {z = 3.3, lift = 3.14})
    site:place("krankenhaus_emblem", {z = 0.53, lift = 4.93})
    site:place("krankenhaus_wegweiser", {x = 4.12, z = 2.85, lift = paving, yaw = -12})
    site:row("bank", {x = -6.45, z = 2.17, lift = paving, dx = 12.9, count = 2})
    for _, x in ipairs({-8.51, -4.25, 4.25}) do
        site:place("krankenhaus_blumenkasten", {x = x, z = 1.05, lift = paving})
    end
    site:place("krankenhaus_blumenkasten", {x = 8.51, z = 1.79, lift = paving})
    site:place("krankenhaus_schild_untersuchung", {x = -4.02, z = -5.98, lift = 2.87})
    site:place("krankenhaus_schild_zimmer", {x = 4.02, z = -5.98, lift = 2.87})
    site:place("krankenhaus_schild_warten", {x = -6.72, z = -5.98, lift = 2.25})
    site:place("krankenhaus_schild_ost", {x = 8.49, z = -3.12, yaw = -90, lift = 2.93})
end

local function reception(site)
    local worktop, counter = hall + 0.805, hall + 1.083
    site:place("krankenhaus_empfang", {z = -3.4, lift = hall})
    site:place("krankenhaus_schild_empfang", {z = -2.888, lift = hall + 0.429})
    site:place("krankenhaus_bild", {z = -5.98, lift = 2.19, scale = 1.49})
    site:place("krankenhaus_uhr", {x = -1.97, z = -5.98, lift = 2.34})
    site:place("krankenhaus_bildschirm", {x = -0.69, z = -3.52, lift = worktop, yaw = 173})
    site:place("krankenhaus_tastatur", {x = -0.69, z = -3.756, lift = worktop, yaw = 180})
    site:place("krankenhaus_hocker", {x = -0.69, z = -5.28, lift = hall})
    site:place("krankenhaus_klingel", {x = 0.58, z = -3.12, lift = counter})
    site:place("krankenhaus_kartenhalter", {x = 0.84, z = -3.09, lift = counter, yaw = -12})
    site:place("krankenhaus_blumen", {x = -1.73, z = -3.18, lift = counter})
    site:place("krankenhaus_klemmbrett", {x = 1.52, z = -3.2, lift = worktop, yaw = 12})
    site:place("krankenhaus_tuchbox", {x = 1.86, z = -3.2, lift = worktop, yaw = -7})
    for _, side in ipairs({-1, 1}) do
        site:place("krankenhaus_spender", {x = side * 2.48, z = -5.95, lift = 1.39})
    end
end

local function waiting(site)
    for _, side in ipairs({-1, 1}) do
        site:row("krankenhaus_wartestuhl", {x = side * 5.69, z = -5.46, lift = hall,
                                          dx = side * 0.83, count = 3})
    end
    site:row("krankenhaus_wartestuhl", {x = -7.84, z = -1.42, lift = hall, dz = -0.86, count = 3, yaw = 90})
    site:place("krankenhaus_tisch", {x = -5.93, z = -2.32, lift = hall})
    site:place("krankenhaus_zeitschrift", {x = -6.03, z = -2.29, lift = hall + 0.5365, yaw = -28})
    site:place("krankenhaus_becher", {x = -5.75, z = -2.4, lift = hall + 0.5365})
    site:place("krankenhaus_bild", {x = 6.59, z = -5.98, lift = 2.00})
    site:place("krankenhaus_wasserspender", {x = 8.06, z = -4.46, lift = hall, yaw = -90})
    site:place("krankenhaus_gruenpflanze", {x = -8.05, z = -4.53, lift = hall, yaw = 90})
    site:place("krankenhaus_gruenpflanze", {x = 7.98, z = -5.14, lift = hall, yaw = 90})
    site:row("krankenhaus_gruenpflanze", {x = -4.77, z = -0.83, lift = hall, count = 2, dx = 9.54})
end

-- The open entrance faces reception. Leave the entire east passage clear beyond the return wall.
local function changing(site)
    site:place("klinik_umkleidewand", {x = 5.78, z = -1.16, yaw = -90, lift = hall})
    site:place("klinik_umkleideschild", {x = 5.72, z = -1.16, yaw = -90, lift = 2.82})
    site:row("polizei_schliessfach", {x = 8.19, z = -.625, yaw = -90, lift = hall, scale = .85,
                                     count = 3, dz = -.50})
    site:place("mode_haus_haken", {x = 6.33, z = -1.96, lift = 1.52, scale = .68})
    site:place("mode_haus_spiegel", {x = 7.31, z = -1.945, lift = .15, scale = .8})
    site:place("krankenhaus_spender", {x = 6.1, z = -2.06, yaw = 180, lift = 1.39})
end

local function examination(site)
    site:place("krankenhaus_liege", {x = -4.87, z = -9.78, lift = room, yaw = -12})
    site:place("krankenhaus_untersuchungslicht", {x = -3.76, z = -10.44, lift = room, yaw = -90})
    site:place("krankenhaus_infusionsstaender", {x = -5.73, z = -10.81, lift = room})
    site:place("krankenhaus_trennwand", {x = -7.12, z = -8.21, lift = room, yaw = 72})
    site:place("krankenhaus_hocker", {x = -3.43, z = -8.13, lift = room, yaw = -90})
    site:row("krankenhaus_schrank", {x = -0.50, z = -9.36, lift = room, dz = -1.25, count = 2, yaw = -90})
    site:place("krankenhaus_waschplatz", {x = -0.53, z = -7.78, lift = room, yaw = -90})
    site:place("krankenhaus_spender", {x = -0.15, z = -8.55, lift = 1.31, yaw = -90})
    site:place("krankenhaus_versorgung", {x = -4.4, z = -12.02, lift = 1.47})
    site:place("krankenhaus_uhr", {x = -4.4, z = -12.02, lift = 2.31})
    local function cart(x, z, yaw, top)
        site:place("krankenhaus_rollwagen", {x = x, z = z, lift = room, yaw = yaw})
        site:place(top, {x = x, z = z, lift = room + 0.9415, yaw = yaw})
    end
    cart(-6.16, -9.65, 17, "krankenhaus_monitor")
    cart(-3.35, -9.29, -17, "krankenhaus_schale")
end

local function ward(site)
    site:place("krankenhaus_trennwand", {x = 4.43, z = -10.55, lift = room, yaw = 90})
    for _, side in ipairs({-1, 1}) do
        local x = 4.43 + side * 2.13
        site:place("krankenhaus_bett", {x = x, z = -10.57, lift = room})
        site:place("krankenhaus_kissen", {x = x, z = -11.31, lift = room + 0.7605})
        site:place("krankenhaus_versorgung", {x = x, z = -12.02, lift = 1.47})
        site:place("krankenhaus_infusionsstaender", {x = x - side * 0.95, z = -11.07, lift = room})
        site:place("krankenhaus_nachttisch", {x = x + side * 1.08, z = -11.32, lift = room})
        site:place("krankenhaus_wartestuhl", {x = x + side * 1.15, z = -7.67, lift = room, yaw = -90 * side})
    end
    site:place("krankenhaus_monitor", {x = 1.22, z = -11.32, lift = room + 0.7965, yaw = 11})
    site:place("krankenhaus_blumen", {x = 7.72, z = -11.38, lift = room + 0.7965, yaw = 120})
    site:place("krankenhaus_becher", {x = 7.50, z = -11.20, lift = room + 0.7965})
    site:place("krankenhaus_bild", {x = 0.14, z = -8.24, yaw = 90, lift = 2.01})
end

local function lighting(site, wing)
    local lamps = {}
    local function column(group, x, front, back)
        for _, z in ipairs({front, back}) do
            local item = group:place("krankenhaus_leuchte", {x = x, z = z, lift = 3.64})
            lamps[#lamps + 1] = {x = item.x, y = item.y - 0.61, z = item.z, radius = 5.26, power = 0.58}
        end
    end
    for _, x in ipairs({-6.15, -2.05, 2.05, 6.15}) do column(site, x, -2.75, -8.94) end
    column(wing, 3.04, 2.63, -2.63)
    return Lamps.all(lamps, 0xffcc88)
end

return function(objects, origin)
    seating(objects, {"krankenhaus_wartestuhl", "krankenhaus_hocker", "bank"})
    exterior(objects)
    local site = objects:group(origin or {x = 0, z = 0})
    building(site)
    reception(site)
    waiting(site)
    examination(site)
    ward(site)
    local wing = eastWing(site)
    changing(site)
    return site, lighting(site, wing)
end
