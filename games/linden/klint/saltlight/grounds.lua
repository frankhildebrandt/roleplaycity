local Site = require("games.linden.klint.saltlight.site")
local Plan = require("games.linden.klint.saltlight.plan")
local smooth = require("games.linden.ease")
local min,max,abs = math.min,math.max,math.abs
local court,beach = Site.court,Site.beach
local Grounds = {near=Site.near}
-- The lawn lies just below the lowest paving.
local lawn = -0.12

local function level(y,target,gap,bank)
    return y+(target-y)*smooth((bank-gap)/(bank-2))
end

-- Metres to a pool. Towards the sea they count twice, so the beach rises again right behind its wall.
local function pit(p,u,v)
    return max(0,p.u1-u,2*(u-p.u2),p.v1-v,v-p.v2)
end

-- Bank the lawn up against the sides of the forecourt and dig it out below both pools. Two metres around each part
-- keep their full height, because the ground is a grid of that width.
local function graded(u,v,y)
    local rise = max(court.u1-u,u-court.u2,abs(v)-court.v)
    y = level(y,Plan.slope(u)-0.16,max(0,rise),6)
    for _,p in ipairs(Site.pools) do
        y = level(y,p.floor-0.35,pit(p,u,v),4)
    end
    return y
end

-- Level the site, then lead the beach up to the deck. The sand stays flat below the loungers. Where the sea comes close,
-- a bank of rock falls from the walls until it meets the natural shore.
function Grounds.bed(x,z,y,cover,sand)
    local u,v = Site.locate(x,z)
    local gap = Plan.gap(x,z)
    if y>lawn then y = level(y,lawn,max(0,gap),9) end
    local shore = smooth((u-beach.u+3)/3)*smooth((v-beach.v1)/5)*smooth((beach.v2-v)/8)
    y = y+(min(sand,beach.y)-y)*shore
    local bank = lawn-0.3*max(0,gap-1)
    if v<beach.v1+3 and bank>y+0.2 then cover,shore = "rock",0 end
    y = max(y,bank)
    if gap<12 then y = graded(u,v,y) end
    if gap<-1 or pit(Site.pools[1],u,v)<4 then return y,"grass" end
    if shore>0.4 then return y,"sand" end
    return y,u<26 and v<beach.v2 and cover~="forest" and cover~="rock" and "grass" or cover
end

-- Rocks, trees and grass stay off everything that is built, the lawn around it and the sand in front.
function Grounds.taken(x,z,radius)
    if not Site.near(x,z) then return false end
    local u,v = Site.locate(x,z)
    return Plan.gap(x,z)<radius+1 or u>12 and v>beach.v1-radius and v<beach.v2+radius
end

return Grounds
