local Site = require("games.linden.klint.saltlight.site")
local Pools = require("games.linden.klint.saltlight.pools")
local F = require("games.linden.klint.saltlight.finish")
local M = require("games.linden.scenery.materials")
local Basins = {}
local wall = 0.3
-- Clear water up close, a plain surface for the tiles in the distance.
local clear,plain = M.pane+0xa9dfe4,0x0346a0ae

local function floors(b,p)
    local v = (p.v1+p.v2)/2
    local function level(u) return Pools.height(u,v) end
    b:box(p.u1,p.u1+p.shelf,p.v1,p.v2,p.floor-0.2,level(p.u1+0.1),F.ledge,2)
    for i=1,Pools.steps do
        local u = p.u1+p.shelf+(i-1)*Pools.tread
        local last = i==Pools.steps and p.u2 or u+Pools.tread
        b:box(u,last,p.v1,p.v2,p.floor-0.2,level(u+0.1),i==Pools.steps and F.tile or F.ledge,2)
        b:box(u-0.03,u+0.004,p.v1,p.v2,level(u-0.1)-0.02,level(u-0.1)+0.004,F.night,1)
    end
end

-- A lit strip runs around the walls below the water line.
local function walls(b,p)
    local low,high = p.floor-0.2,p.deck
    b:box(p.u1,p.u2,p.v1-0.01,p.v1+0.01,low,high,F.tile,1)
    b:box(p.u1,p.u2,p.v2-0.01,p.v2+0.01,low,high,F.tile,1)
    b:box(p.u1-0.01,p.u1+0.01,p.v1,p.v2,low,high,F.ledge,1)
    b:box(p.u1+p.shelf,p.u2,p.v1+0.01,p.v1+0.03,p.water-0.3,p.water-0.26,F.strip,1)
    b:box(p.u1+p.shelf,p.u2,p.v2-0.03,p.v2-0.01,p.water-0.3,p.water-0.26,F.strip,1)
    for s=-1,1,2 do
        local v = s<0 and p.v1 or p.v2
        b:box(p.u1-0.3,p.u2+0.3,v-(s<0 and 0.3 or 0),v+(s<0 and 0 or 0.3),high-0.02,high+0.012,F.coping,1)
    end
    b:box(p.u1-0.3,p.u1,p.v1,p.v2,high-0.02,high+0.012,F.coping,1)
end

local function surface(b,p)
    local u,v,w,d = (p.u1+p.u2)/2,(p.v1+p.v2)/2,p.u2-p.u1,p.v2-p.v1
    b:draw(u,v,3,function(k) k:box(u,p.water-0.01,v,w-0.02,0.02,d-0.02,k.detail>1 and plain or clear) end)
    local count = math.floor(w/4)
    for i=1,count do
        b:light(p.u1+p.shelf+(w-p.shelf)*(i-0.5)/count,p.water+0.25,v,math.max(4,d*0.7),0x6fe3ee,0.75)
    end
end

-- The far wall of the large pool ends at the water line. What spills over falls into a channel of pebbles.
local function horizon(b,p)
    b:wall(p.u2,p.u2+wall,p.v1-0.4,p.v2+0.4,-0.5,p.water-0.005,F.tile)
    b:wall(Site.deck.u2-0.2,Site.deck.u2,p.v1-0.4,p.v2+0.4,-0.5,0.3,F.coping)
    b:box(p.u2+wall,Site.deck.u2-0.2,p.v1-0.4,p.v2+0.4,-0.1,0.1,F.gravel,2)
end

function Basins.build(b)
    for i,p in ipairs(Site.pools) do
        floors(b,p)
        walls(b,p)
        surface(b,p)
        if i>1 then b:box(p.u2,p.u2+0.3,p.v1,p.v2,p.deck,p.deck+0.012,F.coping,1) end
    end
    horizon(b,Site.pools[1])
    for s=-1,1,2 do
        b:draw(17,s*6,0,function(k)
            k:cord(0.022,F.brass,{16.1,0.72,s*5.2, 16.1,1.58,s*5.2, 17.3,1.42,s*5.2, 18.9,1.1,s*5.2, 18.9,0.42,s*5.2})
        end)
    end
end

return Basins
