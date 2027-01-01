local Site = require("games.linden.klint.hospital.site")
local Storeys = require("games.linden.klint.hospital.storeys")
local cabin = require("games.linden.klint.hospital.cabin")
local partition = require("games.linden.klint.hospital.partition")
local x,z = Site.lift.x,Site.lift.z
local Lift = {name="EAST CUT    /    ELEVATOR",order={},names={}}
local white,steel = 0xe9e6da,0xa9b0ae

for n=Site.top,0,-1 do
    Lift.order[#Lift.order+1] = n
    Lift.names[n] = n.."     "..Storeys[n][1]
end

function Lift.cabin(p)
    if math.abs(p.x-Site.x-x)<1.35 and math.abs(p.z-Site.z-z)<1.6 then return Lift end
end

-- A car deep enough for a bed backs onto the east stairwell. Its doors open towards the reception.
function Lift.build(b)
    for s=-1,1,2 do
        partition(b,x+s*1.62,z,0.14,3.9)
        b:wall(x+s*1.245,1.25,z+1.85,0.89,2.5,0.28,white)
        b:box(x+s*1.3,0.07,z+1.86,0.82,0.14,0.3,0x125359)
    end
    b:wall(x,3.23,z+1.85,3.38,1.46,0.28,white)
    b:solid(x,2.66,z,3.1,0.1,3.5)
    b:part(cabin.landing,x,0,z+1.99,0)
    b:part(cabin.car,x,0,z,0,b.floor)
    b:sign(tostring(b.floor),x,2.79,z+2.06,0.2,0,0xffcb71)
    b:sign(tostring(b.floor),x+1.44,1.66,z+1.15,0.09,-90,0xffcb71)
    b:box(x,2.5,z+2,1.9,0.02,0.05,steel)
    b:light(x,2.15,z,3.6,0xfff3de,0.9)
    b:door(x,z+1.85,1.6,0,"lift")
end

return Lift
