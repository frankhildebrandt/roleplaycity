-- A hipped slate roof with a flat crown, two chimneys and four dormers.
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Site = require("games.linden.klint.townhall.site")
local slate,lead,iron = M.roof+0x4c565c,M.iron+0x6d7a78,M.iron+0x24302d
local base,height = 9.3,4.7
local w,d = Site.w/2+0.55,Site.d/2+0.55
local cw,cd = 11.2,4.4

local function quad(k,a,b,c,e,color)
    k:tri(a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],color)
    k:tri(a[1],a[2],a[3],c[1],c[2],c[3],e[1],e[2],e[3],color)
end

local function hips(k)
    local top = base+height
    for s=-1,1,2 do
        quad(k,{-s*w,base,s*d},{s*w,base,s*d},{s*cw,top,s*cd},{-s*cw,top,s*cd},slate)
        quad(k,{s*w,base,s*d},{s*w,base,-s*d},{s*cw,top,-s*cd},{s*cw,top,s*cd},slate)
    end
    k:box(0,top,0,2*cw+0.3,0.2,2*cd+0.3,lead)
end

local function chimney(k,x,s)
    k:box(x,13.2,0,1.1,7,2.2,s.face)
    k:box(x,16.6,0,1.4,0.3,2.5,s.stone)
    if k.detail<2 then
        for i=-1,1 do k:post(x,16.75,i*0.65,0.19,0.6,M.exterior(M.brick)+0x9a5a40,0.15,8) end
    end
end

-- Local +Z faces the street or the garden. The cheeks run back into the slope.
local function dormer(k,s)
    k:box(0,0.75,-1.1,1.5,1.5,2.2,s.stone)
    for side=-1,1,2 do
        quad(k,side==1 and {0.95,1.4,0.25} or {-0.95,1.4,-2.7},side==1 and {0.95,1.4,-2.7} or {-0.95,1.4,0.25},
            {0,2.2,side==1 and -2.7 or 0.25},{0,2.2,side==1 and 0.25 or -2.7},slate)
    end
    k:tri(-0.85,1.45,0.02,0.85,1.45,0.02,0,2.15,0.02,s.stone)
    Paint.face(k,0,0.72,0.015,0.9,1.15,M.glass+0x3d4f56)
    if k.detail>1 then return end
    k:box(0,0.72,0.03,0.06,1.15,0.04,0xece5d4)
    k:box(0,0.76,0.03,0.9,0.05,0.04,0xece5d4)
end

return function(k,s)
    hips(k)
    for side=-1,1,2 do
        chimney(k,side*12.6,s)
        for _,x in ipairs({-9.6,9.6}) do dormer(k:at(x,10.25,side*(Site.d/2-0.75),side==1 and 0 or 180),s) end
    end
    if k.detail>1 then return end
    local y = base+height+0.1
    for side=-1,1,2 do
        k:rod(-cw,y+0.7,side*cd,cw,y+0.7,side*cd,0.03,iron,4)
        k:rod(side*cw,y+0.7,-cd,side*cw,y+0.7,cd,0.03,iron,4)
        for i=-8,8 do k:post(i*cw/8,y,side*cd,0.025,0.85,iron,nil,4) end
    end
end
