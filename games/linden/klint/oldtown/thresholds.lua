local design = require("games.linden.klint.oldtown.design")
local Collision = require("engine.world.collision")

-- Where people stand in front of the street doors of a house, along its front.
local function doors(b)
    if b.home or b.shop or b.shed then return {0} end
    local _,p = design(b)
    if p.entrance=="side" then return {(b.seed%2==0 and 1 or -1)*(b.w/2-2.04)} end
    if p.entrance=="workshop" then return {-0.145*b.w-0.4,0.145*b.w+0.4} end
    return {0}
end

local list = {}
for _,b in ipairs(require("games.linden.klint.oldtown").houses) do
    local v = b.d/2+0.85
    for _,u in ipairs(doors(b)) do
        list[#list+1] = {x=b.x+b.cos*u+b.sin*v,z=b.z-b.sin*u+b.cos*v,w=1.1,d=1.1,cos=b.cos,sin=b.sin}
    end
end

-- Whether a post of this radius leaves every street door of the old town free.
return function(x,z,radius)
    for _,b in ipairs(list) do
        if Collision.overlaps(b,x,z,radius) then return false end
    end
    return true
end
