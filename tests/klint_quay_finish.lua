local Plan = require("games.linden.klint.plan")
local Quays = require("games.linden.klint.quays")
local Waterfront = require("games.linden.klint.waterfront")
local Terrain = require("games.linden.island.terrain")
local M = require("games.linden.scenery.materials")
local abs, floor = math.abs, math.floor
local seams, sections, shared = {}, 0, 0
local slabs = 0
local gaps, widest, where = 0, 0, ""
local low, high = math.huge, -math.huge

local function bed(x,z)
    return Terrain.bed(x,z,Terrain.sample(x,z))
end

-- Cancel internal vertical edges, leaving the two actual ends of the folded band.
local function boundary(edges,x,y,z,u,v,w)
    if abs(x-u)+abs(z-w)>1e-6 then return end
    local key = ("%.6f/%.6f"):format(x,z)
    local other = edges[key]
    if other then
        assert(abs(y-other.v)+abs(v-other.y)<1e-6)
        edges[key] = nil
    else
        edges[key] = {x=x,y=y,z=z,v=v}
    end
end

-- Use the centreline only to find the neighbour. Both ends must meet in world space.
local function seam(p,c,s,edge)
    local half = edge.x*c-edge.z*s>0 and p.w/2 or -p.w/2
    local key = ("%.5f/%.5f"):format(p.x+half*c,p.z-half*s)
    local x,z = p.x+edge.x,p.z+edge.z
    local y = math.max(edge.y,edge.v)
    local other = seams[key]
    if other then
        local gap = math.sqrt((x-other.x)^2+(z-other.z)^2)
        if gap>1e-6 then gaps = gaps+1 end
        if gap>widest then widest,where = gap,key end
        assert(abs(edge.y-other.v)+abs(edge.v-other.y)<1e-6)
        shared = shared+1
    end
    seams[key] = {x=x,y=edge.y,z=z,v=edge.v}
    low, high = math.min(low,y), math.max(high,y)
end

-- The slab behind the coping lies flat just above the land and faces the sky.
local function slab(a,b,c,up)
    assert(up>0 and math.min(a,b,c)>0.015 and math.max(a,b,c)<0.03,"Slab is not flat")
    slabs = slabs+1
end

local function check(p,cell)
    local c,s = math.cos(p.yaw), math.sin(p.yaw)
    local dx,dz = p.x-cell.x,p.z-cell.z
    local bevels, heads, feet, wear, salt = 0,0,0,0,0
    local g, edges = {box=function() end}, {}

    -- Check the open feet against the triangles the player sees, then undo the wall yaw.
    local function point(x,y,z,material)
        if material == M.iron and y < Terrain.sea then
            assert(Terrain.interpolate(p.x+x,p.z+z,bed) > y)
            feet = feet+1
        end
        return x*c-z*s, y-p.y, x*s+z*c
    end

    -- Steel faces must point away from a point inside both the shaft and its collar.
    function g:triangle(x,y,z,u,v,w,a,b,d,color)
        local material = color-color%0x1000000
        x,z,u,w,a,d = x-dx,z-dz,u-dx,w-dz,a-dx,d-dz
        if material == M.salt then
            boundary(edges,x,y,z,u,v,w)
            boundary(edges,u,v,w,a,b,d)
            boundary(edges,a,b,d,x,y,z)
        end
        x,y,z = point(x,y,z,material)
        u,v,w = point(u,v,w,material)
        a,b,d = point(a,b,d,material)
        if p.paved and math.min(z,w,d)>0.7 then return slab(y+p.y,v+p.y,b+p.y,(w-z)*(a-x)-(u-x)*(d-z)) end
        local nx = (v-y)*(d-z)-(w-z)*(b-y)
        local ny = (w-z)*(a-x)-(u-x)*(d-z)
        local nz = (u-x)*(b-y)-(v-y)*(a-x)
        if material == M.salt then
            salt = salt+1
            assert(math.max(abs(x),abs(u),abs(a))<p.w/2+0.035,"Salt extends past the concrete end")
            if abs(nx)>1e-6 then
                assert(nx*x>0 and abs(nz)<1e-6)
                assert(abs(x)>p.w/2+0.025 and math.max(z,w,d)<0)
            else
                assert(nz < 0 and z < -0.71)
            end
            if v+p.y > Terrain.sea and b+p.y < Terrain.sea then
                assert(math.min(y,v)+p.y>Terrain.sea+0.51 and math.max(y,v)+p.y<Terrain.sea+0.71)
            end
            return
        end
        local center = floor(3*x/p.w+0.5)*p.w/3
        assert(material == M.iron and (x-center)*nx+(y+0.58)*ny+(z+0.82)*nz > 0)
        if abs(nx)>1e-6 and abs(nz)>1e-6 then
            assert(abs(abs(nx)+nz)<1e-6)
            bevels = bevels+1
        end
        if ny>1e-6 and abs(y+0.04)<1e-6 then heads = heads+1 end
        if abs(z+0.994)<1e-6 then
            assert(math.max(abs(x-center),abs(u-center),abs(a-center))<0.167)
            wear = wear+1
        end
    end
    Waterfront.draw(g,{x=cell.x,z=cell.z,walls={setmetatable({moorage=false},{__index=p})}},0)
    local ends = 0
    for _,edge in pairs(edges) do
        seam(p,c,s,edge)
        ends = ends+1
    end
    assert(ends==2 and salt<=8)
    assert(bevels == 12 and heads == 12 and feet > 0 and wear == 4)
    sections = sections+1
end

local bounds = Plan.bounds
for x=floor(bounds.left/48)*48,bounds.right+24,48 do
    for z=floor(bounds.top/48)*48,bounds.bottom+24,48 do
        local cell = {x=x,z=z,solids={}}
        Quays.populate(cell)
        for _,p in ipairs(cell.walls or {}) do check(p,cell) end
    end
end
assert(sections==800 and shared==795 and high-low>0.1)
assert(slabs>6000,slabs)
assert(gaps==0,("%d open tide seams, widest %.6f m at %s"):format(gaps,widest,where))
print(("Klint · %d beveled pilings, %d matching tide seams"):format(3*sections,shared))
