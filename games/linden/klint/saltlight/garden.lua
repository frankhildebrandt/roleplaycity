local Site = require("games.linden.klint.saltlight.site")
local F = require("games.linden.klint.saltlight.finish")
local M = require("games.linden.scenery.materials")
local Shower = require("games.linden.klint.beach.shower")
local Loungers = require("games.linden.klint.saltlight.loungers")
local Garden = {}
local leaf,shade = M.leaves+0x3f5a37,M.leaves+0x324a30

-- Clipped hedges give the site its edges. Their tops stay level while the lawn falls away.
local function hedge(b,u1,u2,v1,v2,top)
    b:wall(u1,u2,v1,v2,-0.3,top,leaf,3)
    b:draw((u1+u2)/2,(v1+v2)/2,1,function(k)
        local u,v,w,d = (u1+u2)/2,(v1+v2)/2,u2-u1,v2-v1
        local n = math.floor(math.max(w,d)/0.9)
        for i=0,n-1 do
            local t = (i+0.5)/n-0.5
            k:bevel(u+(w>d and t*w or 0),top-0.02+0.05*math.sin(i*2.3),v+(w>d and 0 or t*d),
                w>d and w/n+0.05 or w+0.12,0.34,w>d and d+0.12 or d/n+0.05,i%3==0 and shade or leaf,0.14,0.1)
        end
    end)
end

-- A tall wall continues the back of the stage. Together with the old pines it shields 15 Net Loft Road.
local function boundary(b)
    local v,top = Site.deck.v2+0.5,3.6
    b:wall(11.4,39,v,v+0.35,-0.5,top,F.lime)
    b:box(11.3,39.1,v-0.06,v+0.41,top,top+0.12,F.coping)
    hedge(b,11.4,39,v+0.5,v+1.7,3.1)
    hedge(b,10.6,11.6,21.3,v,2.3)
    hedge(b,-17.5,-0.4,17.6,18.7,1.9)
    hedge(b,-7.5,-0.4,-18.7,-17.6,1.9)
end

local function shower(b)
    local at = b:at(36.2,Site.beach.y-0.1,-17.2,90)
    at:draw(0,0,2,Shower.draw)
    at:box(-1.45,1.45,-0.65,0.65,-1,Shower.tray.y-0.28,F.coping)
    for _,p in ipairs(Shower.parts) do at:solid(p[1]-p[3]/2,p[1]+p[3]/2,p[2]-p[4]/2,p[2]+p[4]/2,p[6],p[5]) end
end

function Garden.build(b)
    boundary(b)
    shower(b)
    Loungers.build(b)
end

return Garden
