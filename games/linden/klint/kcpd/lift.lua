local Site = require("games.linden.klint.kcpd.site")
local Lift = {order={3,2,1,0,4},names={
    [0]="G     Reception  /  Custody",
    "1     Investigations  /  Armory",
    "2     Command  /  Terrace",
    "R     Flight Deck",
    "B     Parking  /  Range",
}}

function Lift.inside(p)
    local s = p and p.state
    return s and not (p.flight or s.sitting or s.car or s.carry or s.bed or s.depth or s.lift or s.ragdoll or s.climb or s.activity==4)
        and math.abs(p.x-Site.x)<1.76 and math.abs(p.z-Site.z-22)<1.57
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
    local steel,oak,light = 0x526068,0x2a553826,0x01fff2cc
    for s=-1,1,2 do
        b:wall(1.95*s,1.58,22,0.12,3.16,4,steel)
        b:wall(1.48*s,1.58,20,1.04,3.16,0.14,steel)
        b:box(1.86*s,1.48,22,0.045,2.7,3.78,oak)
        b:box(1.78*s,0.97,22,0.08,0.07,3.68,0xceb987)
        b:box(1.02*s,1.32,19.89,0.065,2.64,0.055,light)
    end
    if b.floor~=3 then b:box(0,3.74,22,4,1.02,4,0x15131f27) end
    b:box(0,1.58,24.045,3.92,3.1,0.025,0x15121d26)
    b:wall(0,1.58,23.96,4,3.16,0.14,steel)
    b:box(0,1.56,23.85,3.74,2.82,0.04,oak)
    b:wall(0,2.85,20,2,0.6,0.16,steel)
    b:wall(0,3.2,22,4.14,0.15,4.16,steel)
    b:box(0,3.09,22,2.98,0.09,2.9,light)
    b:light(0,2.76,22,4.3,0xfff1de,0.84)
    b:sign("ELEVATOR    /    "..Lift.names[b.floor]:sub(1,1),0,2.84,19.88,0.168,180)
    b:box(0,1.52,23.79,2.74,1.64,0.06,0x142634)
    for i,n in ipairs(Lift.order) do
        local y = 2.45-i*0.305
        b:sign(Lift.names[n],0,y,23.74,0.105,180,n==b.floor and 0xffc15c or 0xe9f0e9)
        b:box(1.24,y,23.73,0.09,0.09,0.04,n==b.floor and light or steel)
    end
end

return Lift
