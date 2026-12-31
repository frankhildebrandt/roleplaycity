local Lane = require("games.linden.klint.expressway.auxiliary")
local Buckets = require("engine.world.buckets")
local Belt = require("games.linden.klint.expressway.belt")
local Deck = require("games.linden.klint.expressway.deck")
local bins = Buckets.new(48)
local abs = math.abs

-- Every box is shared by the tiles it intersects, including the two halves of a street.
local function box(x,z,w,d,y,h,yaw,step,cushionJoules)
    local b = {x=x,z=z,w=w,d=d,y=y,h=h,volume=true,step=step or (y == 7.85 and 0.8 or nil)}
    b.cushionJoules = cushionJoules
    if yaw then
        b.cos,b.sin = math.cos(yaw),math.sin(yaw)
        w,d = abs(b.cos)*w+abs(b.sin)*d,abs(b.cos)*d+abs(b.sin)*w
    end
    bins:add(b,x+24-w/2,z+24-d/2,x+24+w/2,z+24+d/2)
end

for _,p in ipairs(Belt.spans) do
    box(p.x,p.z,p.length,Deck.width,7.85,1.08,p.yaw)
    for side=-1,1 do
        if p[side] then
            Lane.colliders(box,p[side],p.x,p.z,p.c,p.s)
        elseif side~=p.open then
            local v = side*Deck.rail
            local u = (p.left+p.right)*v/2
            box(p.x+p.c*u+p.s*v,p.z-p.s*u+p.c*v,p.length+(p.right-p.left)*v+0.04,0.5,9,1.08,p.yaw)
        end
    end
    if p.pier then box(p.x,p.z,4.52,Deck.width-1.92,-16,23.2,p.yaw) end
    if p.column then
        for s=-1,1,2 do
            local v = s*Deck.column
            box(p.x+p.c*p.column+p.s*v,p.z-p.s*p.column+p.c*v,1.27,1.27,0,7.6)
        end
    end
end

require("games.linden.klint.expressway.links").colliders(box)
require("games.linden.klint.expressway.clover").colliders(box)
require("games.linden.klint.expressway.feeds").colliders(box)
require("games.linden.klint.expressway.guide").colliders(box)

return function(cell)
    local list = bins:at(cell.x,cell.z)
    if not list then return end
    for _, b in ipairs(cell.solids) do
        if b.h and b.h < 8 then b.volume,b.y = true,b.y or 0 end
    end
    for _, b in ipairs(list) do cell.solids[#cell.solids+1] = b end
end
