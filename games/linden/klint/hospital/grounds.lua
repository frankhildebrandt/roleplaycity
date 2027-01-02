local M = require("games.linden.scenery.materials")
local Walk = require("games.linden.klint.sidewalk")
local Weather = require("games.linden.klint.civic.weather")
local Profile = require("games.linden.klint.lanes.profile")
local Grounds = {}
local teal,coral,ivory = 0x125359,0xd95643,0xf3edda
local stone,asphalt = M.flags+0xaba99e,M.asphalt+0x4c5557
local white,amber = M.chalk+0xe4e1d3,M.chalk+0xe7ac4c

-- Street geometry, pedestrian heights and tree placement all read these same kerb spans.
for _,x in ipairs({624,672}) do Walk.at(x,11808).column = {{Profile.corner,17},{25,48}} end
Walk.at(624,11856).column = {{Profile.corner,34},{42,48}}

-- The yard spans the block between both facade lines. Each driveway crosses the pavement.
local verge = Profile.wall-Profile.road
local west,east = -22-verge/2,52+verge/2

local function parking(b)
    b:box(-11,-0.06,27.5,22,0.12,55,asphalt)
    b:box(west,-0.06,28,verge,0.12,8,asphalt)
    b:box(-1.65,0.003,27.5,3.3,0.018,54.98,stone)
    for _,x in ipairs({-18.5,-5.95}) do
        for _,start in ipairs({3,34}) do
            local z = start
            for i=1,6 do
                local wide = x>-10 and start==34 and i>=5
                local pitch = wide and 3.8 or 2.7
                b:box(x,0.008,z,5.25,0.016,0.11,white)
                if wide then
                    b:box(x,0.006,z+pitch/2,5.25,0.012,pitch-0.18,0x36688a)
                    b:box(x,0.017,z+pitch/2,1.3,0.01,0.29,white)
                    b:box(x,0.017,z+pitch/2,0.29,0.01,1.3,white)
                end
                z = z+pitch
            end
            b:box(x,0.008,z,5.25,0.016,0.11,white)
        end
    end
    b:box(-2.95,0.017,27,0.09,0.02,52,amber)
    for i=0,6 do b:box(-11.9,0.009,3+i*8,0.1,0.018,3,white) end
end

-- Rain has washed rust over the edge of the ambulance roof.
local function fascia(k)
    if k.detail<2 then Weather.runs(k,0,0,0,32.6,22,0.6,5,0x8c4636,coral) end
end

local function ambulance(b)
    b:box(15,-0.06,-9.5,74,0.12,19,asphalt)
    for _,x in ipairs({west,east}) do b:box(x,-0.06,-9,verge,0.12,8,asphalt) end
    b:box(24,0.004,-1.15,47.98,0.02,2.3,stone)
    for _,x in ipairs({-12,9,36,47}) do
        b:box(x,0.008,-9,3.6,0.016,0.24,white)
        for s=-1,1,2 do b:box(x-1.1,0.009,-9+s*0.49,1.75,0.018,0.21,white,-s*34) end
    end
    for _,x in ipairs({16,30}) do
        for s=-1,1,2 do
            b:box(x,0.008,-4.55+2*s,11.5,0.016,0.12,amber)
            b:box(x+5.75*s,0.008,-4.55,0.12,0.016,4,amber)
        end
        b:box(x,4.19,-4.4,8.5,0.11,0.25,0x01fff3dd)
        b:light(x,4.04,-4.4,8,0xfafff4,1.18)
    end
    b:wall(23,4.47,-6.5,33,0.43,13,teal)
    b:box(23,4.47,-13.02,33.02,0.68,0.12,coral)
    b:part(fascia,23,4.81,-13.086,180)
    b:sign("EMERGENCY",23,4.47,-13.1,0.42,180)
    for _,x in ipairs({7.5,23,38.5}) do
        b:wall(x,2.15,-12.52,0.46,4.3,0.46,teal)
        for i=1,3 do b:box(x,0.36*i,-12.52,0.48,0.16,0.48,amber) end
    end
    b:sign("Trauma",23,3.05,-0.19,0.29,180)
end

local function plaza(b)
    b:box(24,-0.06,50,48,0.12,10,stone)
    b:box(50,-0.06,27.5,4,0.12,55,stone)
    b:wall(34,3.59,48.45,17,0.38,6.9,teal)
    b:box(34,3.56,51.94,17,0.96,0.14,teal)
    b:box(34,3.1,52.03,17.02,0.05,0.1,coral)
    b:sign("EAST CUT MEDICAL CENTER",34.68,3.6,52.03,0.51,0)
    for _,size in ipairs({0.21,0.77}) do b:box(27.5,3.56,52.05,size,0.98-size,0.075,ivory) end
    for s=-1,1,2 do
        b:wall(34+s*7.7,1.72,50.96,0.33,3.44,0.33,teal)
        b:box(34+s*2.85,3.35,48.45,0.16,0.11,5.6,0x01fff5dc)
        b:light(34+s*2.85,3.16,48.45,7,0xffedcd,1)
        b:box(34+s*2.1,0.008,50,0.13,0.016,10,teal)
    end
    for _,x in ipairs({5,14,23,45}) do
        b:wall(x,0.35,52.2,3.6,0.7,1.28,teal)
        for j=-1,1 do b:prop("krankenhaus_gruenpflanze",x+j,52.2,0,0.7) end
        b:prop("bank",x,50.7,180)
    end
end

function Grounds.build(b)
    b.detail = 2
    parking(b)
    ambulance(b)
    plaza(b)
    b.detail = 1
end

return Grounds
