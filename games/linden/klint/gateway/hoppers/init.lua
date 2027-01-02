local M = require("games.linden.scenery.materials")
local glaze = require("games.linden.scenery.glazing")
local Kitchen = require("games.linden.klint.gateway.hoppers.kitchen")
local Meal = require("games.linden.klint.gateway.hoppers.meal")
local Room = require("games.linden.klint.gateway.hoppers.room")
local signet = require("games.linden.klint.gateway.hoppers.signet")
local Hoppers = {shop=true,floor=0xe3d9c4,trim=0xb92d28}
local red,cream,amber = M.lacquer+0xb92d28,M.plaster+0xefe4cd,0x18ffc24a
local glass,frame,pale = M.pane+0xf2f7f5,M.lacquer+0x2a2c2d,M.lacquer+0xf1e7d3
local half,depth,open = 11,16,8.9

-- The dining room stands behind glass on three sides. Only the kitchen has closed walls.
function Hoppers.fit(b)
    local h = b.height
    b:door(1,0,0,2.4,0,"entry")
    b:solid(0,(h+2.45)/2,0,2.4,h-2.45,0.2)
    b:box(0,-0.06,-depth/2,2*half,0.12,depth,Hoppers.floor)
    b:box(0,3.38,-depth/2,2*half-0.3,0.06,depth-0.3,M.wear+0xeee7da)
    b:wall(0,h/2,-depth+0.09,2*half,h,0.18,cream)
    for s=-1,1,2 do
        b:solid(s*(half+1.2)/2,h/2,0,half-1.2,h,0.2)
        b:solid(s*half,h/2,-open/2,0.2,h,open)
        b:wall(s*(half-0.09),h/2,-(open+depth)/2,0.18,h,depth-open,cream)
        b:solid(s*6.6,0.3,1.1,7.4,0.6,0.7)
        b:solid(s*7.2,0.39,4.3,0.9,0.78,0.9)
        for t=-1,1,2 do b:prop("bugholzstuhl",s*7.2+t*0.95,4.3,-90*t) end
    end
    b:solid(-10.2,3.5,7.2,0.5,7,0.5)
    b:light(0,2.9,1.8,6,0xffdca0,1)
    for s=-1,1,2 do b:light(s*7,3,2.2,6.5,0xffd596,0.9) end
    Room.fit(b)
    Kitchen.fit(b)
end

-- One run of panes along X with a low red sill. Z points outdoors.
local function panes(k,from,to)
    local count = math.max(1,math.floor((to-from)/2.4+0.5))
    local w,x = to-from,(from+to)/2
    k:bevel(x,0.19,0,w,0.38,0.24,red,0.03)
    k:box(x,1.91,0,w,3.02,0.03,glass)
    glaze(k,x,1.91,0,w,3.02,0.03)
    for i=0,count do k:bevel(from+w*i/count,1.9,0,0.07,3.06,0.14,frame,0.02) end
    k:box(x,2.62,0,w,0.05,0.1,frame)
end

local function parasol(k)
    k:post(0,0,0,0.3,0.07,frame,0.26,14)
    k:post(0,0.07,0,0.026,2.35,frame,nil,10)
    for i=0,7 do
        local a,b = math.pi*i/4,math.pi*(i+1)/4
        local r,tone = 1.55,i%2==0 and M.wear+0xc33a32 or M.wear+0xf0e3c8
        local x,z,u,v = r*math.cos(a),r*math.sin(a),r*math.cos(b),r*math.sin(b)
        k:tri(0,2.62,0,u,2.14,v,x,2.14,z,tone)
        k:tri(0,2.6,0,x,2.12,z,u,2.12,v,tone)
    end
end

local function terrace(k,s)
    k:bevel(s*6.6,0.3,1.1,7.4,0.6,0.7,pale,0.08,0.04,true)
    for i=-9,9 do k:ball(s*6.6+i*0.38,0.66+(i*i%3)*0.05,1.1,0.27,M.leaves+(i%2==0 and 0x4b6a35 or 0x5e7d3f),0.3) end
    k:post(s*7.2,0,4.3,0.045,0.74,frame,nil,10)
    k:post(s*7.2,0.74,4.3,0.43,0.035,pale,nil,20)
    parasol(k:at(s*7.2,0,4.3))
    if k.detail==0 then Meal.tray(k:at(s*7.2,0.777,4.3,s*20)) end
end

-- Curved roof edges on two levels. The thin amber line glows after dusk. The name stands on the front edge.
local function roof(k)
    k:bevel(0,3.47,-7.5,23.4,0.1,17.4,M.plaster+0xefe4cd,1.5,0.03,true)
    k:bevel(0,3.61,-7.5,23.56,0.07,17.56,amber,1.55,0.02,true)
    k:bevel(0,4.02,-7.5,23.8,0.76,17.8,red,1.6,0.12,true)
    k:bevel(0,4.72,-8.2,17.6,0.7,11.6,M.plaster+0xefe4cd,1.5,0.14,true)
    for _,y in ipairs({4.5,5.05}) do k:box(0,y,1.1,7.4,0.05,0.05,frame) end
    if k.detail>1 then return end
    for i=-3,3 do k:rod(i*1.1,5.1,1.08,i*1.1,4.4,0.5,0.02,frame,6) end
    for s=-1,1,2 do
        k:bevel(s*4.6,5.35,-11,2.1,0.7,1.5,M.iron+0x8f9698,0.06)
        k:post(s*1.9,5,-12.4,0.28,0.7,M.iron+0x8f9698,0.34,12)
    end
end

local function pylon(k)
    k:bevel(0,0.25,0,1,0.5,1,pale,0.12,0.06,true)
    k:bevel(0,3.2,0,0.34,6,0.34,red,0.1,0.06,true)
    k:bevel(0,7.3,0,3.5,3.1,0.36,red,0.5,0.08,true)
    k:bevel(0,7.3,0,3.56,3.16,0.1,amber,0.52,0.03,true)
    for side=0,180,180 do signet(k:at(0,0,0,side):at(0,7.2,0.2),2.6,0x18000000) end
end

local function forecourt(k)
    k:box(0,0.005,4.2,24,0.03,8.4,M.pavers+0x8b8375)
    k:box(0,0.012,4.2,3,0.03,8.39,M.pavers+0xa79d8a)
end

function Hoppers.draw(k)
    forecourt(k)
    roof(k)
    pylon(k:at(-10.2,0,7.2,24))
    if k.detail>1 then
        k:box(0,1.75,-4.6,2*half,3.5,9.2,M.glass+0x5b4c38)
        k:box(0,1.75,-12.4,2*half,3.5,7.2,cream)
        return
    end
    for s=-1,1,2 do
        panes(k,s<0 and -half or 1.2,s<0 and -1.2 or half)
        panes(k:at(s*half,0,-open/2,s*90),-open/2,open/2)
        k:box(s*1.27,1.25,0,0.12,2.5,0.3,frame)
        terrace(k,s)
    end
    k:box(0,2.95,0,2.6,0.96,0.2,red)
    if k.detail>0 then return end
    Room.draw(k,Meal)
    Kitchen.draw(k,Meal)
end

-- Three layers give the letters a visible thickness.
function Hoppers.label(fonts,b)
    for i=0,2 do
        fonts.bold:sign("Hopper's",b.x,b.y+5.02,b.z+1.15+i*0.04,1.75,0,i==2 and 0xffe2a0 or 0x8f2320,0.05,i==2 and 2 or nil)
    end
end

return Hoppers
