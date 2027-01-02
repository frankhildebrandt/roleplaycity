local M = require("games.linden.scenery.materials")
local Range = {}
local steel,foam,wall = M.iron+0x303a41,0x293438,M.concrete+0x898981
local amber,white,light = 0xe6a43b,0xe4e1d7,0x01fff4dd
local targets = {8,15,20,5,12}

local function entrance(b)
    b:wall(-4,2.1,18,0.24,4.2,36,wall)
    b:wall(-4,2.1,41,0.24,4.2,6,wall)
    b:wall(-11,2.1,44,14,4.2,0.24,wall)
    b:wall(-4,3.33,37,0.24,1.74,2,wall)
    b:door(-4,37,2,90,"steel")
    b:box(-3.85,2.9,37,0.08,0.68,3.5,foam)
    b:sign("FIRING RANGE",-3.79,2.9,37,0.23,90)
    for _,z in ipairs({35.935,38.065}) do
        b:box(-4,1.23,z,0.32,2.46,0.14,steel)
        b:box(-3.82,1.85,z,0.04,0.49,0.075,amber)
    end
    for i=-2,2 do b:prop("kcpd_safe",-11+i*1.52,43.46,180) end
end

local function lane(b,i,z)
    local x = -11+(i-3)*2.6
    b:box(x,3.14,16.75,0.11,0.15,30.5,steel)
    b:box(x,2.78,z,0.06,0.74,0.055,steel)
    b:box(x,2.39,z,1.14,0.08,0.08,steel)
    b:box(x,1.6,z,1.05,1.52,0.03,white)
    b:wall(x,0.48,30.4,2.5,0.96,0.41,foam)
    b:box(x,0.98,30.57,2.52,0.086,0.86,steel)
    b:box(x,0.89,30.97,2.53,0.061,0.032,amber)
    b:box(x,2.84,32.1,2.59,0.52,0.14,steel)
    b:sign("0"..i,x,2.86,32.19,0.255,0,0xffd17c)
    b:box(x,2.556,31.72,1.76,0.044,0.25,light)
    b:box(x,0.008,31.8,2.41,0.016,1.57,foam)
    for j=5,25,5 do b:box(x,0.008,30-j,1.34,0.015,0.061,amber) end
end

function Range.build(b)
    entrance(b)
    b:box(-11,2.1,0.38,13.68,4.2,0.4,foam)
    for i=0,5 do
        local x = -17.5+i*2.6
        b:wall(x,1.39,31,0.13,2.78,2.3,steel)
        b:box(x,1.42,32.17,0.065,2.19,0.044,amber)
        b:box(x,0.008,15.4,0.064,0.016,29.3,white)
    end
    for i,z in ipairs(targets) do lane(b,i,z) end
    for _,x in ipairs({-17.72,-4.24}) do
        for z=1,29,2 do b:box(x,2.1,z,0.17,4.18,1.93,foam) end
        b:box(x,1.13,15,0.19,0.084,29.9,amber)
    end
    b:box(-11,0.009,33,13.65,0.018,0.14,amber)
    for z=2,42,4 do
        b:box(-11,3.88,z,13.52,0.63,0.49,steel)
        for _,x in ipairs({-14,-8}) do
            b:box(x,3.545,z,3.2,0.053,0.23,light)
            if z%8==6 then b:light(x,3.24,z,7,0xfff5df,1.12) end
        end
    end
end

function Range.draw(k)
    for i,z in ipairs(targets) do
        local x = -11+(i-3)*2.6
        for j,c in ipairs({foam,white,foam,white,foam,0xad4725}) do
            local v = z+0.018+j*0.005
            k:rod(x,1.6,v-0.007,x,1.6,v,(7-j)*0.073,c,32)
        end
    end
end

return Range
