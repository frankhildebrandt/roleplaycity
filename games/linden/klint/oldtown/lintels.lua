local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Masonry = require("games.linden.klint.oldtown.masonry")
local face,ledge = Paint.face,Masonry.ledge
local soldier = M.exterior(M.brick)+0x583a30
local out = 0.072
local Lintels = {}

-- Every form starts at the upper edge Y of a window W wide. A cut stone beam lies flush in the wall.
function Lintels.flat(k,x,y,z,w,p)
    face(k,x,y+0.11,z+out,w+0.4,0.24,p.trim)
end

-- Bricks on end carry the wall without any stone.
function Lintels.soldier(k,x,y,z,w)
    face(k,x,y+0.11,z+out,w+0.3,0.25,soldier)
end

-- A moulded cap stands out far enough to throw a shadow on its own frieze.
function Lintels.hood(k,x,y,z,w,p)
    if k.detail>1 then return Lintels.flat(k,x,y,z,w,p) end
    face(k,x,y+0.08,z+out,w+0.24,0.2,p.trim)
    ledge(k,x,y+0.24,z,w+0.5,0.13,0.24,p.trim)
end

function Lintels.pediment(k,x,y,z,w,p)
    Lintels.hood(k,x,y,z,w,p)
    if k.detail>1 then return end
    local u,low = w/2+0.25,y+0.3
    k:tri(x-u,low,z+0.2,x+u,low,z+0.2,x,low+0.36,z+0.2,p.trim)
end

-- The beam widens upwards to both sides of a raised keystone.
function Lintels.keystone(k,x,y,z,w,p)
    local function wedge(a,b,low,high,d)
        k:tri(x-a,low,z+d,x+a,low,z+d,x+b,high,z+d,p.trim)
        k:tri(x-a,low,z+d,x+b,high,z+d,x-b,high,z+d,p.trim)
    end
    wedge(w/2+0.04,w/2+0.22,y-0.01,y+0.29,out)
    if k.detail<2 then wedge(0.1,0.17,y-0.04,y+0.38,0.12) end
end

-- A flat segment of brick closes above a wooden panel, so the glass itself keeps its straight edge.
function Lintels.arch(k,x,y,z,w,p)
    local n,rise,thick = k.detail<2 and 4 or 2,0.3,0.23
    local color = p.trim
    local function point(i)
        local t = 2*i/n-1
        return x+t*(w/2+0.03),y-0.01+rise*(1-t*t)
    end
    local a,low = point(0)
    for i=1,n do
        local u,v = point(i-1)
        local s,t = point(i)
        if i>1 then k:tri(a,low,z+out,s,t,z+out,u,v,z+out,p.frame) end
        k:tri(u,v,z+out,s,t,z+out,s,t+thick,z+out,color)
        k:tri(u,v,z+out,s,t+thick,z+out,u,v+thick,z+out,color)
    end
end

return Lintels
