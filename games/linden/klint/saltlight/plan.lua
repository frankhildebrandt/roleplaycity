local Site = require("games.linden.klint.saltlight.site")
local Pools = require("games.linden.klint.saltlight.pools")
local Trail = require("games.linden.klint.saltlight.trail")
local min,max,abs,floor = math.min,math.max,math.abs,math.floor
local levels,court,house,stairs = Site.levels,Site.court,Site.hall,Site.stairs
local deck,quiet,stage,treads,parking = Site.deck,Site.quiet,Site.stage,Site.treads,Site.parking
local Plan = {}

local function within(r,u,v)
    return u>=r.u1 and u<=r.u2 and v>=r.v1 and v<=r.v2
end

-- The forecourt rises evenly from the pavement and is level in front of the portal.
function Plan.slope(u)
    local t = min(1,max(0,(u-court.u1)/(court.flat-court.u1)))
    return court.low+(levels.deck-court.low)*t
end

local function drive(v)
    for _,d in ipairs(Site.drives) do
        if v>=d.v1 and v<=d.v2 then return true end
    end
end

local function arrival(u,v)
    if u>=court.u1 and u<court.u2 and abs(v)<=court.v then return Plan.slope(u) end
    if u>=Site.reach and u<court.u1 and drive(v) then return court.low end
end

-- The flight climbs towards the road and ends on a landing beside the roof terrace.
function Plan.flight(u,v)
    if v<stairs.v1 or v>stairs.v2 or u<stairs.top or u>stairs.u2 then return end
    local step = min(stairs.count,floor((stairs.u2-u)/(stairs.u2-stairs.u1)*stairs.count)+1)
    return levels.deck+(levels.roof-levels.deck)*step/stairs.count
end

-- Three steps lead up to the quiet terrace along its southern edge.
local function terrace(u,v)
    if not within(quiet,u,v) then return end
    local s = quiet.steps
    local depth = (quiet.v2-v)/s.tread
    if u<s.u1 or depth>=s.count then return levels.quiet end
    return levels.deck+(levels.quiet-levels.deck)*(floor(depth)+1)/s.count
end

local function descent(u,v)
    local n = floor((u-treads.u)/treads.depth)+1
    if u<treads.u or n>treads.count then return end
    for _,d in ipairs(Site.descents) do
        if v>=d.v1 and v<=d.v2 then
            return levels.deck+(Site.beach.y-levels.deck)*n/(treads.count+1)
        end
    end
end

-- Behind the far edge of the large pool the deck leaves a gap, so its water seems to end in the sea.
local function boards(u,v)
    if not within(deck,u,v) or u<house.u2 and v>house.v2 or u<stairs.top-0.14 and v<house.v1 then return end
    local p = Site.pools[1]
    if u>p.u2 and abs(v)<p.v2+0.4 then return end
    return within(stage,u,v) and levels.stage or within(stage.steps,u,v) and stage.steps.y or levels.deck
end

local function lot(x,z)
    local dx,dz = x-parking.x,z-parking.z
    local u,v = dx*parking.c-dz*parking.s,dx*parking.s+dz*parking.c
    if abs(u)<=parking.w/2 and abs(v)<=parking.d/2 then return parking.y end
    if abs(u)<=3.2 and v>0 and v<=parking.road then return parking.y end
end

-- The walking surface and what it is made of. The pavement keeps its own height where a drive crosses it.
function Plan.surface(x,z)
    local u,v = Site.locate(x,z)
    local y = Pools.height(u,v)
    if y then return y,"wet" end
    y = terrace(u,v) or Plan.flight(u,v) or descent(u,v)
    if y then return y,"paving" end
    y = boards(u,v)
    if y then return y,y==levels.stage and "wood" or "paving" end
    y = arrival(u,v)
    if y then return y,"paving",u<court.u1 end
    y = lot(x,z)
    if y then return y,"asphalt",true end
    local gap
    gap,y = Trail.nearest(x,z)
    if gap<=0 then return y,"wood" end
end

-- The roof terrace covers the northern wing and begins at the landing of its stairs.
function Plan.roof(u,v)
    local north = u>=house.u1 and u<=house.u2 and v>=house.v1 and v<=-house.passage
    local landing = u>=stairs.top and u<=stairs.u1 and v>=stairs.v1 and v<house.v1
    return (north or landing) and levels.roof or nil
end

-- Metres to the nearest built part, negative inside. The car park and the footpath count as well.
function Plan.gap(x,z)
    local u,v = Site.locate(x,z)
    local function box(u1,u2,v1,v2) return max(u1-u,u-u2,v1-v,v-v2) end
    local dx,dz = x-parking.x,z-parking.z
    local a,b = dx*parking.c-dz*parking.s,dx*parking.s+dz*parking.c
    return min(box(Site.reach,deck.u1,-court.v,court.v),box(deck.u1,deck.u2,deck.v1,22),box(12,deck.u2,22,deck.v2),
        box(quiet.u1,quiet.u2,quiet.v1,quiet.v2),max(abs(a)-parking.w/2,abs(b)-parking.d/2),
        max(abs(a)-3.2,-b,b-parking.road),(Trail.nearest(x,z)))
end

return Plan
