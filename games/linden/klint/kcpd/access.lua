local Site = require("games.linden.klint.kcpd.site")
local Access = {}

-- A second replicated bit per door belongs to the world, not to the shared building.
function Access.fit(b,door,x,z)
    door.lockId = door.id + 100000
    for s=-1,1,2 do
        local v = z+s*0.25
        b:box(x,1.31,v,0.205,0.358,0.095,0x1b2932)
        b:box(x,1.38,v+s*0.052,0.158,0.11,0.024,0x015abcc5)
        for i=-1,1 do
            for j=0,2 do b:box(x+i*0.05,1.29-j*0.044,v+s*0.051,0.033,0.026,0.014,0x9ea8ac) end
        end
    end
end

function Access.near(p)
    local s = p and p.state
    if not s or s.floor~=4 or p.flight or s.car or s.sitting or s.carry or s.lift or s.ragdoll then return end
    local x,z = p.x-Site.x,p.z-Site.z
    return math.abs(x)<0.98 and math.abs(z-20)<1.28 or math.abs(x-Site.flightWidth/2)<Site.flightWidth/2 and math.abs(z-(Site.start-0.62))<1.28
end

function Access.door(world,p)
    if not Access.near(p) then return end
    for _,d in ipairs(world.objects.kcpdDoors) do
        if d.lockId and d:reachable(p) then return d end
    end
end

return Access
