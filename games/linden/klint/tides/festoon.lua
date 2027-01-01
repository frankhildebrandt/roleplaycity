local Site = require("games.linden.klint.tides.site")
local masts = require("games.linden.klint.tides.solids").masts
local M = require("games.linden.scenery.materials")
local Festoon = {lights={}}
local wood,brass,cord,glow = M.wear+0xc4ae8b,0xb8925a,0x3b3731,0x18ffd99a
local top = Site.feast.y+4.2

local function hang(a,b,t,sag)
    return a.u+(b.u-a.u)*t,top-sag*4*t*(1-t),a.v+(b.v-a.v)*t
end

-- A sagging cable with a bulb every 70 cm.
local function strand(k,a,b,sag)
    local length = math.sqrt((a.u-b.u)^2+(a.v-b.v)^2)
    local cells = k.detail==0 and math.ceil(length/1.1) or 5
    local x,y,z = hang(a,b,0,sag)
    for i=1,cells do
        local u,h,v = hang(a,b,i/cells,sag)
        k:rod(x,y,z,u,h,v,0.008,cord,3)
        x,y,z = u,h,v
    end
    local bulbs = math.floor(length/(k.detail==0 and 0.7 or 1.4))
    for i=1,bulbs-1 do
        local u,h,v = hang(a,b,i/bulbs,sag)
        if k.detail==0 then k:post(u,h-0.05,v,0.014,0.05,brass,0.014,5) end
        k:post(u,h-0.12,v,0.02,0.07,glow,0.034,k.detail==0 and 7 or 4)
    end
end

-- Four strands cross above the dance floor and eight follow the rim.
function Festoon.draw(k)
    if k.detail>2 then return end
    for i,p in ipairs(masts) do
        k:post(p.u,Site.feast.y,p.v,0.055,4.24,wood,0.04,k.detail==0 and 10 or 5)
        if k.detail<2 then
            k:post(p.u,Site.feast.y,p.v,0.1,0.05,brass,0.1,12)
            k:post(p.u,Site.feast.y+4.24,p.v,0.045,0.05,brass,0.02,8)
            strand(k,p,masts[i%8+1],0.45)
            if i<=4 then strand(k,p,masts[i+4],0.95) end
        end
    end
end

local function light(u,y,v,radius,power,color)
    local x,z = Site.point(u,v)
    Festoon.lights[#Festoon.lights+1] = {x=x,y=y,z=z,radius=radius,power=power,color=color or 0xffcf8f}
end
light(0,Site.feast.y+3.2,Site.feast.v,8.5,0.95)
for i=0,3 do
    local a = math.rad(45+90*i)
    light(6.2*math.sin(a),Site.feast.y+3.3,Site.feast.v+6.2*math.cos(a),6.4,0.7)
end
-- Lamps in the stage light the arch from both feet, two more hang low behind the rows.
for side=-1,1,2 do
    light(side*1.5,Site.vows.y+0.6,Site.stage.v+0.5,5,0.8,0xffdcae)
    light(side*5.6,Site.vows.y+0.9,-3.4,5.5,0.5)
end
light(0,Site.vows.y+2.9,Site.stage.v+0.6,5.5,0.5,0xffdcae)

return Festoon
