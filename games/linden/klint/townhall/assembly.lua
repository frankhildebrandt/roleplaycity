-- The assembly hall: forty chairs, a stage with a ramp and room to stand beside the door.
local F = require("games.linden.klint.kcpd.lobby.fittings")
local R = require("games.linden.klint.civic.rooms")
local O = require("games.linden.klint.civic.ornament")
local Site = require("games.linden.klint.townhall.site")
local X = require("games.linden.klint.townhall.fixtures")
local front,rear = -Site.d/2+0.27,Site.d/2-0.27
local p = Site.podium
local right,middle = Site.w/2-0.29,9.56

local function ramp(k)
    local w,l = right-p.ramp.left,p.back-p.ramp.back
    k:tri(-w/2,0,-l/2,-w/2,p.height,l/2,w/2,p.height,l/2,F.oak)
    k:tri(-w/2,0,-l/2,w/2,p.height,l/2,w/2,0,-l/2,F.oak)
    k:tri(-w/2,0,-l/2,-w/2,0,l/2,-w/2,p.height,l/2,F.oak)
    k:rod(-w/2+0.05,0.9,-l/2,-w/2+0.05,0.9+p.height,l/2,0.025,F.brass,6)
    for i=0,3 do k:post(-w/2+0.05,0,-l/2+i*l/3,0.02,0.9+i*p.height/3,F.brass) end
end

local function lectern(k,trim)
    k:box(0,0.52,0,0.5,1.04,0.36,F.oak)
    k:box(0,1.08,-0.02,0.64,0.05,0.48,trim)
    k:box(0,0.6,-0.19,0.3,0.3,0.02,F.brass)
    k:rod(0.16,1.1,0.08,0.16,1.34,-0.1,0.008,0x22292c,5)
end

local function stage(b)
    local w = right-p.left
    b:box(p.left+w/2,p.height/2,(p.back+rear)/2,w,p.height,rear-p.back,F.oak)
    b:box((p.left+p.ramp.left)/2,p.height/4,p.back-p.edge/2,p.ramp.left-p.left,p.height/2,p.edge,F.oak)
    b:box((p.left+p.ramp.left)/2,p.height-0.02,p.back-0.01,p.ramp.left-p.left,0.05,0.04,F.brass)
    b:part(ramp,(p.ramp.left+right)/2,0,(p.ramp.back+p.back)/2,0)
    b:solid(p.ramp.left+0.05,0.5,(p.ramp.back+p.back)/2+0.1,0.06,1,p.back-p.ramp.back-0.2)
    b:part(X.drape,middle,p.height,rear-0.14,180,11.9)
    for s=-1,1,2 do b:part(O.flag,middle+s*4.9,p.height,8.5,180,{b.site.trim,F.brass}) end
    for s=-1,1,2 do b:prop("polizei_besprechungstisch",middle+1+s*1.07,7,90,p.height) end
    for i=-1,1 do
        b:prop("polizei_stuhl",middle+1+i*1.25,7.95,180,p.height)
        b:prop("klint_form",middle+1+i*1.25,7.1,0,p.height+0.764)
    end
    b:part(lectern,6.1,p.height,6.6,0,b.site.trim)
    b:solid(6.1,p.height+0.55,6.6,0.6,1.1,0.44)
end

return function(b)
    F.partition(b,-1,3.3,front,rear,-6.2,1.8,"oak","Assembly Hall")
    stage(b)
    for row=0,4 do
        for s=-1,1,2 do
            for j=1,4 do b:prop("polizei_stuhl",middle+s*(0.55+j*0.9),3.1-row*1.45,0) end
        end
    end
    R.panelling(b,3.4,-4.9,rear,1)
    b:prop("klint_bild_horizont",3.5,0,90,2.75)
    b:prop("mode_haus_haken",3.42,-3.6,90,1.55)
    b:prop("krankenhaus_gruenpflanze",15.2,-8.7)
    b:prop("krankenhaus_gruenpflanze",3.9,-8.7)
    b:prop("polizei_besprechungstisch",13.9,-8.2,90)
    X.cups(b,13.6,-8.2,0.764,4)
    b:prop("restaurant_krug",14.5,-8.2,20,0.764)
    for _,x in ipairs({6.6,12.5}) do
        for _,z in ipairs({-6.6,-1,4.2}) do X.globe(b,x,z,7,1) end
    end
    b:light(middle,3.6,7.2,5.5,0xffe2b0,0.9)
    b:box(middle,4.12,7.2,5,0.06,0.2,F.light)
end
