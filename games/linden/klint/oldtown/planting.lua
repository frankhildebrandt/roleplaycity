local Height = require("games.linden.klint.lanes.height")
local Planting = require("games.linden.klint.planting")
local pot = require("games.linden.scenery.planter")

-- A pot needs a level base and a clear strip before the line of street lamps.
local function paved(b,x,z)
    for side=-1,1,2 do
        local u,v = x+side*0.2*b.cos,z-side*0.2*b.sin
        if math.abs(Height.lift(u-0.2*b.sin,v-0.2*b.cos)-0.172)>0.001 then return false end
        if math.abs(Height.lift(u+1.3*b.sin,v+1.3*b.cos)-0.172)>0.001 then return false end
    end
    return true
end

-- Use the end window opposite the side door. Workshop weeds stay outside both shutters.
return function(k,b,p)
    if b.shop or b.berth or b.wharf or b.w<8.5 then return end
    local seed = b.seed
    local works = p.entrance=="workshop" or p.entrance=="freight"
    if math.floor(seed/13)%5>1 then return end
    local side = seed%2==0 and -1 or 1
    local u = side*(b.w/2-(works and 1.07 or 1.69))
    if works and (k.detail>0 or b.plaque or math.abs(u)<b.w*0.29+1.36) then return end
    local v = b.d/2+(works and 0.17 or 0.39)
    local x,z = b.x+u*b.cos+v*b.sin,b.z-u*b.sin+v*b.cos
    local y = Height.lift(x,z)
    if works then
        Planting.weeds(k:at(u,y,v),seed)
    elseif paved(b,x,z) then
        local site = k:at(u,y,v)
        pot(k.g,site.x,site.y,site.z,0.54+seed%5*0.036,seed,k.detail)
    end
end
