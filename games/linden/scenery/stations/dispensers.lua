local Stations = require("games.linden.island.stations")
local B = require("games.linden.scenery.stations.brand")
local Paint = require("games.linden.scenery.traces.paint")
local Dispensers = {}
local rubber, chrome = 0x182528, 0xabb7b0

local function keypad(k, x, y, z)
    k:box(x,y,z, 0.167,0.228,0.047, B.black)
    Paint.face(k,x,y+0.07,z+0.026, 0.121,0.044, B.glow)
    for i = -1, 1 do
        for j = -1, 1 do
            Paint.face(k,x+i*0.042,y+j*0.035-0.032,z+0.027, 0.031,0.025, j == -1 and B.fuel or chrome)
        end
    end
end

-- A hanging hose returns to the pistol in its open holster, below the price screen.
local function nozzle(k, color)
    k:cord(0.032,rubber,{
        0.48,1.94,0.17, 0.64,1.96,0.17, 0.759,1.843,0.166, 0.794,1.5,0.181,
        0.773,0.59,0.22, 0.723,0.37,0.247, 0.643,0.246,0.291, 0.523,0.21,0.362,
        0.41,0.299,0.396, 0.378,0.47,0.426, 0.429,0.912,0.44,
    })
    k:box(0.398,1.166,0.34, 0.204,0.595,0.132,B.black)
    k:rod(0.421,0.898,0.436, 0.483,1.222,0.448, 0.044,chrome,6)
    k:rod(0.432,0.949,0.436, 0.496,1.228,0.448, 0.072,color,6)
    k:cord(0.017,chrome,{0.429,0.978,0.446, 0.352,1.02,0.47, 0.365,1.198,0.46, 0.465,1.216,0.45})
    k:rod(0.489,1.201,0.445, 0.379,1.328,0.351, 0.073,color,7)
end

local function pump(k, name, color)
    k:box(0,0.093,0, 1.078,0.186,0.77,B.ink)
    k:box(0,0.554,0, 1.015,0.801,0.672,color)
    k:box(0,1.429,0, 1.004,0.983,0.615,B.ice)
    k:box(0,2.053,0, 1.134,0.298,0.751,B.deep)
    k:box(0,2.204,0, 1.141,0.053,0.774,B.warm)
    if k.detail > 1 then return end
    for _, yaw in ipairs({0, 180}) do
        local face = k:at(0,0,0,yaw)
        face:box(-0.102,1.532,0.313, 0.701,0.523,0.093,B.ink)
        Paint.face(face,-0.099,1.568,0.364, 0.591,0.309,0x0b201e)
        B.digits(face,Stations.prices[name],-0.102,1.568,0.373,0.198,B.warm)
        nozzle(face,color)
        if k.detail == 0 then
            keypad(face,-0.297,1.096,0.338)
            B.mark(face,0,0.56,0.345,0.453)
            Paint.face(face,0.025,1.135,0.316, 0.231,0.038,B.black)
        end
    end
end

function Dispensers.fuel(k)
    pump(k:at(0,0,0.94,90), "petrol", B.fuel)
    pump(k:at(0,0,-0.94,90), "diesel", B.teal)
end

local function cable(k)
    k:cord(0.047,rubber,{
        -0.453,2.086,0.028, -0.66,2.075,0.061, -0.78,1.932,0.087, -0.836,1.582,0.108,
        -0.818,0.645,0.179, -0.763,0.392,0.275, -0.619,0.26,0.374, -0.458,0.248,0.425,
        -0.345,0.383,0.44, -0.31,0.625,0.437,
    })
    k:rod(-0.314,0.602,0.437, -0.207,0.839,0.415, 0.083,B.ink,8)
    k:rod(-0.293,0.65,0.441, -0.213,0.814,0.433, 0.087,B.electric,8)
end

-- Twin arches frame the dark charging sockets. The heavy cable hangs from the crown.
function Dispensers.charger(k)
    k:box(0,0.141,0, 1.187,0.282,0.802,B.deep)
    k:box(0,0.912,0, 1.062,1.374,0.643,B.ice)
    k:box(0,1.418,0, 0.889,0.878,0.68,B.ink)
    for s = -1, 1, 2 do
        k:box(s*0.525,1.172,0, 0.165,1.853,0.742,B.teal)
        k:rod(0,2.237,0, s*0.567,2.024,0, 0.113,B.electric,6)
        k:box(s*0.534,1.192,0, 0.068,1.788,0.757,B.glow)
    end
    if k.detail > 1 then return end
    for _, yaw in ipairs({0,180}) do
        local face = k:at(0,0,0,yaw)
        B.spark(face,0,1.617,0.355,0.341,B.glow)
        B.digits(face,Stations.prices.electric,0,1.261,0.354,0.19,B.glow)
        face:tube(-0.219,0.815,0.318, -0.219,0.815,0.396, 0.116,0.099,9,B.ink)
        cable(face)
        if k.detail == 0 then keypad(face,0.178,0.811,0.343) end
    end
end

function Dispensers.electric(k)
    for s = -1, 1, 2 do Dispensers.charger(k:at(0,0,s*0.951,90)) end
end

function Dispensers.label(sign)
    for s = -1, 1, 2 do
        sign("SUPER 95", -3+s*0.389, 2.209, 0.94, 0.174, s*90, B.ice)
        sign("DIESEL", -3+s*0.389, 2.209, -0.94, 0.174, s*90, B.ice)
    end
end

return Dispensers
