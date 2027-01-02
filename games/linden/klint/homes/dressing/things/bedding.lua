local Cloth = require("games.linden.klint.homes.dressing.things.cloth")
local M = require("games.linden.scenery.materials")
local P = require("games.linden.scenery.traces.paint")
-- Linen on the beds of people with little money, in the frame of the bed with the pillow at -Z.
local Bedding = {}
local wool = {M.wool+0x6b6f5c,M.wool+0x7a4438,M.wool+0x49586a,M.wool+0x8a7a5a,M.wool+0x5d4a58}
local ticking,stripe,stain = M.wool+0xcfc7b0,0x6f7f8c,0xa08d66

-- A blanket that somebody threw back this morning. It leaves the pillow free.
local function blanket(k,y,w,dice)
    local d = dice:between(0.75,1.05)
    Cloth.rumple(k:at(dice:between(-0.05,0.05),y,0.86-d/2,dice:between(-7,7)),w,d,0.15,dice:pick(wool),dice)
end

-- Squares from old clothes, sewn in rows and hanging a little over both sides.
local function quilt(k,y,w,dice)
    k:box(0,y+0.012,0.34,w,0.024,1.16,wool[1])
    local cols = math.floor(w/0.19)
    for i=1,cols do for j=1,6 do
        P.sheet(k,(i-(cols+1)/2)*w/cols,y+0.0255,-0.24+j*0.166,w/cols-0.016,0.15,dice:pick(wool))
    end end
    for s=-1,1,2 do k:box(s*(w/2+0.006),y-0.05,0.34,0.012,0.14,1.16,wool[1]) end
end

local function thrown(k,y,w,dice)
    Cloth.rumple(k:at(w*dice:between(-0.15,0.15),y,0.6,dice:between(-40,40)),0.5,0.42,0.13,dice:pick(wool),dice)
    Cloth.rumple(k:at(w*dice:between(-0.15,0.15),y,0.05,dice:between(-40,40)),0.38,0.34,0.1,dice:pick(wool),dice)
end

-- A thin striped mattress on the bare slats, with a mark that no washing takes out.
local function mattress(k,dice)
    k:box(0,0.575,0.03,0.76,0.07,1.84,ticking)
    for i=-3,3 do P.sheet(k,i*0.1,0.6115,0.03,0.016,1.82,stripe) end
    P.spot(k,dice:between(-0.15,0.15),0.6125,dice:between(-0.3,0.1),0.15,0.19,stain,{1,0.8,1.1,0.9,1.15,0.75,1,0.9})
end

local beds = {
    motel_einzelbett=function(k,dice) dice:pick({blanket,quilt,thrown,blanket})(k,0.665,1.02,dice) end,
    motel_doppelbett=function(k,dice) dice:pick({blanket,quilt,thrown,quilt})(k,0.665,1.72,dice) end,
    wald_eisenbett=function(k,dice)
        mattress(k,dice)
        blanket(k,0.611,0.74,dice)
    end,
}

function Bedding.draw(k,id,dice)
    if beds[id] then beds[id](k,dice) end
end

return Bedding
