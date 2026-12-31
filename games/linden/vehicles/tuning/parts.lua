local Setting = require("games.linden.vehicles.tuning.setting")

-- Every part a workshop fits, with its price in cents and its effect on the drive. The first choice of a part is always
-- the factory one. Keep the order, since saved garages store the position in the list, and append new choices.
--
-- torque and top   share added to the engine torque, at any speed and towards the redline
-- boost and lag    share a charger adds and the seconds it takes to build up. No lag means driven by the crankshaft
-- shift and final  share added to the shift time and to the axle ratio
-- charge and watts seconds of nitrous oxide and the power it adds
-- brake            share added to the brakes
-- grip, bite, wet  share added to the grip of all tyres, of the rear ones and in the rain
-- lever and stiff  share added to the height of the centre of mass and to springs and dampers. Drop is in metres
-- front, rear      downforce areas and drag area in square metres
-- mass             kilograms
-- loud             share added to the engine sound
local Parts = {
    motor = {{name = "Serie"}, {name = "Sport", price = 25000, torque = 0.16}, {name = "Rennsport", price = 50000, torque = 0.32}},
    brakes = {{name = "Serie"}, {name = "Sport", price = 16000, brake = 0.14}, {name = "Rennsport", price = 32000, brake = 0.28}},
    chip = {
        {name = "Serie"}, {name = "Straße", price = 18000, torque = 0.05},
        {name = "Rennstrecke", price = 42000, torque = 0.08, top = 0.06},
    },
    charger = {
        {name = "Ohne"}, {name = "Turbo, klein", price = 48000, boost = 0.22, lag = 0.45, mass = 14},
        {name = "Turbo, groß", price = 86000, boost = 0.44, lag = 1.3, mass = 22},
        {name = "Kompressor", price = 72000, boost = 0.27, mass = 28},
        {name = "Turbo + Kompressor", price = 145000, boost = 0.50, lag = 0.3, mass = 48},
    },
    exhaust = {
        {name = "Serie"}, {name = "Sport", price = 14000, top = 0.04, mass = -4, loud = 0.2},
        {name = "Rennanlage", price = 29000, top = 0.07, mass = -9, loud = 0.45},
        {name = "Titan, doppelt", price = 54000, top = 0.09, mass = -14, loud = 0.35},
    },
    gearbox = {
        {name = "Serie"}, {name = "Sport", price = 26000, shift = -0.45}, {name = "Sequenziell", price = 68000, shift = -0.78},
    },
    gearing = {{name = "Serie"}, {name = "Kurz", price = 12000, final = 0.12}, {name = "Lang", price = 12000, final = -0.10}},
    nitro = {
        {name = "Ohne"}, {name = "Eine Flasche", price = 38000, charge = 4, watts = 55000, mass = 12},
        {name = "Zwei Flaschen", price = 64000, charge = 8, watts = 55000, mass = 22},
        {name = "Direkt", price = 98000, charge = 6, watts = 105000, mass = 18},
    },
    tyres = {
        {name = "Serie"}, {name = "Sport", price = 16000, grip = 0.06},
        {name = "Semislick", price = 34000, grip = 0.13, wet = -0.24}, {name = "Regen", price = 18000, grip = -0.02, wet = 0.11},
        {name = "Drift", price = 21000, grip = 0.03, bite = -0.13},
    },
    strut = {
        {name = "Serie"}, {name = "Sport", price = 24000, lever = -0.10, stiff = 0.25, drop = 0.02},
        {name = "Gewinde", price = 52000, lever = -0.18, stiff = 0.5, drop = 0.035},
    },
    spoiler = {
        {name = "Ohne"}, {name = "Abrisskante", price = 9000, rear = 0.05, drag = 0.005},
        {name = "Entenbürzel", price = 14000, rear = 0.09, drag = 0.01, mass = 3},
        {name = "Heckflügel", price = 28000, rear = 0.18, drag = 0.025, mass = 6},
        {name = "Rennflügel", price = 46000, rear = 0.36, drag = 0.05, mass = 8},
        {name = "Schwanenhals", price = 72000, rear = 0.44, drag = 0.055, mass = 7},
    },
    kit = {
        {name = "Serie"}, {name = "Straße", price = 32000, front = 0.09, rear = 0.03, mass = 6},
        {name = "Breitbau", price = 78000, front = 0.13, rear = 0.04, grip = 0.04, drag = 0.03, mass = 16},
        {name = "Leichtbau", price = 96000, front = 0.06, mass = -85},
    },
    glow = {
        {name = "Weiß", color = 0xf4f7ff}, {name = "Rot", color = 0xff1018}, {name = "Orange", color = 0xff5a08},
        {name = "Gelb", color = 0xffc400}, {name = "Grün", color = 0x14ff2c}, {name = "Türkis", color = 0x00ffa8},
        {name = "Cyan", color = 0x00b4ff}, {name = "Blau", color = 0x1038ff}, {name = "Violett", color = 0x6a14ff},
        {name = "Magenta", color = 0xff10b8}, {name = "Pink", color = 0xff4c94}, {name = "Warmweiß", color = 0xffd9a0},
    },
    pulse = {{name = "Aus"}, {name = "Dauerlicht", price = 6500}, {name = "Atmen", price = 8500}, {name = "Lauflicht", price = 9500}},
}

-- Parts that need exhaust gas or fuel to burn.
Parts.combustion = {charger = true, exhaust = true, nitro = true, gearbox = true}

function Parts.names(key)
    local names = {}
    for i, choice in ipairs(Parts[key]) do names[i] = choice.name end
    return names
end

-- Add up the effects of all fitted parts and of the fine tuning. Missing effects count as zero.
function Parts.sum(fit)
    local total = setmetatable({}, {__index = function() return 0 end})
    for key, choice in pairs(fit or {}) do
        local part = Parts[key] and Parts[key][choice + 1]
        for effect, value in pairs(part or {}) do
            if effect ~= "name" and effect ~= "price" and effect ~= "color" then total[effect] = total[effect] + value end
        end
    end
    Setting.mix(total, fit or {})
    return total
end

return Parts
