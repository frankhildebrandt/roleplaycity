local Kit = require("games.linden.scenery.buildings.kit")
local Rooms = require("games.linden.klint.window_rooms")
local M = require("games.linden.scenery.materials")
local Form = require("games.linden.klint.breakers.form")
local elevation = require("games.linden.klint.breakers.elevation")
local dwelling = require("games.linden.klint.breakers.dwelling")
local Cladding = require("games.linden.klint.breakers.cladding")
local Chimney = require("games.linden.klint.breakers.chimney")
local Garage = require("games.linden.klint.breakers.garage")
local flank = require("games.linden.klint.breakers.flank")
local brass,rail = M.iron+0xb1905d,M.pane+0x9db8bc

-- A continuous reveal and slim vertical frames link the windows around both corners. A wooden field starts a new row of rooms.
local function windows(k,b,w,z,seed)
    local p = b.palette
    k.b,k.panel = b,Kit.panel
    local n = math.max(2,math.floor(w/2.1+0.5))
    local span,rooms = w/n,{}
    for i=1,n do
        local x = (i-(n+1)/2)*span
        local id = (seed+17*i)%23
        if id==8 then rooms = {} end
        local color = id==8 and p.wood or Rooms.tint(Rooms.plan(b),seed+i,rooms)
        k:panel(x,1.56,z,span,2.95,color)
        if id==8 then Cladding.battens(k,x,1.56,z,span,2.95,color) end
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

-- The open frame carries a timber pergola above its deep sun deck.
local function pergola(k,p,w,front)
    k:box(0,3.18,front-0.4,w-0.38,0.34,0.48,p.trim)
    if k.detail>1 then return end
    local n = math.floor(w/0.48)
    for i=1,n do k:box((i-(n+1)/2)*(w-1.4)/n,3.13,front-1.79,0.12,0.19,3.17,p.wood) end
end

local seeds = {[0]=9,0,14}

-- Closed houses keep the simple glass pavilions.
local function masses(k,b,form)
    for n=0,#form do
        local m = form[n]
        pavilion(k:at(m.x,n*Form.pitch,m.z),b,m.w,m.d,b.seed+seeds[n])
    end
    for _,m in ipairs(form.blocks) do
        k:box(m.x,(m.low+m.high)/2,m.z,m.w,m.high-m.low,m.d,m.color)
        if m.color==b.palette.stone then Cladding.formwork(k,m) end
    end
    for n,m in pairs(form.decks) do terrace(k:at(m.x,n*Form.pitch,m.z2),b.palette,m.w,m.d) end
end

-- Each composition has a different silhouette, structural spine and position of the sun deck.
-- The foundation ends below the floor of real rooms. On the cliff it is a tall wall of natural stone.
return function(k,b)
    local w,d,p,form = b.w,b.d,b.palette,Form.of(b)
    local x,wing = form.wing.x,form.wing.w
    local lived = b.residents and k.detail<2
    local base = lived and 0.04 or 0.15
    k:box(0,(base-b.y-0.45)/2,0,w,b.y+base+0.45,d,b.y>0 and Chimney.masonry or p.stone)
    if lived then dwelling(k,b,form)
    elseif b.residents then elevation(k,b,form,x,wing,base)
    else masses(k,b,form) end
    if b.variant==2 then
        local m = form[1]
        Kit.gable(k:at(m.x,Form.pitch,m.z),0,0,m.w+0.7,d-0.46,3.35,5.08,p.wood,M.roof+0x31363a)
    end
    if form.pergola then
        pergola(k:at(0,Form.pitch,0),p,w,d/2)
        flank(k,b)
    end
    Chimney.draw(k,b)
    for _,m in ipairs(form.screens) do screen(k:at(m.x,m.level*Form.pitch,m.z),p,m.w,m.h) end
    if k.detail>1 then return end
    if not lived then entry(k:at(0,0,d/2-0.245),p,Form.entry) end
    if b.garage then Garage.draw(k,b,x,wing)
    else
        screen(k:at(x,0,d/2-0.18),p,wing*0.69,3.02)
    end
end
