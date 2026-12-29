local M = require("games.linden.scenery.materials")
local oak, roof, brass = M.planks+0x604536, M.roof+0x374b56, 0xcb994a
local stone = M.plaster+0xe2d2ad

-- A slipped ridge and a bell frame leaning seaward leave the nave upright and walkable.
local function gable(k)
    for s = -1, 1, 2 do
        local z = -0.46+5.23*s
        k:tri(-3.78*s,3.54,z, 3.78*s,3.54,z, 0.634,7.602,z,stone)
        k:tri(3.78*s,3.54,z, -3.78*s,3.54,z, 0.634,7.602,z,stone)
        local span = 4.174-0.634*s
        local pitch = -s*math.atan2(4.36, span)
        local length = math.sqrt(span*span+4.36^2)
        k:box(0.634+s*span/2,5.468,-0.46, length+0.12,0.203,11.67,roof,pitch)
        if k.detail < 2 then
            k:box(0.634+s*span/2,5.471,5.386, length+0.266,0.281,0.158,oak,pitch)
            k:box(s*4.07,3.401,-0.455, 0.249,0.313,11.741,oak)
            k:box(s*2.37,4.14,4.758, 0.16,1.254,0.138,oak,0.086*s)
        end
    end
    k:box(0.645,7.693,-0.466, 0.256,0.243,11.84,oak)
end

local function spire(k)
    k:box(0.741,7.43,2.4, 2.13,1.949,2.21,M.planks+0x825c40, -0.083)
    k:box(0.903,8.314,2.4, 2.49,0.213,2.49,roof,-0.029)
    k:box(1.134,10.43,2.4, 2.69,0.213,2.69,oak,-0.044)
    for s = -1, 1, 2 do
        local x, z = 1.35*s, 1.35*s
        k:tri(1.16-x,10.491,2.4+z, 1.16+x,10.491,2.4+z, 1.873,13.986,2.4,roof)
        k:tri(1.16+x,10.491,2.4+z, 1.16+x,10.491,2.4-z, 1.873,13.986,2.4,roof)
        for t = -1, 1, 2 do
            k:box(1.027+s*0.976,9.349,2.4+t*0.973, 0.168,2.167,0.183,oak,-0.111)
        end
    end
    k:box(1.981,14.438,2.4, 0.123,1.391,0.132,brass,-0.147)
    k:box(2.015,14.659,2.4, 0.817,0.113,0.119,brass,-0.153)
    if k.detail == 3 then return end
    local n = k.detail == 0 and 12 or 7
    k:box(1.078,10.083,2.4, 2.1,0.18,0.22,oak)
    k:tube(1.023,8.94,2.4, 1.023,10.14,2.4, 0.53,0.229,n,brass)
    k:tube(1.023,8.85,2.4, 1.023,9.14,2.4, 0.717,0.467,n,brass)
    k:tube(1.023,8.593,2.4, 1.023,8.885,2.4, 0.112,0.108,6,oak)
end

return function(k)
    gable(k)
    spire(k)
end
