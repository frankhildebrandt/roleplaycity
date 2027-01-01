local M = require("games.linden.scenery.materials")
local Site = require("games.linden.klint.breakers.estate.site")
local Paving = require("games.linden.klint.breakers.estate.paving")
local p = Site.pool
local Pool = {}
local coping,tile,water = M.concrete+0xe2dbcc,M.lacquer+0x2f7f8d,0x0346a0ae
local strip,steel = 0x186fe3ee,M.lacquer+0xc4ccd0

-- The steps at the western end lead down to the floor. Everywhere else the walls stand upright.
function Pool.height(u,v)
    if u<=p.u1 or u>=p.u2 or v<=p.v1 or v>=p.v2 then return end
    local step = math.min(p.steps,math.floor((u-p.u1)/p.tread)+1)
    return Paving.terrace+(p.floor-Paving.terrace)*step/p.steps
end

-- The walls end below the paving. A swimmer leaves over the steps, but anybody can jump in from the edge.
function Pool.solids(put)
    local u1,thick,h = p.u1+p.tread,0.3,p.water-p.floor
    local u,w = (u1+p.u2)/2,p.u2-u1
    put(u,p.v1-thick/2,w,thick,p.floor,h)
    put(u,p.v2+thick/2,w,thick,p.floor,h)
    put(p.u2+thick/2,(p.v1+p.v2)/2,thick,p.v2-p.v1+2*thick,p.floor,h)
end

function Pool.draw(k)
    local u,v,w,d = (p.u1+p.u2)/2,(p.v1+p.v2)/2,p.u2-p.u1,p.v2-p.v1
    k:box(u,p.water-0.02,v,w,0.04,d,water)
    if k.detail>1 then return end
    local y,high = (p.water+Paving.terrace)/2,Paving.terrace-p.water
    for s=-1,1,2 do
        k:box(u,y,v+s*(d/2-0.012),w,high,0.024,tile)
        k:box(u+s*(w/2-0.012),y,v,0.024,high,d,tile)
        k:box(u,p.water+0.014,v+s*(d/2-0.03),w,0.014,0.014,strip)
        k:box(u,Paving.terrace+0.012,v+s*(d/2+0.16),w+0.64,0.03,0.34,coping)
        k:box(u+s*(w/2+0.16),Paving.terrace+0.012,v,0.34,0.03,d,coping)
    end
    for s=-1,1,2 do
        local z = v+s*0.42
        for _,x in ipairs({p.u1-0.3,p.u1+0.75}) do k:post(x,Paving.terrace-(x>p.u1 and 0.6 or 0),z,0.02,x>p.u1 and 1.1 or 0.84,steel) end
        k:rod(p.u1-0.3,Paving.terrace+0.84,z,p.u1+0.75,Paving.terrace+0.5,z,0.02,steel,8)
    end
end

return Pool
