-- The crowns of street fronts: cornices of pressed tin on consoles, corbelled bricks, or the scar that a lost cornice leaves.
-- All of them are drawn as open sheets in front of the parapet and take no more triangles from afar than close by.
local M = require("games.linden.scenery.materials")
local Masonry = require("games.linden.klint.houses.masonry")
local Crests = {}
local render = M.exterior(M.plaster)+0x9b917f

-- A moulding along the whole front. Its profile climbs in steps of depth and height, both ends are closed.
local function moulding(k,half,y,z,profile,color)
    for i=2,#profile do
        local a,b = profile[i-1],profile[i]
        k:tri(-half,y+a[2],z+a[1],half,y+a[2],z+a[1],half,y+b[2],z+b[1],color)
        k:tri(-half,y+a[2],z+a[1],half,y+b[2],z+b[1],-half,y+b[2],z+b[1],color)
        for s=-1,1,2 do
            local first,second = a,b
            if s<0 then first,second = b,a end
            k:tri(s*half,y+first[2],z+first[1],s*half,y+second[2],z,s*half,y+second[2],z+second[1],color)
            k:tri(s*half,y+first[2],z+first[1],s*half,y+first[2],z,s*half,y+second[2],z,color)
        end
    end
end

local cornice = {{0,-0.95},{0.14,-0.95},{0.14,-0.1},{0.72,0.06},{0.86,0.42},{0.86,0.56},{0,0.64}}
local bricks = {{0,-0.72},{0.12,-0.6},{0.12,-0.34},{0.24,-0.22},{0.24,1.18},{0,1.2}}

-- A console with a slanted front hangs below the overhang.
local function console(k,x,y,z,w,color)
    local a,b,low,high,near,far = x-w/2,x+w/2,y-0.86,y-0.06,z+0.14,z+0.62
    k:tri(a,low,near,b,low,near,b,high,far,color)
    k:tri(a,low,near,b,high,far,a,high,far,color)
    k:tri(b,low,near,b,high,near,b,high,far,color)
    k:tri(a,low,near,a,high,far,a,high,near,color)
end

function Crests.tin(k,b,_,scheme)
    local z,half = b.d/2-0.1,b.w/2+(b.w<18 and 0.05 or 0.25)
    local color = scheme.metal
    moulding(k,half,b.h,z,cornice,color)
    local count = math.max(3,math.floor(b.w/(1.7+b.seed%3*0.35)))
    for i=0,count do
        console(k,(i/count-0.5)*(b.w-1.7),b.h,z,i%count==0 and 0.34 or 0.22,Masonry.shade(color,1.22))
    end
end

-- The same cornice with a gable above the middle, which once carried the year.
function Crests.pediment(k,b,color,scheme)
    Crests.tin(k,b,color,scheme)
    local y,z,w = b.h+0.56,b.d/2+0.62,math.min(3.4,b.w*0.13)
    local metal,top = scheme.metal,y+1.35
    k:panel(0,y+0.28,z,2*w,0.56,metal)
    k:tri(-w,y+0.56,z,w,y+0.56,z,0,top,z,Masonry.shade(metal,1.22))
    for s=-1,1,2 do
        local a,c = s*w,0
        if s<0 then a,c = c,a end
        local low,high = s>0 and y+0.56 or top,s>0 and top or y+0.56
        k:tri(a,low,z,a,low,z-0.7,c,high,z-0.7,metal)
        k:tri(a,low,z,c,high,z-0.7,c,high,z,metal)
    end
    k:tri(w,y+0.56,z-0.7,-w,y+0.56,z-0.7,0,top,z-0.7,metal)
end

-- Bricks step out below the coping.
function Crests.corbels(k,b,color,scheme)
    moulding(k,b.w/2-0.02,b.h,b.d/2-0.1,bricks,Masonry.shade(color,0.88))
    k:panel(0,b.h+1.08,b.d/2+0.16,b.w+0.1,0.22,scheme.trim)
end

-- Somebody took the cornice down and rendered the wall.
function Crests.scar(k,b,color)
    k:panel(0,b.h+0.08,b.d/2+0.04,b.w-0.1,1.5,render)
    k:panel(0,b.h+0.9,b.d/2+0.045,b.w-0.1,0.12,Masonry.shade(color,0.7))
end

return Crests
