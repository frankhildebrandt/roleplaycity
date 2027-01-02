local M = require("games.linden.scenery.materials")
local Site = require("games.linden.klint.hospital.site")
local Cabin = {}
local steel,bright,mirror = M.lacquer+0x8f9898,M.lacquer+0xb9c0bf,M.lacquer+0x27343a
local dark,rubber,bumper = 0x22292c,0x4a5150,0xa97c4d
local brushed = 0xaab1b0
local amber,key,glow = 0x01ffb44d,0xd9dcd6,0x01fff0d8

-- Brushed steel frame, floor display and call plate. Ceiling lamps leave no glare on it. Local +Z faces the hall.
function Cabin.landing(k)
    for s=-1,1,2 do k:box(s*0.9,1.25,0.01,0.21,2.5,0.07,brushed) end
    k:box(0,2.79,0.01,2.06,0.58,0.07,brushed)
    k:box(0,2.79,0.05,0.62,0.34,0.014,0x10171b)
    k:box(0,0.006,-0.14,1.6,0.012,0.34,brushed)
    k:box(1.28,1.08,0.01,0.14,0.36,0.024,brushed)
    if k.detail>0 then return end
    for s=-1,1,2 do
        k:box(0,0.013,-0.14+s*0.04,1.6,0.004,0.016,dark)
        k:box(1.28,1.08+s*0.075,0.024,0.07,0.07,0.01,amber)
        k:box(1.28,1.08+s*0.075,0.03,0.054,0.054,0.01,key)
    end
end

-- Every storey has its button. The one where the car stands is lit.
local function buttons(k,here)
    k:box(1.46,1.3,1.15,0.02,0.96,0.28,bright)
    k:box(1.45,1.66,1.15,0.012,0.13,0.2,0x10171b)
    for n=0,Site.top do
        local y,z = 1.02+math.floor(n/2)*0.15,1.15+(0.5-n%2)*0.12
        k:box(1.448,y,z,0.012,0.078,0.078,n==here and amber or dark)
        k:box(1.442,y,z,0.012,0.058,0.058,key)
    end
end

-- Two bumper rails take the knocks of beds and carts.
function Cabin.car(k,here)
    k:box(0,0.005,-0.05,3.08,0.01,3.6,rubber)
    k:box(0,2.63,-0.05,3.08,0.06,3.6,steel)
    for s=-1,1,2 do
        k:box(s*0.68,2.592,-0.05,0.9,0.016,2.9,glow)
        k:box(s*1.53,1.3,-0.05,0.04,2.6,3.6,dark)
        k:box(s*1.165,1.3,1.69,0.73,2.6,0.03,steel)
        for i=-1,1 do k:box(s*1.5,1.34,-0.05+i*1.18,0.03,2.44,1.165,steel) end
        for _,y in ipairs({0.34,0.86}) do k:box(s*1.465,y,-0.35,0.05,0.15,2.7,bumper) end
    end
    k:box(0,1.3,-1.86,3.08,2.6,0.04,dark)
    for i=-1,1 do
        k:box(i*1.01,0.66,-1.83,0.995,1.1,0.03,steel)
        k:box(i*1.01,1.88,-1.83,0.995,1.26,0.03,mirror)
    end
    k:box(0,0.86,-1.79,2.8,0.15,0.05,bumper)
    k:box(0,2.53,1.69,1.62,0.16,0.03,steel)
    if k.detail==0 then buttons(k,here) end
end

return Cabin
