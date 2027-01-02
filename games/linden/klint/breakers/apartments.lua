local Kit = require("games.linden.scenery.buildings.kit")
local Rooms = require("games.linden.klint.window_rooms")
local M = require("games.linden.scenery.materials")
local Cladding = require("games.linden.klint.breakers.cladding")
local Balcony = require("games.linden.scenery.traces.models.balcony")
local Coffee = require("games.linden.scenery.traces.models.coffee")
local Crate = require("games.linden.scenery.planter.crate")
local evergreens = require("games.linden.scenery.planter.evergreens")
local Openings = require("games.linden.klint.homes.openings")
local Portal = require("games.linden.klint.homes.facade.portal")
local Skin = require("games.linden.klint.homes.facade.skin")
local Slab = require("games.linden.klint.homes.facade.slab")
local rail = M.pane+0x9dbecc
local brass = M.iron+0xac895a
local leaves = M.palette(M.leaves,{0x2b3a27,0x354830,0x42573a,0x5a714a,0x72895a})

-- Glass and the opaque spandrels share one plane, even in the horizon mesh. Wood and real openings start a new row of rooms.
local function elevation(k,b,width,z,height,seed,open)
    local p,close = b.palette,k.detail<2 or b.fine
    local bays = math.max(2,math.floor(width/(close and 2.25 or 4.5)))
    local step,rooms = width/bays,{}
    k.b,k.panel = b,Kit.panel
    for i=1,bays do
        local x = (i-(bays+1)/2)*step
        local id = (seed+i*17)%19
        local frame = id==0 and 0.48 or 0.095
        local color = id<4 and p.lit or id==8 and p.wood or p.glass
        if id==8 or open and open[i] then rooms = {}
        elseif close then color = Rooms.tint(Rooms.plan(b),seed+i,rooms) end
        if not (open and open[i]) then k:panel(x-frame/2,height/2,z,step-frame,height,color) end
        if id==8 then Cladding.battens(k,x-frame/2,height/2,z,step-frame,height,color) end
        k:panel(x+(step-frame)/2,height/2,z,frame,height,id==0 and p.stone or p.metal)
    end
end

-- Where people live, the ground floor follows the real plan: glazed rooms on both sides of an open doorway.
local function residence(k,b)
    local home = b.residents
    local own = k:at(0,0.115,-0.815)
    own.b,own.panel = b,Kit.panel
    local face = Openings.faces(home,0)[1]
    Skin.face(own,home,0,face,-0.3,b.h/b.floors-0.3,{wall=b.palette.stone,trim=b.palette.trim})
    for _,d in ipairs(home.plans[0].doors) do
        if d.street then Portal.draw(own,home,d,face.at,b.palette.trim) end
    end
end

local function lobby(k,p,w,z)
    k:box(0,1.56,z-0.18,w,3.12,0.36,p.stone)
    k:box(0,1.49,z+0.026,w*0.68,2.95,0.07,p.wood)
    k:box(0,1.42,z+0.091,3.05,2.8,0.12,p.metal)
    k:bevel(0,2.83,z+0.26,4.6,0.15,0.94,p.trim,0.04)
    for s=-1,1,2 do
        k:box(s*0.71,1.39,z+0.17,1.35,2.57,0.045,p.glass)
        k:box(s*0.16,1.24,z+0.25,0.047,1.25,0.095,brass)
        k:box(s*1.88,1.65,z+0.088,0.105,1.46,0.095,0xffdfa1)
        if k.detail==0 then
            for i=1,5 do
                k:box(s*(2.2+i*0.19),1.52,z+0.11,0.083,2.92,0.14,p.metal)
            end
        end
    end
end

-- Wrap the balustrade back to the glazing at the open ends of each terrace.
local function balcony(k,p,x,width,z,depth)
    k:box(x,0.51,z,width,0.98,0.027,rail)
    k:box(x,1.02,z,width+0.04,0.047,0.056,p.metal)
    for s=-1,1,2 do
        local u = x+s*width/2
        k:box(u,0.51,z-depth/2,0.03,0.98,depth,rail)
        k:box(u,1.02,z-depth/2,0.055,0.047,depth,p.metal)
    end
    if k.detail>0 then return end
    k:box(x,0.048,z,width,0.096,0.086,p.trim)
    local panels = math.ceil(width/1.94)
    for i=0,panels do
        k:box(x+width*(i/panels-0.5),0.51,z,0.027,1.02,0.046,p.metal)
    end
end

