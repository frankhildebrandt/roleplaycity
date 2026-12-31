local Game = require("games.linden")
local Frame = require("games.linden.scenery.city.frame")
local Scenes = require("games.linden.klint.furniture.scenes")
local Walk = require("games.linden.klint.sidewalk")
local bounds = require("games.linden.klint.plan").bounds

-- Check both visible detail levels without building the rest of the block.
local function count(cell,item,detail)
    local n = 0
    local function draw() n = n+1 end
    local g = {box=draw,triangle=draw,tube=draw,oval=draw,hem=function() end,vertexCount=function() return n end}
    item.model.draw(Frame.new(g,cell,item,detail),item)
    return n
end

return function(world)
    local seen = {}
    world.grid:visit(bounds.left,bounds.top,bounds.right,bounds.bottom,function(cell)
        for _,item in ipairs(cell.furniture or {}) do
            if Scenes[item.kind] then
                local aisle = cell.z+cell.sz*14.55
                assert(not cell.nightlife and world:blocked(item.x,item.z,Game.radius),item.kind)
                for s=-1,1,2 do
                    local edge = item.x+s*item.w/2
                    assert(math.abs(Walk.lift(edge,item.z)-item.y)<0.001,item.kind)
                    assert(not world:blocked(edge,aisle,Game.radius),item.kind)
                end
                local far = count(cell,item,1)
                assert(far>0 and far<count(cell,item,0),item.kind)
                seen[item.kind] = true
            end
        end
    end)
    for kind,model in pairs(Scenes) do
        if type(model)=="table" then assert(seen[kind],kind) end
    end
end
