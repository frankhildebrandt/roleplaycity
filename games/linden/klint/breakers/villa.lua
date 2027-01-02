local Kit = require("games.linden.scenery.buildings.kit")
local M = require("games.linden.scenery.materials")
local Form = require("games.linden.klint.breakers.form")
local elevation = require("games.linden.klint.breakers.elevation")
local dwelling = require("games.linden.klint.breakers.dwelling")
local Cladding = require("games.linden.klint.breakers.cladding")
local Chimney = require("games.linden.klint.breakers.chimney")
local Garage = require("games.linden.klint.breakers.garage")
local Flank = require("games.linden.klint.breakers.flank")
local Eaves = require("games.linden.klint.breakers.eaves")
local Railings = require("games.linden.klint.breakers.railings")
local Terraces = require("games.linden.klint.breakers.terraces")
local Walls = require("games.linden.klint.breakers.walls")
local brass = M.iron+0xb1905d

local function pavilion(k,b,w,d,seed,flanked)
    local p = b.palette
    Walls.draw(k,b,w,d,seed,flanked)
    k:bevel(0,3.18,0,w+0.74,0.34,d+0.76,p.trim,0.075,0.026)
    Eaves.soffit(k,-w/2-0.33,w/2+0.33,-d/2-0.34,d/2+0.34,3.005,p.soffit)
end

local function entry(k,p,w)
    k:box(0,1.55,0,w,3.1,0.48,p.wood)
    k:box(0,1.48,0.25,1.97,2.96,0.075,p.metal)
    k:box(-0.25,1.45,0.31,1.31,2.8,0.07,p.door or p.wood)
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
        pavilion(k:at(m.x,n*Form.pitch,m.z),b,m.w,m.d,b.seed+seeds[n],n==0 and form.name=="frame")
    end
    for _,m in ipairs(form.blocks) do
        k:box(m.x,(m.low+m.high)/2,m.z,m.w,m.high-m.low,m.d,m.color)
        if not b.interior then Cladding.block(k,m,b.palette)
        elseif m.color==b.palette.stone then Cladding.formwork(k,m) end
    end
    if k.detail>1 then return end
    if form.name=="gable" then Flank.block(k,b,form.blocks[1]) end
    for n,m in pairs(form.decks) do
        local deck = k:at(m.x,n*Form.pitch,m.z2)
        Railings.draw(deck,b.palette,m.w,m.d)
        if m.d>2 then Terraces.furnish(deck,b,n,-form.side*m.w*0.12,m.w*0.3,-1.15) end
    end
end

-- Each composition has a different silhouette, structural spine and position of the sun deck.
-- The foundation ends below the floor of real rooms. On the cliff it is a tall wall of natural stone.
return function(k,b)
    local w,d,p,form = b.w,b.d,b.palette,Form.of(b)
    local x,wing = form.wing.x,form.wing.w
    local lived = b.residents and k.detail<2
    local base = lived and 0.04 or 0.15
    local lip = p.base and 0.03 or 0
    k:box(0,(base-b.y-0.45)/2,0,w+lip,b.y+base+0.45,d+lip,b.y>0 and Chimney.masonry or p.base or p.stone)
    if lived then dwelling(k,b,form)
    elseif b.residents then elevation(k,b,form,x,wing,base)
    else masses(k,b,form) end
    if b.variant==2 then
        local m = form[1]
        Kit.gable(k:at(m.x,Form.pitch,m.z),0,0,m.w+0.7,d-0.46,3.35,5.08,p.garden and p.stone or p.wood,p.pitched or M.roof+0x31363a)
    elseif form.pitched then
        local m = form[#form]
        Eaves.hip(k,m.x,#form*Form.pitch+3.35,m.z,m.w+1.3,m.d+1.3,form.pitched,p.pitched)
    end
    if form.pergola then
        pergola(k:at(0,Form.pitch,0),p,w,d/2)
        Flank.sides(k,b)
    end
    Chimney.draw(k,b)
    if k.detail<2 then Eaves.pipe(k,form.side*(form[0].w/2-0.5),-form[0].d/2-0.19,base,3,p.metal) end
    for _,m in ipairs(form.screens) do screen(k:at(m.x,m.level*Form.pitch,m.z),p,m.w,m.h) end
    if k.detail>1 then return end
    if not lived then entry(k:at(0,0,d/2-0.245),p,Form.entry) end
    if b.garage then Garage.draw(k,b,x,wing)
    else
        screen(k:at(x,0,d/2-0.18),p,wing*0.69,3.02)
    end
end
