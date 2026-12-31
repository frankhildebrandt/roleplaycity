local M = require("games.linden.scenery.materials")
local Plan = require("games.linden.klint.clubs.ruby.plan")
local Runway = {}
local stage,runway = Plan.stage,Plan.runway
local chrome,brass = M.lacquer+0xc9c4c6,M.lacquer+0xb98a4a
local gloss,skirt = M.lacquer+0x2a0f18,M.velvet+0x5c1024
local glow = 0x01ff4a7d
local poles = {{runway.x,runway.z},{stage.x,-15.6}}
local top = 0.76

function Runway.furnish(site)
    for _,stool in ipairs(Plan.stools) do
        site:place("kneipe_barhocker",{x=stool[1],z=stool[2],yaw=stool[3],lift=0.01})
    end
    for _,i in ipairs({1,2,5,7}) do
        local rail = Plan.rail[i]
        site:place("kneipe_windlicht",{x=rail[1],z=rail[2],lift=top})
    end
    for _,spot in ipairs({{-1.68,-12.6},{-1.66,-10.9},{0.27,-12.2},{0.29,-10.2}}) do
        site:place("restaurant_glas",{x=spot[1],z=spot[2],lift=top})
    end
end

function Runway.solids(solid)
    for _,rail in ipairs(Plan.rail) do solid(rail[1],rail[2],rail[3],0.3,top,0,math.rad(rail[4])) end
    for _,pole in ipairs(poles) do solid(pole[1],pole[2],0.1,0.1,3.75-stage.y,stage.y) end
end

-- A polished pole in a floor plate and a ceiling collar.
local function pole(k,x,z)
    local sides = k.detail==0 and 16 or 8
    k:post(x,stage.y,z,0.026,3.75-stage.y,chrome,nil,sides)
    k:post(x,stage.y,z,0.13,0.018,chrome,0.12,sides)
    k:post(x,3.69,z,0.1,0.06,chrome,0.13,sides)
end

-- The deck and the neon strip along its edge follow one outline around the round tip.
local function deck(k)
    local n = k.detail==0 and 28 or 12
    local open = math.pi-math.asin(runway.half/runway.tip)
    local y,edge = stage.y,{}
    edge[1] = {-runway.half,Plan.front}
    for i=0,n do
        local a = open*(2*i/n-1)
        edge[#edge+1] = {runway.tip*math.sin(a),runway.z+runway.tip*math.cos(a)}
    end
    edge[#edge+1] = {runway.half,Plan.front}
    for i=2,#edge do
        local b,c = edge[i-1],edge[i]
        local x,z,u,w = runway.x+b[1],b[2],runway.x+c[1],c[2]
        k:tri(runway.x,y,runway.z,x,y,z,u,y,w,gloss)
        k:tri(x,0,z,u,0,w,u,y,w,skirt)
        k:tri(x,0,z,u,y,w,x,y,z,skirt)
        k:rod(x,y-0.014,z,u,y-0.014,w,0.016,glow,k.detail==0 and 6 or 4)
    end
    k:tri(runway.x,y,runway.z,runway.x+runway.half,y,Plan.front,runway.x-runway.half,y,Plan.front,gloss)
end

-- A slim ledge for a glass on brass posts, close enough to the deck to keep feet off its edge.
local function ledge(k)
    for i,rail in ipairs(Plan.rail) do
        local f = k:at(rail[1],0,rail[2],rail[4])
        local w = rail[3]
        f:bevel(0,top-0.02+i%2*0.001,0,w,0.04,0.28,M.lacquer+0x471920,0.02,0.008)
        for s=-1,1,2 do f:post(s*(w/2-0.07),0.01,0,0.022,top-0.05,brass,nil,8) end
        f:box(0,top-0.052,0.105,w,0.022,0.018,brass)
        f:rod(-w/2,0.2,0.09,w/2,0.2,0.09,0.018,brass,6)
    end
end

function Runway.draw(k)
    deck(k)
    ledge(k)
    for _,p in ipairs(poles) do pole(k,p[1],p[2]) end
end

function Runway.lights(lamp)
    lamp(runway.x,2.9,-8.9,4.2,0xff2f6e,0.62)
    lamp(runway.x,2.9,-12.2,4.2,0xf12a48,0.42)
end

return Runway
