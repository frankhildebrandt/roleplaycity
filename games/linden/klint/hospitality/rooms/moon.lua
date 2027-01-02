local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Zones = require("games.linden.klint.room_zones")
local oak,slate,chalk,brass = M.planks+0x5b3e2b,M.wear+0x1f2a2b,0xd9ddd2,0xc79a52
-- The beer crates at the right wall are the only island. A plank screen keeps darts away from the booth.
local Moon = {zones={
    ceiling=3.6, wood=oak, panel=M.planks+0x1f4251, iron=M.iron+0x2b3033, ink=brass, shade=0x1d4d57,
    tables={{-2.35,-6.2},{2.5,-4.95},{5,-5.1}},
    pendants={{-2.35,-6.2,2.05},{2.5,-4.95,2.05},{5,-5.1,2.05}},
    posts={{-1.4,-5},{1.4,-5},{-1.4,-8},{1.4,-8}},
    screens={{-5.2,-7.35,3.4,0.14,1.35}},
    islands={{6.55,-7.25,0.32,0.44,0.9}},
}}

-- The pavement of Anchor Street runs 83 cm into the house. Planks carry it to one step down into the bar.
function Moon.build(k)
    local lip = -0.845
    k:box(0,0.149,lip/2-0.05,13.86,0.054,-lip-0.1,M.planks+0x6d4a33)
    k:box(0,0.085,lip-0.012,13.86,0.17,0.024,oak)
    k:box(0,0.163,lip+0.03,13.86,0.034,0.11,brass)
end

-- Four strokes and a fifth across them count one round.
local function tally(k,x,y,count)
    for i=0,count-1 do
        local group,stroke = math.floor(i/5),i%5
        local u = x+group*0.15
        if stroke<4 then Paint.face(k,u+stroke*0.026,y,0.036,0.009,0.082,chalk,stroke*3-5)
        else Paint.face(k,u+0.039,y,0.037,0.128,0.009,chalk,24) end
    end
end

-- The board stands on the left wall. Its slate keeps the score of the last three evenings.
local function darts(k)
    k:box(0,0,0.006,2.56,1.42,0.012,oak)
    k:box(0,0,0.02,2.44,1.3,0.02,slate)
    for i=0,2 do
        Paint.face(k,0.9,0.43-i*0.3,0.034,0.5,0.008,chalk)
        tally(k,0.69,0.34-i*0.3,({14,9,11})[i+1])
    end
    Paint.face(k,0.86,-0.47,0.033,0.44,0.17,0x536162,-6)
    k:box(0.2,-0.68,0.07,2.1,0.026,0.1,oak)
    for i=0,1 do k:box(0.74+i*0.2,-0.656,0.07,0.07,0.014,0.014,chalk,i*31) end
    k:box(0.3,-0.644,0.07,0.15,0.045,0.06,0x8a6a4a,8)
    for i=0,15 do
        local a,r = i*2.4,0.48+(i%4)*0.035
        k:box(-0.24+r*math.cos(a),0.02+r*math.sin(a),0.031,0.007,0.007,0.003,oak)
    end
end

-- Beer crates wait beside the counter for the next delivery.
local function crates(k)
    for i=0,2 do
        local c = k:at((i%2)*0.02,i*0.29,0,i*3-2)
        c:box(0,0.145,0,0.42,0.28,0.31,i==1 and 0x1d4d57 or 0x8c3b2b)
        for s=-1,1,2 do c:box(0,0.2,s*0.157,0.14,0.045,0.006,slate) end
    end
    for i=0,11 do k:post(i%4*0.095-0.14,0.84,math.floor(i/4)*0.09-0.09,0.031,0.06,0x3c2a1a,0.016,6) end
end

-- Glass floats in rope nets hang on a post at the entrance.
local function floats(k)
    for i=0,2 do
        local y,r = 2.55-i*0.22,0.095-i*0.01
        k:oval(0,y,0.03+i*0.01,r,r,r,12,({0x35635d,0x56754a,0x3d637a})[i+1])
        k:loop(0,y,0.03+i*0.01,r+0.006,r+0.006,0.006,0xbfa274,true,14)
        k:loop(0,y,0.03+i*0.01,r+0.006,r+0.006,0.006,0xbfa274,false,14)
    end
    k:rod(0,1.95,0.05,0,2.9,0.02,0.008,0xbfa274,4)
end

function Moon.draw(k)
    Zones.draw(k,Moon.zones)
    floats(k:at(-1.4,0,-4.86))
    darts(k:at(-6.97,1.74,-5.54,90))
    crates(k:at(6.55,0.01,-7.25,90))
end

return Moon
