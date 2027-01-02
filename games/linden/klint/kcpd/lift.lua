local Site = require("games.linden.klint.kcpd.site")
local Hotels = require("games.linden.klint.hotels.sites")
local Lift = {doorWidth=1.6,order={3,6,5,2,1,0,4},names={
    [0]="G     Reception  /  Custody",
    "1     Patrol Office  /  Gym",
    "2     Divisions  /  Terrace",
    "R     Flight Deck",
    "B     Parking  /  Range",
    "3     Forensics  /  Briefing",
    "4     Chief  /  Deputy Chief",
}}

function Lift.at(p)
    local s = p and p.state
    if not s or p.flight and not p.hidden or s.sitting or s.car or s.carry or s.bed or s.depth or s.lift or s.ragdoll or s.climb or s.activity==4 then return end
    if math.abs(p.x-Site.x)<1.36 and math.abs(p.z-Site.z-22)<1.57 then return Lift end
    return Hotels.cabin(p) or require("games.linden.klint.parking.lift").cabin(p)
        or require("games.linden.klint.homes.lift").cabin(p)
        or require("games.linden.klint.hospital.lift").cabin(p)
        or require("games.linden.klint.townhall.lift").cabin(p)
end

function Lift.inside(p)
    return Lift.at(p)~=nil
end

-- Keep the rider's cabin position, and refuse a landing occupied on the destination floor. Nobody is in the way
-- of somebody hidden.
function Lift.ride(world,p,players,number,radius)
    local lift = Lift.at(p)
    if not lift or not lift.names[number] or number==(p.state.floor or 0) then return false end
    for _,other in pairs(players) do
        if other~=p and not p.hidden and (other.state.floor or 0)==number and (other.x-p.x)^2+(other.z-p.z)^2<(2*radius)^2 then return false end
    end
    local level = require("games.linden.levels").view(world,number)
    if level:blocked(p.x,p.z,radius,p) then return false end
    p.state.floor,p.move,p.speed = number,nil,0
    return true
end

function Lift.build(b)
    require("games.linden.klint.kcpd.cabin")(b,Lift)
    b:door(0,20,Lift.doorWidth,180,"lift")
    if b.floor==4 then require("games.linden.klint.kcpd.access").fit(b,1.19,20) end
end

return Lift
