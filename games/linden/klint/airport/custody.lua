local Arrivals = require("games.linden.klint.airport.arrivals")
local Recovery = require("games.linden.economy.recovery")
local place = require("games.linden.character.position")
local Custody = {}
local cells, floor = 5, {x=114.4, z=13076, yaw=math.pi/2}

-- Fill empty cells first. The corridor behind the escort door only serves a completely crowded wing.
local function rooms(players, player)
    local list = {}
    for i = 1,cells do list[i] = {zone=i, count=0, x=floor.x, z=floor.z+6*(i-1), yaw=floor.yaw} end
    for _,other in pairs(players) do
        local room = other ~= player and list[Arrivals.zone(other.x,other.z)]
        if room then room.count = room.count+1 end
    end
    table.sort(list,function(a,b)
        if a.count ~= b.count then return a.count < b.count end
        return a.zone < b.zone
    end)
    list[#list+1] = {x=105, z=13084, yaw=floor.yaw}
    return list
end

-- Let go of everything on the spot, then wake up on the floor of a cell.
function Custody.detain(exchange, player)
    local sim, others = exchange.sim, {}
    for id,other in pairs(sim.players) do
        if other ~= player then others[id] = other end
    end
    sim.world.litters:discharge(player)
    Recovery.collapse(exchange, player)
    if player.economy.rest <= 0 then player.down = 2.4 end
    for _,room in ipairs(rooms(sim.players,player)) do
        if place(sim.world, player, others, 0, room, nil, sim.game.radius) then
            sim.interest:update(player)
            sim.world.occupants:update(player)
            return true
        end
    end
    return false
end

return Custody
