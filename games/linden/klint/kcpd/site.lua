-- Floor identifiers remain stable when floors are added between the lobby and the roof.
local Steps = require("games.linden.klint.kcpd.steps")
local Site = {x=629,z=11987,y=0,yaw=0,heights={[0]=Steps.top,Steps.top+4.5,Steps.top+9,Steps.top+22.5,-4.5,Steps.top+13.5,Steps.top+18}}
Site.setback = 6
-- The 96 m block has 11 m of public right of way on each side.
Site.garden = {left=600+11-Site.x, right=696-11-Site.x, front=50, back=12072-11-Site.z}
Site.order = {4,0,1,2,5,6,3}
Site.above,Site.below = {},{}
for i,n in ipairs(Site.order) do
    Site.above[n],Site.below[n] = Site.order[i+1],Site.order[i-1]
end

-- Both flights belong to the lower floor until the return flight meets the upper landing.
Site.flightWidth = 1.8
Site.start, Site.turn, Site.back, Site.count = 32,37,39.3,15
function Site.flight(n,x,z)
    local upper = Site.above[n]
    if not upper or math.abs(x)>Site.flightWidth or z<Site.start or z>Site.back then return end
    local depth = math.min(Site.count,(z-Site.start)*Site.count/(Site.turn-Site.start))
    local t = x<0 and 1-math.floor(depth)/(2*Site.count) or math.ceil(depth)/(2*Site.count)
    return Site.heights[n]*(1-t)+Site.heights[upper]*t
end

function Site.advance(p,previousZ)
    local x,z = p.x-Site.x,p.z-Site.z
    if not previousZ or x>=0 or x < -Site.flightWidth or z>Site.back then return end
    local before = previousZ-Site.z
    local n = p.state.floor or 0
    if before<Site.start and z>=Site.start then p.state.floor = Site.below[n] or n
    elseif before>=Site.start and z<Site.start then p.state.floor = Site.above[n] or n end
end

function Site.inside(x,z)
    return z>=11987 and z<=12037 and x>=611 and x<=647
end

-- The two concrete walks cross on a raised plinth in the lawn.
function Site.memorial(x,z)
    local u,v,g = x-Site.x,z-Site.z,Site.garden
    if u<g.left or u>g.right or v<g.front or v>g.back then return end
    if u*u+(v-62)^2<3.72^2 then return 0.089,"paving" end
    if math.abs(u)<1.48 then return 0.0465,"paving" end
    if math.abs(v-62)<1.39 then return 0.04,"paving" end
    return 0.029,"grass"
end

function Site.ground(x,z)
    local u,v = x-Site.x,z-Site.z
    if math.abs(u)<=Steps.front.width/2 and v<Steps.door then return Steps.height(Steps.front,v) end
    if Site.inside(x,z) then return Site.flight(0,u,v) or Site.heights[0] end
    if u>18 and math.abs(v-30)<=Steps.side.width/2 and 18-u>=Steps.side.start then
        return Steps.height(Steps.side,18-u)
    end
    local garden = Site.memorial(x,z)
    if garden then return garden end
    if u>18 and u<=34 and v>=0 and v<=40 then return 0.03 end
end

function Site.lot(x,z)
    return (x==624 or x==672) and (z==12000 or z==12048)
end

function Site.height(level,x,z)
    if level<=0 or not Site.inside(x,z) then return end
    return Site.flight(level,x-Site.x,z-Site.z) or Site.heights[level]
end

return Site
