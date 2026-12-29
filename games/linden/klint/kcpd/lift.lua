local Site = require("games.linden.klint.kcpd.site")
local Lift = {doorWidth=1.6,order={3,6,5,2,1,0,4},names={
    [0]="G     Reception  /  Custody",
    "1     Patrol Office  /  Gym",
    "2     Divisions  /  Terrace",
    "R     Flight Deck",
    "B     Parking  /  Range",
    "3     Forensics  /  Briefing",
    "4     Chief  /  Deputy Chief",
}}

function Lift.inside(p)
    local s = p and p.state
    return s and not (p.flight or s.sitting or s.car or s.carry or s.bed or s.depth or s.lift or s.ragdoll or s.climb or s.activity==4)
        and math.abs(p.x-Site.x)<1.36 and math.abs(p.z-Site.z-22)<1.57
end

-- Keep the rider's cabin position, and refuse a landing occupied on the destination floor.
function Lift.ride(world,p,players,number,radius)
    if not Lift.inside(p) or not Lift.names[number] or number==(p.state.floor or 0) then return false end
    for _,other in pairs(players) do
        if other~=p and (other.state.floor or 0)==number and (other.x-p.x)^2+(other.z-p.z)^2<(2*radius)^2 then return false end
    end
    local level = require("games.linden.levels").view(world,number)
    if level:blocked(p.x,p.z,radius,p) then return false end
    p.state.floor,p.move,p.speed = number,nil,0
    return true
end

function Lift.build(b)
    require("games.linden.klint.kcpd.cabin")(b,Lift)
    local door = b:door(0,20,Lift.doorWidth,180,"lift")
    if b.floor==4 then require("games.linden.klint.kcpd.access").fit(b,door,1.19,20) end
end

return Lift
