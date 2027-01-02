local Site = require("games.linden.klint.saltlight.site")
local Plan = require("games.linden.klint.saltlight.plan")
local Planting = require("games.linden.klint.planting")
local F = require("games.linden.klint.saltlight.finish")
local Deck = {}
local y,house,quiet,stairs = Site.levels.deck,Site.hall,Site.quiet,Site.stairs
local pool,far = Site.pools[1],Site.deck.u2
-- Highest step onto a slab in metres. Whoever stands in a pool has to use its steps.
local riser = 0.35

-- The slabs leave out the pool and the gap behind its far edge. West of the sea front they end at the house, just behind
-- the faces of its walls.
local slabs = {
    {0.01,stairs.top-0.13,house.v1+0.01,house.v2-0.01},{stairs.top-0.13,house.u2,-23,house.v2-0.01},{house.u2,pool.u1,-23,22},{pool.u1,pool.u2,-23,pool.v1},{pool.u1,pool.u2,pool.v2,22},
    {pool.u2,far,-23,pool.v1-0.4},{pool.u2,far,pool.v2+0.4,22},
    {12,17,22,36.5},{17,33,22,28},{33,far,22,36.5},
}

local function joints(k,u1,u2,v1,v2,top)
    for u=math.ceil(u1/1.2)*1.2,u2,1.2 do k:joint(u,top+0.002,(v1+v2)/2,0.014,v2-v1,0.6) end
    for v=math.ceil(v1/1.2)*1.2,v2,1.2 do k:joint((u1+u2)/2,top+0.002,v,u2-u1,0.014,0.6) end
end

local function slab(b,u1,u2,v1,v2,top)
    b:box(u1,u2,v1,v2,-0.5,top,F.stone)
    b:solid(u1,u2,v1,v2,-1,top,riser)
    b:draw((u1+u2)/2,(v1+v2)/2,0,function(k) joints(k,u1,u2,v1,v2,top) end)
end

-- The quiet terrace leaves out the smaller pool as well.
local function terrace(b)
    local p,s = Site.pools[2],quiet.steps
    local edge = quiet.v2-s.count*s.tread
    for _,r in ipairs({{quiet.u1,p.u1,quiet.v1,edge},{p.u2,quiet.u2,quiet.v1,edge},{p.u1,p.u2,quiet.v1,p.v1},
        {p.u1,p.u2,p.v2,edge},{quiet.u1,s.u1,edge,quiet.v2}}) do
        slab(b,r[1],r[2],r[3],r[4],Site.levels.quiet)
    end
    for i=1,s.count do
        local v,top = quiet.v2-(i-1)*s.tread,Plan.surface(Site.point(20,quiet.v2-(i-0.5)*s.tread))
        b:box(s.u1,quiet.u2,v-s.tread,v,y-0.1,top,F.coping)
        b:box(s.u1,quiet.u2-0.01,v-0.02,v+0.006,top-0.05,top-0.03,F.glow,0)
    end
end

-- Low planters with sea grass stand on the edges towards the beach. The stairs to the sand stay open.
local function planter(b,u1,u2,v1,v2,base)
    b:wall(u1,u2,v1,v2,base,base+0.42,F.lime)
    b:box(u1+0.08,u2-0.08,v1+0.08,v2-0.08,base+0.42,base+0.43,F.soil)
    local u,v,wide = (u1+u2)/2,(v1+v2)/2,u2-u1>v2-v1
    b:draw(u,v,1,function(k)
        Planting.border(k:at(u,base+0.43,v,wide and 0 or -90),(wide and u2-u1 or v2-v1)-0.1,math.floor(u1*3+v1),true)
    end)
end

local function edges(b)
    planter(b,far-0.62,far,-23,-15.3,y)
    planter(b,far-0.62,far,-8.7,-6.5,y)
    planter(b,far-0.62,far,6.5,8.7,y)
    planter(b,far-0.62,far,15.3,26,y)
    planter(b,26.2,far-0.7,-23,-22.4,y)
    planter(b,quiet.u2-0.6,quiet.u2,quiet.v1,quiet.v2-1,Site.levels.quiet)
    planter(b,quiet.u1,quiet.u2-0.7,quiet.v1,quiet.v1+0.6,Site.levels.quiet)
end

local function descents(b)
    local t = Site.treads
    for _,d in ipairs(Site.descents) do
        for i=1,t.count do
            local u = t.u+(i-1)*t.depth
            local top = Plan.surface(Site.point(u+t.depth/2,(d.v1+d.v2)/2))
            b:box(u,u+t.depth,d.v1,d.v2,-0.5,top,F.coping)
            b:box(u-0.006,u+0.02,d.v1+0.1,d.v2-0.1,top+0.1,top+0.12,F.glow,0)
        end
        for _,v in ipairs({d.v1-0.3,d.v2}) do b:wall(t.u,t.u+t.count*t.depth,v,v+0.3,-0.5,y,F.lime) end
        b:light(t.u+1,1.2,(d.v1+d.v2)/2,5,F.warm,0.55)
    end
end

-- The closed flight leans against the northern gable.
local function flight(b)
    local s,roof = stairs,Site.levels.roof
    local tread,rise = (s.u2-s.u1)/s.count,(roof-y)/s.count
    for i=1,s.count do
        local u,top = s.u2-i*tread,y+i*rise
        b:box(u,u+tread,s.v1,s.v2,top-rise-0.02,top,F.coping,2)
        b:box(u,u+tread,s.v1-0.14,s.v1,y-0.1,top+0.95,F.lime)
        b:solid(u,u+tread,s.v1,s.v2,y,top,riser)
        b:solid(u,u+tread,s.v1-0.14,s.v1,y,top+0.95)
    end
    b:wall(s.top-0.14,s.u1,s.v1-0.14,s.v1,y-0.1,roof+1,F.lime)
    b:wall(s.top-0.14,s.top,s.v1,house.v1,y-0.1,roof+1,F.lime)
    b:box(s.top,s.u1,s.v1,s.v2,roof-0.3,roof,F.coping)
    b:solid(s.top,s.u1,s.v1,s.v2,y,roof,riser)
    b:box(s.top,s.u2,s.v2,house.v1,y,roof-0.3,F.lime,2)
    b:light(6.5,3.9,s.v1+0.3,4.6,F.warm,0.6)
end

-- A strip of brass marks the axis from the portal to the pool.
local function axis(b)
    for s=-1,1,2 do b:box(0.4,pool.u1-0.6,s*1.2-0.025,s*1.2+0.025,y-0.01,y+0.004,F.brass,1) end
end

function Deck.build(b)
    for _,s in ipairs(slabs) do slab(b,s[1],s[2],s[3],s[4],y) end
    b:solid(pool.u2,far,pool.v1-0.4,pool.v2+0.4,-1,pool.water)
    terrace(b)
    edges(b)
    descents(b)
    flight(b)
    axis(b)
end

return Deck