local function breakfast(k,seed)
    Balcony.kaffeetisch(k)
    Balcony.drahtstuhl(k:at(-0.61,0,0.05,61))
    Coffee.teeaufguss(k:at(-0.105,0.7,0))
    if seed%2==0 then
        Balcony.klappstuhl(k:at(0.61,0,-0.06,-53))
        Balcony.fernglas(k:at(0.084,0.7,0,9))
    else
        Coffee.lesezeichen(k:at(0.093,0.7,0,-8))
    end
end

local function terrace(k,b,i,width,front)
    local p,z = b.palette,b.d/2-0.18
    local x,span = 0,width-0.32
    if b.variant==2 and i<b.floors then
        local side = (i+b.seed)%2==0 and 1 or -1
        local wing,depth = width*0.41,z-front+0.08
        local center = side*(width-wing)/2
        k:box(center,1.55,front+depth/2,wing,3.12,depth,p.wood)
        k:box(center,1.61,front+depth+0.04,wing-0.62,2.37,0.09,p.metal)
        if k.detail<2 then
            for s=-1,1,2 do
                k:box(center+s*(wing-0.73)/4,1.61,front+depth+0.1,wing/2-0.43,2.21,0.042,p.glass)
            end
        end
        x,span = -side*wing/2,span-wing
    end
    if k.detail<2 then balcony(k,p,x,span,z,z-front) end
    if k.detail==0 and i==(b.seed%3==1 and 3 or 2) then
        breakfast(k:at(x,0,z-0.9),b.seed)
    end
    if k.detail==0 and (i==b.floors or (i+b.seed)%3==0) then
        local side = (i+b.seed)%2==0 and 1 or -1
        local u = x+side*(span/2-1.6)
        k:bevel(u,0.22,z-0.42,2.1,0.44,0.5,p.trim,0.035)
        local earth = k:at(u,0.444,z-0.42)
        Crate.bed(earth,1.98,0.38,0,M.soil+0x453b32)
        evergreens(earth,2.06,4,0.31,0.46,leaves,8)
    end
end

-- A recessed roof pavilion leaves a deeper private terrace under an open pergola.
local function pavilion(k,b)
    local p = b.palette
    local width = b.w*0.44
    local x = (b.seed%2-0.5)*(b.w-width-1)
    local z = b.d/2-1.6
    for s=-1,1,2 do
        k:box(x+s*(width-0.14)/2,1.5,z+0.93,0.14,3,0.14,p.metal)
        k:box(x+s*(width-0.14)/2,2.96,z,0.14,0.17,2.8,p.metal)
    end
    for j=-3,3 do k:box(x,3.03,z+j*0.37,width,0.13,0.13,p.wood) end
end

return function(k,b)
    local p = b.palette
    local pitch = b.h/b.floors
    local edge = b.variant==1 and p.stone or p.trim
    local cuts = k.detail<2 and b.residents and b.residents.cuts
    k:box(0,-0.23,0,b.w,0.68,b.d,p.trim)
    for i=1,b.floors do
        local roof = i==b.floors
        local w = b.w-(roof and 2.8 or 0.62)
        local front = b.d/2-(roof and 3.4 or i==1 and 0.59 or 1.94)
        local back = -b.d/2+(roof and 1.6 or 0.31)
        local d = front-back
        local y = (i-1)*pitch
        local floor = k:at(0,y,0)
        local deck = roof and front+0.85 or b.d/2
        local rear = roof and back-0.65 or -b.d/2
        local width = roof and w+1.1 or b.w
        if k.detail<2 and b.residents and i<=b.residents.top then
            Slab.draw(k,b.residents,i,0,y+pitch-0.15,(deck+rear)/2,width,0.3,deck-rear,edge,-0.815)
        else k:bevel(0,y+pitch-0.15,(deck+rear)/2,width,0.3,deck-rear,edge,b.variant==1 and 0.29 or 0.025,0.03) end
        if k.detail==3 and not b.fine then
            floor:box(0,1.52,(front+back)/2,w,3.07,d,p.glass)
        else
            local frame = floor:at(0,0,(front+back)/2)
            for side=0,3 do
                local seed = b.seed+i*31+side*7
                local along = side%2==1
                if i==1 and side==0 and k.detail<2 then
                    if b.residents then residence(k,b) else lobby(floor,p,w,front) end
                else
                    elevation(frame:at(0,0,0,side*90),b,along and d or w,(along and w or d)/2,pitch-0.3,seed,
                        cuts and side==0 and cuts.front[i])
                end
            end
        end
        if i>1 then terrace(floor,b,i,w,front) end
        if roof and k.detail<2 then pavilion(floor,b) end
    end
    if b.variant==3 then
        local h = b.h-pitch
        for _,offset in ipairs({-0.47,-0.21,0.21,0.47}) do
            k:box(offset*b.w,h/2,b.d/2-0.86,0.32,h,2,p.stone)
        end
    end
end
