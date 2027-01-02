-- The roof line of the lower houses is the same from every distance and keeps clear of a neighbour 34 centimetres away.
-- The residential tower has a balcony on every floor of its columns, on the far level as well as close by.
local Block = require("games.linden.klint.homes.facade.block")
local Eaves = require("games.linden.klint.houses.eaves")
local Kit = require("games.linden.scenery.buildings.kit")

local function ignore() end
local function recorder(list)
    return setmetatable({box=function(_,x,y,z,w,h,d) list[#list+1] = {x=x,y=y,z=z,w=w,h=h,d=d} end,
        vertexCount=function() return 0 end},{__index=function() return ignore end})
end

-- The open sheets of a cornice count as the blocks around each of their triangles. The walls of a storey that steps back
-- may lose details, its roof is a block.
local function sheets(list,b)
    local g = recorder(list)
    function g.triangle(_,x,y,z,u,v,w,a,e,c)
        local x1,x2,y1,y2,z1,z2 = math.min(x,u,a),math.max(x,u,a),math.min(y,v,e),math.max(y,v,e),math.min(z,w,c),math.max(z,w,c)
        if math.max(-x1,x2)<b.w/2-1 and math.max(-z1,z2)<b.d/2-1 then return end
        list[#list+1] = {x=(x1+x2)/2,y=(y1+y2)/2,z=(z1+z2)/2,w=x2-x1,h=y2-y1,d=z2-z1}
    end
    return g
end

local function outline(b,detail)
    local list,text,reach,high = {},{},0,b.h
    local base = Eaves.draw(Kit.new(sheets(list,b),b,detail),b,0)
    for i,p in ipairs(list) do
        text[i] = ("%.3f %.3f %.3f %.3f %.3f %.3f"):format(p.x,p.y,p.z,p.w,p.h,p.d)
        reach,high = math.max(reach,math.abs(p.x)+p.w/2),math.max(high,p.y+p.h/2)
    end
    return table.concat(text,"|"),reach-b.w/2,high,base
end

-- Every 23 seeds choose the next design, and the longest list has eight of them.
local shapes,kinds = {},0
for _,style in ipairs({"tenement","estate","loft","quay","luxury"}) do
    for _,size in ipairs({{17.9,30,24},{24,22,28},{35,32,38},{35,32,60}}) do
        for seed=1,183 do
            local b = {kind="block",style=style,seed=seed,x=0,y=0,z=0,w=size[1],d=size[2],h=size[3],facing=1}
            local near,side,high,base = outline(b,0)
            for detail=1,3 do assert(outline(b,detail)==near,style.." changes its roof line") end
            assert(near~="" and side<(b.w<18 and 0.17 or 0.6),style.." reaches over its neighbour")
            assert(high<b.h+8.5 and base>=b.h and base<=high)
            if not shapes[near] then shapes[near],kinds = true,kinds+1 end
        end
    end
end
assert(kinds==58,kinds.." roof lines")

local checked
local world = require("engine.world").new(require("games.linden").layout)
world.grid:visit(620,12150,700,12230,function(cell)
    for _,b in ipairs(cell.homes or {}) do
        if b.type=="tower" then
            local balconies = {}
            for _,detail in ipairs({0,3}) do
                local list,floors = {},{}
                Block.draw(recorder(list),{x=b.x,z=b.z},b,detail)
                for _,p in ipairs(list) do
                    if math.abs(p.h-0.2)<1e-6 and p.w>4 and p.w<b.w/3 and math.abs(p.z)>b.d/2 then
                        floors[math.floor(p.y+0.5)] = true
                    end
                end
                local count = 0
                for _ in pairs(floors) do count = count+1 end
                balconies[#balconies+1] = count
            end
            assert(balconies[1]>=19 and balconies[1]==balconies[2],"Balconies on "..table.concat(balconies," and ").." floors")
            checked = true
        end
    end
end)
assert(checked)
print(("PASS Klint eaves · %d roof lines"):format(kinds))
