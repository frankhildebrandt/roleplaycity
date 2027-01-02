local Kit = require("games.linden.scenery.buildings.kit")
local Rooms = require("games.linden.klint.window_rooms")
local M = require("games.linden.scenery.materials")
local Eaves = require("games.linden.klint.breakers.eaves")
local Railings = require("games.linden.klint.breakers.railings")
local Rhythm = require("games.linden.klint.breakers.rhythm")
local Terraces = require("games.linden.klint.breakers.terraces")
local Crate = require("games.linden.scenery.planter.crate")
local evergreens = require("games.linden.scenery.planter.evergreens")
local Openings = require("games.linden.klint.homes.openings")
local Portal = require("games.linden.klint.homes.facade.portal")
local Skin = require("games.linden.klint.homes.facade.skin")
local Slab = require("games.linden.klint.homes.facade.slab")
local brass,joint = M.iron+0xac895a,M.wear+0x8d8676
local leaves = M.palette(M.leaves,{0x2b3a27,0x354830,0x42573a,0x5a714a,0x72895a})

-- Masonry and real openings start a new row of rooms. Further away a few wide panes stand
-- behind the piers, in the skyline only one.
local function elevation(k,b,width,z,height,seed,open,solid)
    local p = b.palette
    k.b,k.panel = b,Kit.panel
    if not (k.detail<2 or b.fine) then
        local count = k.detail==3 and 1 or math.max(2,math.floor(width/4.5))
        for i=1,count do
            local lit = count>1 and (seed+i*17)%19<4
            k:panel((i-(count+1)/2)*width/count,height/2,z,width/count,height,lit and p.lit or p.glass)
        end
        return
    end
    local bays = math.max(2,math.floor(width/2.25))
    local step,rooms = width/bays,{}
    for i=1,bays do
        local x = (i-(bays+1)/2)*step
        if open and open[i] or solid and solid[i] then
            rooms = {}
            if not (open and open[i]) then k:panel(x,height/2,z,step,height,solid.color) end
        else
            k:panel(x-0.048,height/2,z,step-0.095,height,Rooms.tint(Rooms.plan(b),seed+i,rooms))
            k:panel(x+step/2-0.0475,height/2,z,0.095,height,p.metal)
        end
    end
end

-- A shadow joint marks every storey. A wide wall without windows also carries a tall field of timber louvres.
local function seams(k,b,x,w,z,low,high,bays)
    local pitch = b.h/b.floors
    for y=math.ceil((low+0.1)/pitch)*pitch-0.3,high-0.2,pitch do
        if y>low+0.2 then k:panel(x,y,z,w,0.045,joint) end
    end
    if bays<2 or high-low<pitch then return end
    local from = math.max(low,pitch)+0.5
    local at,wide,tall = x+w*(b.seed%2==0 and 0.2 or -0.2),1.5,high-from-0.5
    k:panel(at,from+tall/2,z+0.004,wide+0.16,tall+0.16,b.palette.metal)
    k:panel(at,from+tall/2,z+0.012,wide,tall,b.palette.wood)
    for i=1,4 do k:box(at+(i-2.5)*0.36,from+tall/2,z+0.03,0.09,tall,0.06,b.palette.wood) end
end

-- Masonry in front of the slab edges. Far off only its face remains.
local function piers(k,b,runs,step,count,z,low,high,flat)
    k.b,k.panel = b,Kit.panel
    for _,r in ipairs(runs) do
        local x,w = ((r.from+r.to-1)/2-count/2)*step,(r.to-r.from+1)*step
        if r.from==1 then x,w = x-0.17,w+0.34 end
        if r.to==count then x,w = x+0.17,w+0.34 end
        if flat then k:panel(x,(low+high)/2,z+0.35,w,high-low,b.palette.stone)
        else k:box(x,(low+high)/2,z+0.16,w,high-low,0.4,b.palette.stone) end
        if k.detail<2 then seams(k,b,x,w,z+0.362,low,high,r.to-r.from) end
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

-- Every second storey has its projecting room on the other side.
local function wing(k,b,center,front,w,depth)
    local p = b.palette
    k:box(center,1.55,front+depth/2,w,3.12,depth,p.wood)
    k:box(center,1.61,front+depth+0.04,w-0.62,2.37,0.09,p.metal)
    if not (k.detail<2 or b.fine) then return end
    local rooms = {}
    k.b,k.panel = b,Kit.panel
    for s=-1,1,2 do
        k:panel(center+s*(w-0.73)/4,1.61,front+depth+0.09,w/2-0.43,2.21,Rooms.tint(Rooms.plan(b),b.seed+s*5+math.floor(center*7),rooms))
    end
end

local function terrace(k,b,i,width,front)
    local p,z,look = b.palette,b.d/2-0.18,b.terraces or {}
    local x,span = 0,width-0.32
    if b.variant==2 and i<b.floors then
        local side = (i+b.seed)%2==0 and 1 or -1
        local w = width*0.41
        wing(k,b,side*(width-w)/2,front,w,z-front+0.08)
        x,span = -side*w/2,span-w
    end
    if k.detail>1 then return end
    Railings.draw(k:at(x,0,z),p,span,z-front,look.rail)
    if i<b.floors then
        for j=1,look.screens or 0 do
            local at = (math.floor(b.seed/7)*3+i*5+j*7)%11/10-0.5
            Terraces.screen(k,x+at*(span-1.3),z+0.1+j%2*0.07,p.wood)
        end
        if look.awning and (b.seed+i*5)%3==0 then Terraces.awning(k,x+(i%2-0.5)*span*0.4,z+0.1,span*0.42,0.85,look.awning) end
    end
    Terraces.furnish(k,b,i,x,span,z-0.95)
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

