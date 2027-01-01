local Site = require("games.linden.klint.saltlight.site")
local Pools = require("games.linden.klint.saltlight.pools")
local Plan = require("games.linden.klint.saltlight.plan")
local smooth = require("games.linden.ease")
local min,max,abs = math.min,math.max,math.abs
local court,beach = Site.court,Site.beach
local Grounds = {near=Site.near}

local function level(y,target,gap,bank)
    return y+(target-y)*smooth((bank-gap)/(bank-2))
end

-- Bank the lawn up against the sides of the forecourt and dig it out below both pools. Two metres around each part
-- keep their full height, because the ground is a grid of that width.
local function graded(u,v,y)
    local rise = max(court.u1-u,u-court.u2,abs(v)-court.v)
    y = level(y,Plan.slope(u)-0.16,max(0,rise),6)
    for _,p in ipairs(Site.pools) do
        local gap = max(p.u1-u,u-p.u2,p.v1-v,v-p.v2)
        if gap<4 then y = level(y,p.floor-0.35,max(0,gap),4) end
    end
    return y
end

-- Level the site, then lead the beach up to the deck. The sand stays flat below the loungers.
function Grounds.bed(x,z,y,cover,sand)
    local u,v = Site.locate(x,z)
    local gap = Plan.gap(x,z)
    y = level(y,-0.12,max(0,gap),9)
    if gap<12 then y = graded(u,v,y) end
    local shore = smooth((u-beach.u+3)/3)*smooth((v-beach.v1)/5)*smooth((beach.v2-v)/8)
    y = y+(min(sand,beach.y)-y)*shore
    if shore>0.4 then return y,"sand" end
    return y,gap<0.5 and "town" or cover
end

-- Rocks, trees and grass stay off everything that is built, the lawn around it and the sand in front.
function Grounds.taken(x,z,radius)
    if not Site.near(x,z) then return false end
    local u,v = Site.locate(x,z)
    return Plan.gap(x,z)<radius+1 or u>12 and v>beach.v1-radius and v<beach.v2+radius
end

return Grounds
