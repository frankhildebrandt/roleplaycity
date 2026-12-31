local Levels = require("games.linden.levels")
local Access = {}

-- The keypad beside a door that is meant to stay locked.
function Access.fit(b,x,z)
    for s=-1,1,2 do
        local v = z+s*0.25
        b:box(x,1.31,v,0.205,0.358,0.095,0x1b2932)
        b:box(x,1.38,v+s*0.052,0.158,0.11,0.024,0x015abcc5)
        for i=-1,1 do
            for j=0,2 do b:box(x+i*0.05,1.29-j*0.044,v+s*0.051,0.033,0.026,0.014,0x9ea8ac) end
        end
    end
end

-- The closest door a job may lock, if somebody has the hands free for it. Houses keep the locks of their flats.
function Access.door(world,p)
    local s = p and p.state
    if not s or p.flight or s.car or s.sitting or s.carry or s.lift or s.ragdoll or s.depth then return end
    local door = Levels.view(world,s.floor):nearDoor(p,2.5)
    return door and door.lockId and not door.building and door
end

return Access