-- The lobby reaches further out than the storeys above. Its side walls keep their bays and add a plain end.
local reach = 1.35
local function forward(k,b,side,width,z,height)
    local s = side==1 and -1 or 1
    k.b,k.panel = b,Kit.panel
    k:panel(s*(width-reach)/2,height/2,z,reach,height,b.palette.stone)
    return k:at(-s*reach/2,0,0),width-reach
end

-- The masonry of one side from the ground to the slab below the roof storey.
local function masonry(k,b,side,width,z)
    local count = math.max(2,math.floor(width/2.25))
    local step,pitch = width/count,b.h/b.floors
    local r = Rhythm.of(b,side,count,step)
    local top,flat = (b.floors-1)*pitch-0.3,k.detail==3 or k.detail==2 and side==2
    if r.through then return piers(k,b,r.piers,step,count,z,0,top,flat) end
    piers(k,b,r.foot,step,count,z,0,pitch-0.3,flat)
    piers(k,b,r.piers,step,count,z,pitch-0.3,top,flat)
end

-- Closed bays of one storey. In the loggias they are lined with timber, and only walls without a real window may close.
local function closed(b,i,side,width)
    local count,solid = math.max(2,math.floor(width/2.25)),{color=b.palette.stone}
    local home = b.residents
    if side>0 and i<b.floors then
        local r = Rhythm.of(b,side,count,width/count)
        for j,wall in pairs(i==1 and r.ground or r.upper) do solid[j] = wall end
        return solid
    end
    solid.color = b.palette.wood
    for j=1,count do
        if home and i>1 and i<=home.top+1 then
            solid[j] = true
            for _,o in ipairs(home.plans[i-1].openings) do
                if o.face=="front" and math.abs(o.at-(j-(count+1)/2)*width/count)<width/count/2 then solid[j] = false end
            end
        else solid[j] = (j*3+math.floor(b.seed/11)+side+(i==b.floors and 2 or 0))%7==0 end
    end
    return solid
end

-- The face of the terraces: an outer frame of pilasters, deep cross walls or closed ends.
local function facade(k,b,look,pitch)
    local p,top = b.palette,(b.floors-1)*pitch-0.3
    k.b,k.panel = b,Kit.panel
    if b.variant==3 then
        local h = b.h-pitch
        for _,offset in ipairs({-0.47,-0.21,0.21,0.47}) do k:box(offset*b.w,h/2,b.d/2-0.86,0.32,h,2,p.trim) end
    elseif look.grid and k.detail<3 then
        for _,offset in ipairs({-0.485,-0.17,0.17,0.485}) do
            if k.detail==2 then k:panel(offset*b.w,top/2,b.d/2+0.17,0.4,top,p.trim)
            else k:box(offset*b.w,top/2,b.d/2+0.02,0.4,top,0.3,p.trim) end
        end
    elseif look.cheeks and k.detail<3 then
        for s=-1,1,2 do k:box(s*(b.w/2-0.13),(top+pitch)/2-0.15,b.d/2-0.98,0.34,top-pitch+0.3,1.98,p.trim) end
    end
end

return function(k,b)
    local p,look = b.palette,b.terraces or {}
    local pitch = b.h/b.floors
    local cuts = k.detail<2 and b.residents and b.residents.cuts
    local close = k.detail<2 or b.fine
    if k.detail<3 then k:box(0,-0.23,0,b.w,0.68,b.d,p.trim) end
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
            Slab.draw(k,b.residents,i,0,y+pitch-0.15,(deck+rear)/2,width,0.3,deck-rear,p.trim,-0.815)
        else k:bevel(0,y+pitch-0.15,(deck+rear)/2,width,0.3,deck-rear,p.trim,0.025,0.03) end
        Eaves.soffit(k,-width/2+0.02,width/2-0.02,front,deck-0.1,y+pitch-0.305,p.soffit)
        Eaves.drip(k,y+pitch-0.27,deck,width,p.metal)
        local frame = floor:at(0,0,(front+back)/2)
        for side=0,3 do
            local along = side%2==1
            local own,span,z = frame:at(0,0,0,side*90),along and d or w,(along and w or d)/2
            if i==1 and side==0 and k.detail<2 then
                if b.residents then residence(k,b) else lobby(floor,p,w,front) end
            else
                if close and i==1 and along then own,span = forward(own,b,side,span,z,pitch-0.3) end
                elevation(own,b,span,z,pitch-0.3,b.seed+i*31+side*7,cuts and side==0 and cuts.front[i],close and closed(b,i,side,span))
            end
        end
        if i>1 then terrace(floor,b,i,w,front) end
        if roof and k.detail<2 then pavilion(floor,b) end
    end
    if k.detail<2 then Eaves.pipe(k,(b.seed%2-0.5)*(b.w-1.7),-b.d/2-0.1,0,b.h-pitch-0.3,p.metal) end
    local front,back = b.d/2-1.94,-b.d/2+0.31
    local body = k:at(0,0,(front+back)/2)
    for side=1,3 do
        local along = side%2==1
        masonry(body:at(0,0,0,side*90),b,side,along and front-back or b.w-0.62,(along and b.w-0.62 or front-back)/2)
    end
    facade(k,b,look,pitch)
end
