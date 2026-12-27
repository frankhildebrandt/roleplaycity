-- Local origin at the main threshold. +Z points out, +X towards the side entrance.
local seating = require("games.linden.placements.krankenhaus_sitze")
local hall, room, paving = 0.012, 0.017, 0.008

local function building(site)
    -- Keep the silhouette and its sign together when the camera moves away.
    local function structure(id, offset)
        local model = site.world.library[id] or site.world:define(id, {})
        model.range = model.range or 550
        site:place(id, offset)
    end
    structure("krankenhaus_haus", {})
    structure("krankenhaus_dach", {lift = 3.64})
    structure("krankenhaus_vorplatz", {})
    structure("krankenhaus_vordach", {})
    structure("krankenhaus_schriftzug", {z = 3.3, lift = 3.14})
    structure("krankenhaus_emblem", {z = 0.53, lift = 4.93})
    site:place("krankenhaus_wegweiser", {x = 4.12, z = 2.85, lift = paving, yaw = -12})
    site:row("bank", {x = -6.45, z = 2.17, lift = paving, dx = 12.9, count = 2})
    for _, x in ipairs({-8.51, -4.25, 4.25, 8.51}) do
        site:place("krankenhaus_blumenkasten", {x = x, z = 1.05, lift = paving})
    end
    site:place("krankenhaus_schild_untersuchung", {x = -4.02, z = -5.98, lift = 2.87})
    site:place("krankenhaus_schild_zimmer", {x = 4.02, z = -5.98, lift = 2.87})
    site:place("krankenhaus_schild_warten", {x = -6.72, z = -5.98, lift = 2.25})
    site:place("krankenhaus_schild_ausgang", {x = 8.49, z = -3.12, yaw = -90, lift = 2.93})
end

local function reception(site)
    local worktop = hall + 0.805
    site:place("krankenhaus_empfang", {z = -3.4, lift = hall})
    site:place("krankenhaus_schild_empfang", {z = -2.888, lift = hall + 0.429})
    site:place("krankenhaus_bild", {z = -5.98, lift = 2.19, scale = 1.49})
    site:place("krankenhaus_uhr", {x = -1.97, z = -5.98, lift = 2.34})
    site:place("krankenhaus_bildschirm", {x = -0.69, z = -3.52, lift = worktop, yaw = 173})
    site:place("krankenhaus_tastatur", {x = -0.69, z = -3.756, lift = worktop, yaw = 180})
    site:place("krankenhaus_hocker", {x = -0.69, z = -5.28, lift = hall})
    site:place("krankenhaus_klingel", {x = 0.58, z = -3.12, lift = hall + 1.083})
    site:place("krankenhaus_blumen", {x = -1.73, z = -3.18, lift = hall + 1.083})
    site:place("krankenhaus_klemmbrett", {x = 1.52, z = -3.2, lift = worktop, yaw = 12})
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
    site:place("krankenhaus_wasserspender", {x = 7.79, z = -0.75, lift = hall, yaw = -151})
    site:place("krankenhaus_gruenpflanze", {x = -8.05, z = -4.53, lift = hall, yaw = 90})
    site:place("krankenhaus_gruenpflanze", {x = 7.98, z = -5.14, lift = hall, yaw = 90})
    site:row("krankenhaus_gruenpflanze", {x = -4.77, z = -0.83, lift = hall, count = 2, dx = 9.54})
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

-- The optional client callback follows the actual lamp instances, including group rotation.
local function lighting(site)
    local lamps = {}
    for _, z in ipairs({-2.75, -8.94}) do
        for _, x in ipairs({-6.15, -2.05, 2.05, 6.15}) do
            lamps[#lamps + 1] = site:place("krankenhaus_leuchte", {x = x, z = z, lift = 3.64})
        end
    end
    return function(renderer)
        for _, lamp in ipairs(lamps) do
            renderer:light(lamp.x, lamp.y - 0.61, lamp.z, 5.26, 0xffcc88, 0.58)
        end
    end
end

return function(objects, origin)
    seating(objects, true)
    local site = objects:group(origin or {x = 0, z = 0})
    building(site)
    reception(site)
    waiting(site)
    examination(site)
    ward(site)
    return site, lighting(site)
end
