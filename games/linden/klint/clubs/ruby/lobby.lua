local M = require("games.linden.scenery.materials")
local curtain = require("games.linden.klint.clubs.ruby.cloth")
local drape = require("games.linden.klint.clubs.velvet")
local coat = require("games.linden.klint.furniture.coat")
local Lobby = {}
local brass,plum = M.lacquer+0xb98a4a,M.planks+0x471920
local wool = {0x2a2c33,0x4a3a30,0x33414a,0x5b2630,0x6a5a47,0x1f2024}
local rails = {-1.15,-2.95}
local rail = {y=1.76,radius=0.018}
local left,right = 3.5,6.7
-- The counter leaves a flap open for the attendant beside the entrance.
local counter = {x=2.3,z=-2.16,w=0.52,d=1.06,h=1.04}

function Lobby.furnish(site)
    site:place("klint_wohn_tischlampe",{x=counter.x+0.02,z=-2.48,lift=counter.h})
    for i,z in ipairs(rails) do
        site:row("motel_kleiderbuegel",{x=left+1.75+i*0.2,z=z,count=4,dx=0.13,lift=rail.y-0.2})
    end
end

function Lobby.solids(solid)
    solid(counter.x,counter.z,counter.w,counter.d,counter.h)
    for _,z in ipairs(rails) do solid((left+right)/2,z,right-left+0.1,0.5,1.8) end
end

-- Coats hang in two loose groups, with a run of empty hangers between them.
local function rack(k,z,row)
    for _,x in ipairs({left,right}) do
        k:post(x,0.03,z,0.02,2,brass,nil,8)
        k:box(x,0.02,z,0.05,0.04,0.5,brass)
    end
    k:rod(left,rail.y,z,right,rail.y,z,rail.radius,brass,8)
    k:box((left+right)/2,2.02,z,right-left,0.03,0.42,plum)
    if k.detail>0 then
        k:box(left+0.85,1.1,z,1.5,1,0.4,M.wool+wool[row])
        return
    end
    for i=1,6 do
        local x = i<5 and left+0.2+i*0.3+row*0.04 or right-0.1-(i-4)*0.27
        coat(k:at(x,0,z,88+i*7%9),wool[(i+row*2)%#wool+1],i*3+row*5,rail)
    end
end

-- Numbered brass tags wait on hooks above the counter.
local function tags(k)
    local f = k:at(2.38,1.6,-3.42,90)
    f:bevel(0,0,0.015,1.02,0.62,0.03,plum,0.012)
    for row=0,2 do
        for i=0,6 do
            if (i*3+row)%5>0 then
                local x,y = -0.42+i*0.14,0.21-row*0.19
                f:rod(x,y,0.03,x,y,0.06,0.006,brass,4)
                f:rod(x,y-0.045,0.045,x,y-0.045,0.05,0.032,brass,10)
            end
        end
    end
end

local function desk(k)
    local c = counter
    k:bevel(c.x,c.h/2-0.02,c.z,c.w-0.06,c.h-0.04,c.d-0.04,plum,0.02)
    k:bevel(c.x-0.245,0.52,c.z,0.03,0.72,c.d-0.2,M.velvet+0x5c1626,0.012)
    k:bevel(c.x,c.h-0.02,c.z,c.w,0.04,c.d,M.lacquer+0x2a0f18,0.02,0.01,true)
    k:box(c.x-0.262,c.h-0.022,c.z,0.008,0.02,c.d-0.05,brass)
    k:bevel(c.x+0.2,1.42,-1.6,0.44,0.72,0.04,plum,0.012)
end

-- The wall opposite the doors carries the house stone on velvet and hides everything behind it.
local function welcome(k,ink)
    drape(k,1,0.03,-2.64,2.44,3.2,0.034,11,0x5c1024,M.velvet)
    local f,glow = k:at(0.62,1.75,-2.55),0x01000000+ink
    f:cord(0.02,glow,{-0.42,0.17,0, -0.22,0.38,0, 0.22,0.38,0, 0.42,0.17,0, 0,-0.4,0, -0.42,0.17,0, 0.42,0.17,0})
    for s=-1,1,2 do f:rod(s*0.22,0.38,0,0,-0.4,0,0.013,brass) end
end

function Lobby.draw(k,p)
    welcome(k,p.brand.ink)
    desk(k)
    for row,z in ipairs(rails) do rack(k,z,row) end
    if k.detail==0 then tags(k) end
    curtain(k:at(-0.92,0,-2.75),0.62,-1)
    curtain(k:at(1.6,0,-4.1),0.65,1)
    -- A runner leads around both corners.
    k:box(-0.92,0.012,-2.85,1.1,0.012,2.3,M.wear+0x4a141f)
    k:box(0.95,0.0125,-3.42,2.6,0.012,1.1,M.wear+0x4a141f)
end

function Lobby.lights(lamp)
    lamp(0.3,2.7,-1.5,3.6,0xff6c44,0.32)
    lamp(4.4,2.6,-2.1,4.4,0xffa05c,0.72)
    lamp(0.6,2.8,-3.45,3.4,0xff4444,0.28)
end

return Lobby
