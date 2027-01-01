-- Tidebound, the wedding venue on the western cape of The Breakers. Two round decks join like a pair of rings: one
-- stands over the surf for the ceremony, the other lies in the sand for the feast. U runs along the shore, V out to sea.
local Site = {id="klinttides",name="Tidebound",description="Hochzeitsdeck am Westkap"}
local turn = math.rad(-35)
local c,s = math.cos(turn),math.sin(turn)

Site.origin = {x=627,z=12990}
Site.turn = turn
Site.vows = {v=0,r=8.5,y=-1}
Site.feast = {v=-29,r=9.5,y=0.36}
-- A stone ring closes the boards of both decks.
Site.rim = 0.42
Site.ramp = {v1=-19.9,v2=-8.35,half=1.5}
-- The couple stands on a low round stage in the middle of all rows.
Site.stage = {v=4.9,r=3,h=0.16}
Site.floor = {r=3.3,h=0.014}

function Site.point(u,v)
    return Site.origin.x+u*c+v*s,Site.origin.z+v*c-u*s
end

function Site.locate(x,z)
    local dx,dz = x-Site.origin.x,z-Site.origin.z
    return dx*c-dz*s,dx*s+dz*c
end

-- Guests arrive at the edge of the feast and look over both decks to the sea.
Site.x,Site.z = Site.point(0,Site.feast.v-8.2)
Site.yaw = turn+math.pi
local x,z = Site.point(0,-15)
Site.area = {x=x,z=z,rx=24,rz=27}

return Site
