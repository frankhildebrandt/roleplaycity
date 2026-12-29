local Airfield = require("games.linden.klint.airport.airfield")
local Arrivals = {}

-- A busy saved spot must never move a passenger across security or a cell partition.
function Arrivals.zone(x,z)
    if not Airfield.contains(x,z) then return end
    if x < 48 or x > 120 or z > 13104 then return "apron" end
    if z < 13073 then
        if x>=105.8 then
            if z<13062.5 then return x<112.8 and "office" or "lockers" end
            if z>=13066.5 then return x<112.8 and "interrogation" or "armory" end
        end
        if x>=92 and z>=13062.5 then return "police" end
        return "exit"
    end
    if x >= 67.7 and x < 72 and z >= 13091 then return "washroom" end
    if x < 57 or x < 72 and z >= 13091 then
        if z < 13082 then return "interview1" end
        if z < 13091 then return "interview2" end
        return "group"
    end
    if x < 100 then
        if x>=91 and z<13083 then return "police-intake" end
        if x < 72 or z < 13083 then return "processing" end
        return "arrivals"
    end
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

-- Every new passenger starts at the same mark unless a group already occupies it.
local function stand(n,reset)
    if reset then return 79.25+0.92*(n%13),13086+0.92*math.floor(n/13),0 end
    if n == 0 then return 102.922,13132.060,math.rad(2.1) end
    return 104.8+1.05*((n-1)%16),13129.5-math.floor((n-1)/16),math.rad(2.1)
end

-- Keep the previous body in the world until the replacement profile has been saved.
function Arrivals.assign(sim,previous,fresh)
    local world, radius = sim.world, sim.game.radius
    for i = 0,previous.created and 220 or 127 do
        local x,z,yaw = stand(i,previous.created)
        if not world:blocked(x,z,radius)
            and not (world.vehicles and world.vehicles:blocked(x,z,radius))
            and not (world.occupants and world.occupants:occupied(previous,x,z,world:height(x,z),radius))
            and not reserved(sim.players,previous,x,z,radius) then
            fresh.x,fresh.z,fresh.yaw = x,z,yaw
            return true
        end
    end
    return false
end

return Arrivals
