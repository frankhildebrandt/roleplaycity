local Stations = require("games.linden.island.stations")
local Parts = require("games.linden.island.station_parts")
local B = require("games.linden.scenery.stations.brand")
local Paint = require("games.linden.scenery.traces.paint")
local Foliage = require("games.linden.scenery.nature.foliage")
local M = require("games.linden.scenery.materials")
local Mast = {}
local grass = M.palette(M.leaves, {0x365735, 0x66823f, 0x8caa53, 0xb5b859})
local rates = {
    {key = "petrol", name = "BENZIN", unit = "ct / L", color = B.warm},
    {key = "diesel", name = "DIESEL", unit = "ct / L", color = B.pearl},
    {key = "electric", name = "STROM", unit = "ct / kWh", color = B.glow},
}

local function display(k)
    B.mark(k, 0, 7.7, 0.331, 1.21)
    for i, rate in ipairs(rates) do
        local y = 6.62-i*1.04
        Paint.face(k, 0, y, 0.331, 2.92, 0.95, 0x091f2a)
        Paint.face(k, -1.38, y, 0.342, 0.059, 0.73, rate.color)
        B.digits(k, Stations.prices[rate.key], 0.68, y, 0.35, 0.617, rate.color)
    end
    Paint.face(k, 0, 2.49, 0.334, 2.91, 0.85, B.teal)
end

-- Two raised beds sit on the same shallow footing as the sign, above the camber.
local function planter(k)
    k:box(0,0.431,0.923, 3.12,0.284,1.064,M.concrete+0xb6b8a9)
    k:box(0,0.575,0.923, 2.935,0.042,0.876,M.soil+0x644539)
    k:box(0,0.404,1.457, 2.89,0.064,0.017,B.warm)
    for i = -3, 3 do
        local a = k:at(i*0.403,0.746,0.952+0.117*math.sin(4*i))
        local h = 0.243+0.074*(i%3)
        Foliage.tuft(k.g,a.x,a.y,a.z,0.331,h,i,grass,2+i%2,7,true)
        if k.detail == 0 then Foliage.spray(k.g,a.x,a.y,a.z,0.395,h*1.35,i,grass,3,14) end
    end
end

-- The two aluminium rails continue above the price board like the stems of a boat.
function Mast.draw(k, p)
    k:box(0, 0.11, 0, p.w, 0.39, p.d, 0x26798380)
    k:box(0, 5.2, 0, 3.08, 6.59, 0.64, B.ink)
    for s = -1, 1, 2 do
        k:box(s*1.54, 4.31, 0, 0.17, 8.58, 0.71, B.teal)
        k:box(s*1.54, 8.29, 0, 0.18, 0.49, 0.73, B.warm)
        local face = k:at(0,0,0,s == 1 and 0 or 180)
        if k.detail < 3 then display(face) end
        if k.detail < 2 then planter(face) end
    end
    if k.detail > 1 then return end
    k:box(0, 6.21, 0, 2.93, 0.052, 0.691, B.glow)
    k:box(0, 1.89, 0, 3.1, 0.097, 0.75, B.warm)
    for i = -4, 4 do
        k:box(i*0.32, 1.08, 0, 0.144, 1.58, 0.43, B.wood, -19)
    end
end

function Mast.label(sign)
    for side = -1, 1, 2 do
        local angle = side == 1 and 0 or 180
        local function line(text, x, y, size, color)
            sign(text, Parts.mast+x*side, y, 0.362*side, size, angle, color)
        end
        line("FJORDFUNKE", 0, 6.66, 0.446, B.ice)
        for i, rate in ipairs(rates) do
            local y = 6.62-i*1.04
            line(rate.name, -0.702, y+0.14, 0.263, B.ice)
            line(rate.unit, -0.702, y-0.177, 0.201, 0xa2c3c4)
        end
        line("24 h  ·  SERVICE", 0, 2.49, 0.347, B.ice)
    end
end

return Mast
