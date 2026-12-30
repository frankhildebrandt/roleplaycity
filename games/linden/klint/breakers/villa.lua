local Kit = require("games.linden.scenery.buildings.kit")
local Rooms = require("games.linden.klint.window_rooms")
local M = require("games.linden.scenery.materials")
local brass,rail = M.iron+0xb1905d,M.pane+0x9db8bc

-- A continuous reveal and slim vertical frames link the windows around both corners.
local function windows(k,b,w,z,seed)
    local p = b.palette
    k.b,k.panel = b,Kit.panel
    local n = math.max(2,math.floor(w/2.1+0.5))
    local span = w/n
    for i=1,n do
        local x = (i-(n+1)/2)*span
        local id = (seed+17*i)%23
        local color = id==8 and p.wood or Rooms.tint(Rooms.plan(b),seed+i)
        k:panel(x,1.56,z,span,2.95,color)
        k:box(x-span/2,1.56,z,0.082,2.96,0.125,p.metal)
    end
end

local function pavilion(k,b,w,d,seed)
    local p = b.palette
    k:box(0,0.065,0,w,0.14,d,p.metal)
    if k.detail>1 then
        k:box(0,1.5925,0,w,2.915,d,p.glass)
    else
        for i=0,3 do
            local side = i%2==1
            windows(k:at(0,0,0,90*i),b,side and d or w,(side and w or d)/2,seed+i*3)
        end
    end
    k:bevel(0,3.18,0,w+0.74,0.34,d+0.76,p.trim,0.075,0.026,true)
end

local function entry(k,p,w)
    k:box(0,1.55,0,w,3.1,0.48,p.wood)
    k:box(0,1.48,0.25,1.97,2.96,0.075,p.metal)
    k:box(-0.25,1.45,0.31,1.31,2.8,0.07,p.wood)
    k:box(0.69,1.47,0.305,0.44,2.84,0.045,p.glass)
    k:box(0.27,1.31,0.4,0.044,1.69,0.076,brass)
    k:box(-1.26,1.72,0.29,0.105,0.97,0.1,0x18ffdda4)
    if k.detail>0 then return end
    for i=1,5 do k:box(1.05+i*0.095,1.58,0.28,0.055,2.93,0.12,p.metal) end
end

local function screen(k,p,span,height)
    if k.detail>1 then return end
    local n = math.floor(span/0.24)
    for i=1,n do k:box((i-(n+1)/2)*span/n,height/2,0,0.093,height,0.27,p.wood,24) end
end

local function terrace(k,p,w,d)
    if k.detail>1 then return end
    k:box(0,0.54,0,w,1.04,0.034,rail)
    k:box(0,1.08,0,w,0.049,0.061,p.metal)
    for s=-1,1,2 do
        k:box(s*w/2,0.54,-d/2,0.04,1.04,d,rail)
        k:box(s*w/2,1.08,-d/2,0.06,0.05,d,p.metal)
    end
    if k.detail==0 then
        local count = math.ceil(w/1.82)
        for i=0,count do k:box(w*(i/count-0.5),0.52,0,0.027,1.04,0.048,p.metal) end
    end
end

-- Each composition has a different silhouette, structural spine and position of the sun deck.
local function upper(k,b,s)
    local w,d,p = b.w,b.d,b.palette
    local front = d/2
    if b.variant==1 then
        pavilion(k:at(-s*w*0.09,0,-0.98),b,w*0.74,d-3.1,b.seed)
        k:box(s*w*0.371,0.06,-0.18,w*0.2,6.82,d-1.42,p.stone)
        screen(k:at(-s*w*0.328,0,front-2.37),p,w*0.21,3.01)
    elseif b.variant==2 then
        local wing = k:at(s*w*0.18,0,-0.12)
        pavilion(wing,b,w*0.55,d-1.2,b.seed)
        Kit.gable(wing,0,0,w*0.55+0.7,d-0.46,3.35,5.08,p.wood,M.roof+0x31363a)
        k:box(-s*w*0.325,0.27,-d*0.15,w*0.25,7.23,d*0.51,p.wood)
        screen(k:at(s*w*0.355,0,front-0.56),p,w*0.13,3.01)
    elseif b.variant==3 then
        pavilion(k:at(0,0,-0.97),b,w-1.2,d-3.15,b.seed)
        pavilion(k:at(-s*w*0.124,3.35,-1.69),b,w*0.6,d-5.3,b.seed+14)
        k:box(s*w*0.332,1.69,-1,w*0.18,10.06,d-2.22,p.stone)
        screen(k:at(-s*w*0.21,3.35,front-4.17),p,w*0.24,2.99)
        terrace(k:at(0,3.35,front-2.32),p,w-1.51,2.02)
    else
        pavilion(k:at(0,0,-1.32),b,w-1.46,d-4.07,b.seed)
        for i=-1,1,2 do k:box(i*(w/2-0.42),0,0,0.44,6.7,d-0.32,p.trim) end
        k:box(0,3.18,front-0.4,w-0.38,0.34,0.48,p.trim)
        if k.detail<2 then
            local n = math.floor(w/0.48)
            for i=1,n do k:box((i-(n+1)/2)*(w-1.4)/n,3.13,front-1.79,0.12,0.19,3.17,p.wood) end
        end
    end
    terrace(k:at(0,0,front-0.07),p,w-0.98,b.variant==2 and 0.68 or 2.45)
end

return function(k,b)
    local w,d,p = b.w,b.d,b.palette
    local s = b.seed%2==1 and 1 or -1
    k:box(0,-b.y/2-0.15,0,w,b.y+0.6,d,p.stone)
    pavilion(k,b,w-0.64,d-0.71,b.seed+9)
    upper(k:at(0,3.35,0),b,s)
    if k.detail>1 then return end
    entry(k:at(0,0,d/2-0.245),p,3.44)
    local wing = (w-3.58)/2
    local x = -s*(wing/2+1.79)
    if b.garage then
        k:box(x,1.52,d/2-0.19,wing,3,0.38,p.stone)
        k:box(x,1.35,d/2+0.01,wing-0.34,2.53,0.046,p.metal)
        for i=0,8 do k:box(x,0.25+i*0.272,d/2+0.05,wing-0.45,0.246,0.045,p.metal) end
    else
        screen(k:at(x,0,d/2-0.18),p,wing*0.69,3.02)
    end
end
