local Locations = {
    desk={name="Conway Car Rental",x=131,z=13037.53},
    pickup={{x=120.8,z=13046.6,yaw=0},{x=124.1,z=13046.6,yaw=0},{x=127.4,z=13046.6,yaw=0}},
    stations=require("games.linden.klint.rental.stations"),
}

function Locations.counter(p)
    local s = p.state
    return math.abs(p.x-Locations.desk.x)<=1.55 and p.z>=13036.15 and p.z<=13038.1
        and not p.flight and not s.sitting and not s.car and not s.carry and not s.ragdoll
        and not s.lift and not s.bed and not s.climb and not s.activity and (s.floor or 0)==0
end

function Locations.terminal(p)
    if Locations.counter(p) then return Locations.desk end
    if p.flight or p.state.car or p.state.sitting or p.state.lift or (p.state.floor or 0)~=0 then return end
    for _,s in ipairs(Locations.stations) do
        if (p.x-s.terminalX)^2+(p.z-s.terminalZ)^2<=1.85^2 then return s end
    end
end

-- Accept both parking directions. A car on the through street must not count.
function Locations.parked(car,s)
    if not car or math.abs(car.speed)>0.05 then return false end
    if s==Locations.desk then
        for _,bay in ipairs(Locations.pickup) do
            if Locations.parked(car,bay) then return true end
        end
        return false
    end
    local x,z = car.x-s.x,car.z-s.z
    local c,d = math.cos(s.yaw),math.sin(s.yaw)
    return math.abs(x*c-z*d)<=1 and math.abs(x*d+z*c)<=1.65
        and math.abs(math.cos(car.yaw-s.yaw))>=0.87
end

function Locations.pressed(p)
    local s = Locations.terminal(p)
    if s and input.pressed(string.byte(s==Locations.desk and "E" or "F")) then return s end
end

return Locations
