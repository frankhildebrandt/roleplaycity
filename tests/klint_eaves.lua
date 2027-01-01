-- The roof line of the lower houses is the same from every distance and keeps clear of a neighbour 34 centimetres away.
local Eaves = require("games.linden.klint.houses.eaves")
local Kit = require("games.linden.scenery.buildings.kit")

local function ignore() end
local function recorder(list)
    return setmetatable({box=function(_,x,y,z,w,h,d) list[#list+1] = {x=x,y=y,z=z,w=w,h=h,d=d} end,
        vertexCount=function() return 0 end},{__index=function() return ignore end})
end

local function outline(b,detail)
    local list,text,reach,high = {},{},0,b.h
    local base = Eaves.draw(Kit.new(recorder(list),b,detail),b,0)
    for i,p in ipairs(list) do
        text[i] = ("%.3f %.3f %.3f %.3f %.3f %.3f"):format(p.x,p.y,p.z,p.w,p.h,p.d)
        reach,high = math.max(reach,math.abs(p.x)+p.w/2),math.max(high,p.y+p.h/2)
    end
    return table.concat(text,"|"),reach-b.w/2,high,base
end

local shapes,kinds = {},0
for _,style in ipairs({"tenement","estate","loft","quay","luxury"}) do
    for _,size in ipairs({{17.9,30,24},{24,22,28},{35,32,38},{35,32,60}}) do
        for seed=1,80 do
            local b = {kind="block",style=style,seed=seed,x=0,y=0,z=0,w=size[1],d=size[2],h=size[3],facing=1}
            local near,side,high,base = outline(b,0)
            for detail=1,3 do assert(outline(b,detail)==near,style.." changes its roof line") end
            assert(near~="" and side<(b.w<18 and 0.17 or 0.6),style.." reaches over its neighbour")
            assert(high<b.h+8.5 and base>=b.h and base<=high)
            if not shapes[near] then shapes[near],kinds = true,kinds+1 end
        end
    end
end
assert(kinds==14,kinds.." roof lines")

print(("PASS Klint eaves · %d roof lines"):format(kinds))
