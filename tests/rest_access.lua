local Game = require("games.linden")
local Levels = require("games.linden.levels")

-- Match the furniture to its actual deck, including buildings with different storey heights.
local function storey(world,bed)
    if math.abs(world:height(bed.x,bed.z)-bed.item.y)<0.25 then return 0 end
    for floor=1,6 do
        if Levels.supports(world.objects,floor,bed.x,bed.z) then
            local y = Levels.view(world,floor):height(bed.x,bed.z)
            if math.abs(y-bed.item.y)<0.25 then return floor end
        end
    end
    error("No floor beneath bed "..bed.id)
end

-- A door, seat or bedside table may cover the foot. Try the aisles on both sides.
return function(world, bed)
    local floor = storey(world,bed)
    local layer = Levels.view(world, floor)
    local player = Game.spawn(1,"Nora")
    player.state.floor = floor
    local function clear(edge)
        for side=-1,1 do
            player.x,player.z = bed:point(edge(side*0.12))
            player.yaw = math.atan2(player.x-bed.x,player.z-bed.z)
            if layer:blocked(player.x,player.z,Game.radius) then return false end
            local action,target = Game.interaction(world,player,{player})
            if action~="rest" or target~=bed then return false end
        end
        return true
    end
    local function foot(offset) return offset,bed.halfLength+0.45 end
    if clear(foot) then return floor,foot,false end
    for sign=-1,1,2 do
        local function aisle(offset) return sign*(bed.halfWidth+0.45),offset end
        if clear(aisle) then return floor,aisle,true end
    end
    error(("No access to bed %d at %.2f / %.2f on floor %d"):format(bed.id,bed.x,bed.z,floor))
end
