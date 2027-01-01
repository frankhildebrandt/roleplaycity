local M = require("games.linden.scenery.materials")
local C = require("games.linden.scenery.traces.palette")
local Cargo = require("games.linden.scenery.traces.models.cargo")
local Fishery = require("games.linden.scenery.traces.models.fishery")
local Rigging = require("games.linden.scenery.traces.models.rigging")
local Harbour = require("games.linden.scenery.city.harbour")
local Freight = {}
local iron, red = M.iron + 0x2c3638, M.iron + 0x7d3529
local wood, pine, leather = M.planks + 0x8a6644, M.planks + 0xa5835b, 0x6b4630
local canvas = M.wool + 0xa89c83
local axle, wheel, deck = 0.82, 0.4, 0.84

local function rolling(k, x, z)
    k:loop(x, wheel + 0.02, z, wheel, wheel, 0.026, iron, true, k.detail == 0 and 16 or 8)
    if k.detail > 1 then return end
    k:rod(x, wheel + 0.02, z - 0.06, x, wheel + 0.02, z + 0.06, 0.055, iron, 8)
    for i = 0, 3 do
        local a = i * math.pi / 4 + x
        local dx, dy = wheel * math.cos(a), wheel * math.sin(a)
        k:rod(x - dx, wheel + 0.02 - dy, z, x + dx, wheel + 0.02 + dy, z, 0.019, red, 4)
    end
end

-- A rack of slats at either end keeps the luggage on the deck.
local function rack(k, x)
    for s = -1, 1, 2 do k:box(x, deck + 0.42, s * 0.4, 0.05, 0.84, 0.07, red) end
    for i = 1, 4 do k:box(x, deck + i * 0.19, 0, 0.034, 0.06, 0.94, red) end
end

local function trunk(k, x, y, z, w, h, d, angle, color)
    local f = k:at(x, y, z, angle)
    f:bevel(0, h / 2, 0, w, h, d, color, 0.03, nil, true)
    if k.detail > 0 then return end
    for s = -1, 1, 2 do f:box(s * w * 0.28, h / 2, 0, 0.045, h + 0.012, d + 0.012, M.wear + 0x4f3827) end
    f:box(0, h * 0.66, d / 2 + 0.008, 0.06, 0.07, 0.02, C.ochre)
    f:cord(0.011, C.coal, {-0.09, h * 0.5, d / 2, -0.06, h * 0.44, d / 2 + 0.03, 0.06, h * 0.44, d / 2 + 0.03, 0.09, h * 0.5, d / 2})
end

-- The old baggage wagon of the line, still loaded from the last crossing. Local +X points along the drawbar.
function Freight.wagon(k)
    k:bevel(0, deck, 0, 2.3, 0.08, 1, wood, 0.012)
    for s = -1, 1, 2 do
        k:box(0, deck - 0.1, s * 0.34, 2.2, 0.12, 0.07, red)
        k:rod(s * axle, wheel + 0.02, -0.56, s * axle, wheel + 0.02, 0.56, 0.03, iron, 6)
        k:box(s * axle, 0.6, 0, 0.12, 0.3, 0.72, red)
        rolling(k, s * axle, 0.56)
        rolling(k, s * axle, -0.56)
        rack(k, s * 1.12)
    end
    trunk(k, -0.56, deck + 0.04, -0.04, 0.9, 0.5, 0.56, 3, M.wear + 0x2f4a47)
    trunk(k, 0.38, deck + 0.04, 0.14, 0.72, 0.44, 0.3, -5, M.wear + leather)
    trunk(k, 0.46, deck + 0.04, -0.24, 0.64, 0.5, 0.26, 4, M.wear + 0x5a2d2c)
    if k.detail > 1 then return end
    trunk(k, -0.52, deck + 0.54, -0.02, 0.62, 0.2, 0.42, -12, M.wear + 0x8a6a45)
    k:ball(0.93, deck + 0.24, 0, 0.17, canvas, 0.22)
    k:rod(axle + 0.1, wheel, 0, 1.66, 0.96, 0, 0.022, iron, 6)
    k:rod(1.66, 0.96, -0.17, 1.66, 0.96, 0.17, 0.024, iron, 6)
end

-- Crates, ice and a few traps wait along the wall for the next boat.
function Freight.catch(k)
    Harbour.cargo(k, {kind = "ice"})
    if k.detail > 1 then return end
    Fishery.hummerkorb(k:at(1.52, 0, 0.02, 7))
    Fishery.hummerkorb(k:at(1.5, 0.39, -0.02, -5))
    if k.detail > 0 then return end
    Fishery.hummerkorb(k:at(2.34, 0, 0.06, 84))
    Rigging.tauschnecke(k:at(2.3, 0, 0.92))
end

function Freight.barrow(k)
    Cargo.sackkarre(k)
    Cargo.frachtplombe(k:at(0, 0.04, 0.26))
end

return Freight
