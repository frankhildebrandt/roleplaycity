local M = require("games.linden.scenery.materials")
local Plan = require("games.linden.klint.clubs.ruby.plan")
local bench = require("games.linden.klint.clubs.ruby.bench")
local Trim = require("games.linden.klint.clubs.trim")
local Lounge = {}
local velvet,brass,amber = M.velvet+0x5c1626,M.lacquer+0xb98a4a,0x01ffa45c
local tables = {-8.4,-11.6}
local screens = {-6.9,-10.2,-13.5}

-- Velvet benches line both walls. Two bistro tables stand between them and the runway.
function Lounge.furnish(site)
    for _,z in ipairs(Plan.niches) do
        for s=-1,1,2 do
            site:place("klint_wohn_couchtisch",{x=s*5.3,z=z,lift=0.01})
            site:place("kneipe_windlicht",{x=s*5.22,z=z+0.06,lift=0.49})
            site:place("restaurant_glas",{x=s*5.47,z=z-0.17,lift=0.49})
        end
    end
    for _,z in ipairs(tables) do
        site:place("bistrotisch",{x=2.97,z=z,lift=0.01})
        for t=-1,1,2 do site:place("bugholzstuhl",{x=2.97,z=z+t*0.86,yaw=t*180/2+90,lift=0.01}) end
        site:place("kneipe_windlicht",{x=2.91,z=z+0.05,lift=0.789})
        site:place("restaurant_glas",{x=3.17,z=z-0.21,lift=0.789})
    end
end

function Lounge.seats(seat)
    for _,z in ipairs(Plan.niches) do
        for s=-1,1,2 do
            for t=-1,1,2 do seat(s*6.46,z+t*0.52,s*90) end
        end
    end
end

function Lounge.solids(solid)
    for _,z in ipairs(Plan.niches) do
        for s=-1,1,2 do solid(s*6.57,z,0.6,2.2,0.96) end
    end
    for _,z in ipairs(screens) do
        for s=-1,1,2 do solid(s*6.1,z,1.75,0.14,1.5) end
    end
end

-- One fitting on the wall above each bench.
local function sconce(k,s,z)
    local f = k:at(s*6.895,2.18,z,-s*90)
    f:bevel(0,0,0,0.48,1.21,0.21,M.lacquer+0x2a0f18,0.044,0.06,true)
    for i=-1,1 do
        local h = 1.06-math.abs(i)*0.33
        f:post(i*0.122,-h/2,0.125,0.03,h,amber,nil,10)
    end
end

function Lounge.draw(k)
    for s=-1,1,2 do
        Trim.boxes(k,Plan.niches,s)
        for _,z in ipairs(Plan.niches) do
            sconce(k,s,z)
            bench(k:at(s*6.57,0,z,-s*90),2.2,M.velvet+0x8a1c30)
        end
        for _,z in ipairs(screens) do
            k:bevel(s*6.1,0.73,z,1.75,1.44,0.13,velvet,0.04,0.03,true)
            k:rod(s*5.24,1.475,z,s*6.95,1.475,z,0.03,brass,8)
        end
    end
end

function Lounge.lights(lamp)
    for s=-1,1,2 do lamp(s*5.25,2.15,-10.2,6.2,0xff9a62,1.15) end
end

return Lounge
