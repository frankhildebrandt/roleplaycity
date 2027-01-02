local Frame = require("games.linden.scenery.city.frame")
local stone = require("games.linden.scenery.materials").flags+0xa19a8c
local Paving = {}
local abs,min,max = math.abs,math.min,math.max

local function back(a,walk)
    local depth = walk and 1.7 or a.depth or 1.5
    return {x=a.x+depth*a.nx,z=a.z+depth*a.nz,y=walk and a.y+0.125 or 0.041+0.131*a.h}
end

-- Retain the actual back edge, including the drop across each garage entrance.
function Paving.record(edges,p)
    if p.x<408 or p.z<12500 then return end
    local a,b = back(p.a,p.walk),back(p.b,p.walk)
    edges:add({a,b},min(a.x,b.x)-6,min(a.z,b.z)-6,max(a.x,b.x)+6,max(a.z,b.z)+6)
end

-- Clip the facing pavement to the entrance width, in the coordinates of the house.
local function seam(edges,x,z,c,s,half)
    local points = {}
    local function project(a)
        local u,v = a.x-x,a.z-z
        return u*c-v*s,u*s+v*c
    end
    for _,pair in ipairs(edges:at(x,z) or {}) do
        local a,b = pair[2],pair[1]
        local l,h = project(a)
        local r,t = project(b)
        if r>l and l<half and r>-half then
            local function cut(u)
                local f = (u-l)/(r-l)
                local v = h+(t-h)*f
                if abs(v)<2.5 then
                    points[#points+1] = {x=u,z=v,y=a.y+(b.y-a.y)*f}
                end
            end
            cut(max(l,-half))
            if r>=half then cut(half) end
        end
    end
    table.sort(points,function(a,b) return a.x<b.x end)
    assert(points[1] and points[1].x==-half and points[#points].x==half,
        ("Missing pavement near %.2f / %.2f"):format(x,z))
    return points
end

-- The two ends of Crown Walk meet straight runs of the public pavement.
function Paving.landing(edges,p,sign)
    local c,s = p.nx*sign,-p.nz*sign
    local points = seam(edges,p.x,p.z,c,s,1.7)
    local a,b = points[1],points[#points]
    local shift,slope = (a.z+b.z)/2,(b.z-a.z)/3.4
    p.x,p.z = p.x+shift*s,p.z+shift*c
    p.nx,p.nz = p.nx+sign*slope*s,p.nz+sign*slope*c
    p.y = a.y-0.125
end

-- A drive may bring a stone of its own.
local function surface(k,p)
    local stone = p.stone or stone
    local l,r = p.center-p.w/2,p.center+p.w/2
    local z = p.flat
    k:tri(l,0.105,p.start,l,0.105,z,r,0.105,z,stone)
    k:tri(l,0.105,p.start,r,0.105,z,r,0.105,p.start,stone)
    for i=2,#p.seam do
        local a,b = p.seam[i-1],p.seam[i]
        k:tri(a.x,0.105,z,a.x,a.y,a.z,b.x,b.y,b.z,stone)
        k:tri(a.x,0.105,z,b.x,b.y,b.z,b.x,0.105,z,stone)
    end
end

-- The final paving course follows the street. Feet and wheels use the identical triangles.
function Paving.install(edges,height,houses)
    local g = {triangle=function(_,...) height:tri(...) end}
    for _,b in ipairs(houses) do
        local p = b.path
        if p then
            local x,z = p.x+p.d*p.sin/2,p.z+p.d*p.cos/2
            p.seam = seam(edges,x,z,p.cos,p.sin,p.w/2)
            p.start,p.flat = b.d/2,math.huge
            for _,a in ipairs(p.seam) do
                a.x,a.y,a.z = p.center+a.x,a.y-b.y,p.start+p.d+a.z
                p.flat = min(p.flat,a.z-1.32)
            end
            surface(Frame.new(g,{x=0,z=0},b,0),p)
        end
        local t = b.lot and b.lot.terrace
        if t then height.deck({x=t.x,z=t.z,c=t.cos,s=t.sin},t.w,t.d,t.top,stone) end
    end
end

local function side(k,p,a,left)
    local start,flat,stone = p.start,p.flat,p.stone or stone
    local x = a.x
    local function face(u,y,v,h)
        if left then u,v,y,h = v,u,h,y end
        k:tri(x,y,u,x,h,v,x,-0.45,v,stone)
        k:tri(x,y,u,x,-0.45,v,x,-0.45,u,stone)
    end
    face(start,0.105,flat,0.105)
    face(flat,0.105,a.z,a.y)
end

function Paving.draw(k,p,metal)
    surface(k,p)
    side(k,p,p.seam[1],true)
    side(k,p,p.seam[#p.seam],false)
    if k.detail>0 then return end
    for z=p.flat,p.start+0.4,-1.32 do
        k:box(p.center,0.108,z,p.w,0.006,0.019,metal)
    end
end

return Paving
