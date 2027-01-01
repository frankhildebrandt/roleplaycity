local Site = require("games.linden.klint.saltlight.site")
local F = require("games.linden.klint.saltlight.finish")
-- The signet is half a sun on the horizon. Three lines below it are its light on the water, each shorter than the last.
local Brand = {stele={u=-18.75,v=0,w=3.4,h=0.95}}
local sin,cos,pi = math.sin,math.cos,math.pi

function Brand.signet(k,x,y,z,size,color)
    local r,n = size*0.36,k.detail==0 and 18 or 9
    for i=1,n do
        local a,b = pi*(i-1)/n,pi*i/n
        k:tri(x,y,z,x+r*cos(a),y+r*sin(a),z,x+r*cos(b),y+r*sin(b),z,color)
    end
    for i,w in ipairs({1,0.66,0.34}) do
        k:box(x,y-size*0.115*i,z-0.006,size*w,size*0.05,0.012,color)
    end
end

-- The name stands once on the low stone at the road, the signet alone above the portal.
function Brand.label(fonts,inside)
    local s = Brand.stele
    local x,z = Site.point(s.u-0.17,s.v)
    if inside(x,z) then
        fonts.serif:sign(Site.name,x,Site.court.low+0.46,z,0.46,-pi/2,F.brass,0.02)
    end
end

return Brand
