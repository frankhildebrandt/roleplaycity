local M = require("games.linden.scenery.materials")
local Rooms = require("games.linden.klint.window_rooms")
local Paint = require("games.linden.scenery.traces.paint")
local Lintels = require("games.linden.klint.oldtown.lintels")
local Masonry = require("games.linden.klint.oldtown.masonry")
local slats = require("games.linden.klint.slats")
local face,ledge = Paint.face,Masonry.ledge
local iron,tin = M.iron+0x282e2e,M.iron+0x5c5952
local Ground = {}

-- A band of steel windows lights a workshop. A blind bay starts a new row of rooms.
function Ground.strip(k,z,w,seed,p)
    local plan = Rooms.plan(k.b,true)
    local n = math.max(2,math.floor(w/2.5))
    local step,rooms = w/n,{}
    face(k,0,1.89,z+0.062,w,2.32,iron)
    for i=1,n do
        local x = (i-(n+1)/2)*step
        local blind = (i+seed)%5==0
        if blind then rooms = {} end
        if not blind then
            k:panel(x,1.89,z+0.091,step-0.16,2.06,Rooms.tint(plan,seed+i,rooms))
        elseif k.detail==0 then
            slats(k,x,z+0.091,0.86,2.92,step-0.16,tin)
        else
            face(k,x,1.89,z+0.091,step-0.16,2.06,tin)
        end
    end
    face(k,0,2.28,z+0.116,w,0.081,iron)
    ledge(k,0,0.68,z,w+0.13,0.17,0.22,p.trim)
end

-- People live behind single windows with a grille, set into the same wall as the storeys above.
function Ground.punched(k,z,w,seed,p)
    local plan,rooms = Rooms.plan(k.b,true),{}
    local n = math.max(1,math.floor(w/2.35+0.3))
    local step = w/n
    local wide = math.min(1.24,step-0.5)
    for i=1,n do
        local x = (i-(n+1)/2)*step
        face(k,x,1.98,z+0.05,wide+0.18,1.98,p.frame)
        k:panel(x,1.98,z+0.07,wide,1.82,Rooms.tint(plan,seed+i,rooms))
        face(k,x,2.1,z+0.085,wide,0.07,p.frame)
        Lintels[p.lintel](k,x,2.99,z,wide+0.1,p)
        ledge(k,x,0.92,z,wide+0.42,0.15,0.2,p.trim)
        if k.detail==0 then
            for j=-2,2 do face(k,x+j*wide*0.21,1.98,z+0.16,0.03,1.86,p.metal) end
            for s=-1,1,2 do face(k,x,1.98+s*0.72,z+0.165,wide+0.06,0.035,p.metal) end
        end
    end
end

-- Small panes high in the wall keep the alley out of the back rooms.
function Ground.yard(k,z,w,seed,p)
    local plan,rooms = Rooms.plan(k.b,true),{}
    local n = math.max(1,math.floor(w/3.1))
    for i=1,n do
        local x = (i-(n+1)/2)*w/n
        face(k,x,2.1,z+0.05,1.3,1.3,p.frame)
        k:panel(x,2.1,z+0.07,1.14,1.14,Rooms.tint(plan,seed+i,rooms))
        face(k,x,1.38,z+0.06,1.5,0.13,p.trim)
        face(k,x,2.84,z+0.06,1.5,0.18,p.trim)
    end
end

-- A joiner's shopfront: panelled stall riser, large panes between slim posts, fascia and moulded cornice in one paint.
function Ground.timber(k,z,w,seed,p)
    local plan,rooms = Rooms.plan(k.b,true),{}
    local n = math.max(2,math.floor(w/1.75+0.5))
    local step = w/n
    face(k,0,1.84,z+0.05,w,3.3,p.paint)
    for i=1,n do
        local x = (i-(n+1)/2)*step
        k:panel(x,1.72,z+0.075,step-0.13,1.72,Rooms.tint(plan,seed+i,rooms))
        face(k,x,2.83,z+0.075,step-0.13,0.32,M.glass+0x4a5a5c)
        if k.detail==0 then face(k,x,0.53,z+0.06,step-0.3,0.38,p.paint-0x0c0c0c) end
    end
    ledge(k,0,0.8,z,w+0.04,0.1,0.16,p.paint)
    ledge(k,0,3.24,z,w+0.12,0.4,0.17,p.paint)
    ledge(k,0,3.51,z,w+0.28,0.14,0.36,p.trim)
end

return Ground
