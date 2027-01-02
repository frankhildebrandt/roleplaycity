local Form = require("games.linden.klint.breakers.form")
local M = require("games.linden.scenery.materials")
local Chimney = {masonry=M.brick+0xb5a48c}
local mortar,pot = M.concrete+0xd2c7b1,M.iron+0x2b2d2e
local width,reach,inset = 1.7,0.39,0.33

-- The stack stands outside the wall behind the fireplace and rises above the roof. Houses with a tower or a pier have none.
-- The box covers the part in front of the wall, which is also the part people run into.
function Chimney.of(b)
    if not b.setback or b.home~="villa" or b.variant%2==1 then return end
    local side = Form.of(b).side
    return {side=side,u=side*(b.w/2+reach/2),v=b.d/2-0.355-3.1,w=reach,d=width,h=b.h+(b.variant==2 and 2.1 or 1.25)}
end

-- The masonry runs on through the cladding to the wall behind it.
function Chimney.draw(k,b)
    local c = Chimney.of(b)
    if not c then return end
    local u,w = c.u-c.side*inset/2,c.w+inset
    k:box(u,c.h/2-0.2,c.v,w,c.h+0.4,c.d,Chimney.masonry)
    k:box(u,c.h+0.08,c.v,w+0.2,0.16,c.d+0.2,mortar)
    if k.detail>1 then return end
    k:box(u,0.35,c.v,w+0.14,1.1,c.d+0.14,mortar)
    for s=-1,1,2 do k:box(u,c.h+0.32,c.v+s*0.42,0.34,0.34,0.34,pot) end
end

return Chimney
