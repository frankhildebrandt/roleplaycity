local Parcels = require("games.linden.klint.oldtown.parcels")
local Collision = require("engine.world.collision")
local gates = require("games.linden.klint.saltlight.site").gates
local Entries = {}

for _,g in ipairs(gates) do
    Entries[#Entries+1] = Parcels.box(g.x,g.z,g.w,g.d,math.cos(g.yaw),math.sin(g.yaw))
end

-- The garage, paving and dropped kerb share the same centre line. A lot may bring the measures of its own drive.
function Entries.layout(b,depth)
    local side = b.seed%2==1 and 1 or -1
    local offset = (b.d+depth)/2
    b.garage = b.home=="villa" and b.w>=10.8 and b.y==0
    local drive = b.drive
    local width = drive and drive.w or b.garage and b.w/2+0.63 or 2.64
    local center = drive and drive.x or b.garage and -side*(width/2-1.24) or 0
    local x,z = b.x+center*b.cos+offset*b.sin,b.z-center*b.sin+offset*b.cos
    local p = Parcels.box(x,z,width,depth,b.cos,b.sin)
    p.center,p.top,p.stone = center,b.y+0.105,drive and drive.stone
    b.path = p
    if b.garage then
        local u,v = x+(depth/2+1.47)*b.sin,z+(depth/2+1.47)*b.cos
        Entries[#Entries+1] = Parcels.box(u,v,width-2.23,3.8,b.cos,b.sin)
    end
end

function Entries.clear(x,z)
    if x<408 or z<12500 then return true end
    for _,p in ipairs(Entries) do
        if Collision.overlaps(p,x,z,0.68) then return false end
    end
    return true
end

return Entries
