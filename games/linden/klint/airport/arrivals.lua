local Airfield = require("games.linden.klint.airport.airfield")
local Arrivals = {}

-- A busy saved spot must never move a passenger across security or a cell partition.
function Arrivals.zone(x,z)
    if not Airfield.contains(x,z) then return end
    if x < 48 or x > 120 or z > 13104 then return "apron" end
    if z < 13073 then return "exit" end
    if x < 68 then
        if z < 13082 then return "interview1" end
        if z < 13091 then return "interview2" end
        return "group"
    end
    if x < 100 then return "arrivals" end
    if x < 111 then return "holding" end
    return math.min(5,1+math.floor((z-13073)/6))
end

local function reserved(players,previous,x,z,radius)
    for _,other in pairs(players) do
        if other ~= previous then
            local p = other.standing
            if p and (p.x-x)^2+(p.z-z)^2 < (2*radius)^2 then return true end
        end
    end
end

-- Keep the previous body in the world until the replacement profile has been saved.
function Arrivals.assign(sim,previous,fresh)
    local world, radius = sim.world, sim.game.radius
    for i = 0,127 do
        local n = (fresh.id-1+i)%128
        local x,z = 74.25+1.3*(n%16),13086+1.8*math.floor(n/16)
        if not world:blocked(x,z,radius)
            and not (world.vehicles and world.vehicles:blocked(x,z,radius))
            and not (world.occupants and world.occupants:occupied(previous,x,z,world:height(x,z),radius))
            and not reserved(sim.players,previous,x,z,radius) then
            fresh.x,fresh.z,fresh.yaw = x,z,0
            return true
        end
    end
    return false
end

return Arrivals
