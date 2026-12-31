local C = require("games.linden.scenery.traces.palette")
local Fittings = require("games.linden.scenery.traces.fittings")
local ring = require("games.linden.scenery.traces.ring")
local faded = require("games.linden.scenery.materials").sand
local M = {}

-- A dirty waterline fades into the sun-bleached paint. Adjacent faces share the same tint.
local function grime(x,y,z)
    local wet = math.min(1,math.max(0,0.89-5.3*y+0.18*math.sin(19*x-9*z)))
    return math.floor(29*wet)*0x010101
end

local function weathered(k)
    if not (k.g and k.g.vertexColors) then return k end
    local skin = {}
    function skin:tri(x,y,z, u,v,w, a,b,c,color)
        local tint = k.g:vertexColors(color-grime(x,y,z),color-grime(u,v,w),color-grime(a,b,c))
        k:tri(x,y,z, u,v,w, a,b,c,tint)
    end
    return skin
end

local fender = {
    {0.039,-0.269,C.navy}, {0.09,-0.239,faded+C.blue}, {0.114,-0.188,faded+0xe1d6b7},
    {0.114,0.158,faded+C.blue}, {0.09,0.209,C.navy}, {0.039,0.239,C.navy}, {0,0.239},
}

-- One eye carries a length of line. Scuffs follow the flat between two meridians.
function M.fender(k)
    Fittings.roll(weathered(k),0.114,fender,12)
    Fittings.eye(k,-0.302,0.114,0, 0.046,0.013,C.navy)
    Fittings.eye(k,0.272,0.114,0, 0.046,0.013,C.navy)
    k:cord(0.012,C.rope,{0.275,0.114,-0.036, 0.275,0.114,0.036, 0.338,0.012,0.072, 0.291,0.012,0.179})
    local rub = Fittings.shade(k,0xb7aa8d,0xcac1ab,0x897d6d,0xe0d5b9)
    k:tri(-0.16,0.131,0.112, -0.048,0.137,0.11, 0.038,0.159,0.104,rub)
    k:tri(-0.062,0.13,0.113, 0.033,0.133,0.112, 0.063,0.142,0.109,rub)
end

local buoy = {
    {0.114,0,faded+0x913b2c}, {0.166,0.057,faded+0xb94630}, {0.191,0.142,faded+0xddd2af},
    {0.189,0.211,faded+0xd85e42}, {0.146,0.286,faded+0xe57050}, {0.074,0.344,C.red},
    {0.035,0.354,C.iron}, {0,0.354},
}

function M.spierboje(k)
    local near = k.detail == 0
    ring(near and weathered(k) or k,buoy,near and 12 or 7)
    k:post(0,0.354,0, 0.026,0.448,C.iron,0.018,6)
    if near then
        Fittings.eye(k,0.068,0.364,0.065, 0.043,0.011,C.zinc)
        local wear = Fittings.shade(k,0x92624b,0xb65a43,0x965c44,0xdac6a0)
        k:tri(0.014,0.141,0.19, 0.082,0.143,0.171, 0.033,0.164,0.184,wear)
        k:tri(0.056,0.164,0.178, 0.071,0.159,0.174, 0.068,0.172,0.175,wear)
    end
    local function pennant()
        for s = -1, 1, 2 do
            local y,h = 0.722+s*0.079,0.72+s*0.036
            k:tri(0,y,0, 0,1.444-y,0, 0.109,1.44-h,0.029,C.yellow)
            k:tri(0,y,0, 0.109,1.44-h,0.029, 0.109,h,0.029,C.yellow)
            k:tri(0.109,h,0.029, 0.109,1.44-h,0.029, 0.212,0.716,-0.013,C.ochre)
        end
    end
    if k.g.flag then k:flag(0,0,pennant) else pennant() end
end

return M
