local Site = require("games.linden.klint.saltlight.site")
local Pools = {steps=5,tread=0.35,ledge=0.3,rim=0.5}

local function inside(p,u,v,margin)
    return u>p.u1-margin and u<p.u2+margin and v>p.v1-margin and v<p.v2+margin
end

-- Height of the floor in the pool below a place.
function Pools.height(u,v)
    for _,p in ipairs(Site.pools) do
        if inside(p,u,v,0) then
            local along,top = u-p.u1-p.shelf,p.deck-Pools.ledge
            local step = math.max(0,math.min(Pools.steps,math.floor(along/Pools.tread)+1))
            return top+(p.floor-top)*step/Pools.steps
        end
    end
end

-- Level of the still water. It counts up to half a metre beside a pool, so somebody at the edge can step in.
function Pools.level(x,z)
    if not Site.near(x,z) then return end
    local u,v = Site.locate(x,z)
    for _,p in ipairs(Site.pools) do
        if inside(p,u,v,Pools.rim) then return p.water end
    end
end

-- Somebody who left the game here wakes up beside the steps of the pool instead of in the water.
function Pools.ashore(x,z)
    if not Site.near(x,z) then return x,z end
    local u,v = Site.locate(x,z)
    for _,p in ipairs(Site.pools) do
        if inside(p,u,v,0) then return Site.point(p.u1-0.9,v) end
    end
    return x,z
end

return Pools
