local Plan = require("games.linden.klint.plan")
local Quays = require("games.linden.klint.quays")
local Waterfront = require("games.linden.klint.waterfront")
local Terrain = require("games.linden.island.terrain")
local M = require("games.linden.scenery.materials")
local abs, floor = math.abs, math.floor
local heights, sections, shared = {}, 0, 0
local low, high = math.huge, -math.huge

local function bed(x,z)
    return Terrain.bed(x,z,Terrain.sample(x,z))
end

-- A bridge may lower one wall without moving the salt line on either side.
local function seam(x,y,z)
    local key = ("%.5f/%.5f"):format(x,z)
    if heights[key] then
        assert(abs(y-heights[key]) < 1e-6)
        shared = shared+1
    end
    heights[key] = y
    low, high = math.min(low,y), math.max(high,y)
end

local function check(p)
    local c,s = math.cos(p.yaw), math.sin(p.yaw)
    local bevels, heads, feet, wear = 0,0,0,0
    local g = {box=function() end}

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
        x,y,z = point(x,y,z,material)
        u,v,w = point(u,v,w,material)
        a,b,d = point(a,b,d,material)
        local nx = (v-y)*(d-z)-(w-z)*(b-y)
        local ny = (w-z)*(a-x)-(u-x)*(d-z)
        local nz = (u-x)*(b-y)-(v-y)*(a-x)
        if material == M.salt then
            assert(nz < 0 and z < -0.71)
            if v+p.y > Terrain.sea and b+p.y < Terrain.sea then
                assert(math.min(y,v)+p.y>Terrain.sea+0.51 and math.max(y,v)+p.y<Terrain.sea+0.71)
                if abs(x+p.w/2) < 1e-6 then seam(p.x+x*c,y+p.y,p.z-x*s) end
                if abs(u-p.w/2) < 1e-6 then seam(p.x+u*c,v+p.y,p.z-u*s) end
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
    Waterfront.draw(g,{x=p.x,z=p.z,walls={p}},0)
    assert(bevels == 12 and heads == 12 and feet > 0 and wear == 4)
    sections = sections+1
end

local bounds = Plan.bounds
for x=floor(bounds.left/48)*48,bounds.right+24,48 do
    for z=floor(bounds.top/48)*48,bounds.bottom+24,48 do
        local cell = {x=x,z=z,solids={}}
        Quays.populate(cell)
        for _,p in ipairs(cell.walls or {}) do check(p) end
    end
end
assert(sections>750 and shared>750 and high-low>0.1)
print(("Klint · %d beveled pilings, %d matching tide seams"):format(3*sections,shared))
