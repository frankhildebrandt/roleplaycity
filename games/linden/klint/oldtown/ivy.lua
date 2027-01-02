local M = require("games.linden.scenery.materials")
local leaves = M.palette(M.leaves,{0x3d5630,0x4c6538,0x5b7340,0x35492c})
local rows,tufts = 8,5

-- How far the creeper reaches from the corner: a thin stem beside the shopfront, a wide crown above it, thinning towards the tip.
local function reach(seed,i,y,top)
    if y<3.7 then return 0.28+(seed+i*5)%4*0.06 end
    local t = (y-3.7)/(top-3.7)
    return 0.25+1.15*(1-t)^0.6+(seed+i*i*7)%5*0.08
end

-- Returns a pen for counter-clockwise triangles measured from the overgrown corner, mirrored for a corner on the left.
local function sheet(k,b,side,out)
    local edge = b.w/2-0.05
    return function(x1,y1,x2,y2,x3,y3,color)
        x1,x2,x3 = edge-math.max(x1,0),edge-math.max(x2,0),edge-math.max(x3,0)
        if side<0 then x1,x2,x3,y2,y3 = -x1,-x3,-x2,y3,y2 end
        k:tri(x1,y1,out,x2,y2,out,x3,y3,out,color)
    end
end

-- Single shoots of leaves, turned and sized by the seed, break up the outline of one row.
local function fringe(tri,seed,i,width,y,step)
    for n=1,tufts do
        local roll = seed+i*13+n*29
        local x,height = width*(0.25+0.16*n),y-step*(roll%7)/7
        local size,turn = 0.17+roll%4*0.06,roll%11*0.57
        local function corner(a) return x-math.cos(turn+a)*size,height+math.sin(turn+a)*size end
        local x1,y1 = corner(0)
        local x2,y2 = corner(2.3)
        local x3,y3 = corner(4)
        tri(x1,y1,x2,y2,x3,y3,leaves[roll%#leaves+1])
    end
end

-- Creeper climbs the corner away from a side door. Near stages add loose shoots along the edge of the plain body.
return function(k,b)
    local seed = b.seed
    local side = seed%2==0 and -1 or 1
    local near = k.detail<2
    local top = math.min(b.h-0.9,6.4+seed%5*1.1)
    local step = (top-0.2)/rows
    local body,shoots = sheet(k,b,side,b.d/2+0.1),sheet(k,b,side,b.d/2+0.16)
    local u,v = 0.2,0.2
    for i=near and 1 or 2,rows,near and 1 or 2 do
        local y = 0.2+step*i
        local a = reach(seed,i,y,top)
        local color = leaves[(seed+i)%#leaves+1]
        body(u,v,0,v,0,y,color)
        body(u,v,0,y,a,y,color)
        if near then fringe(shoots,seed,i,a,y,step) end
        u,v = a,y
    end
end
