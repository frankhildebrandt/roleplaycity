local M = require("games.linden.scenery.materials")
local Masonry = require("games.linden.klint.oldtown.masonry")
local Paint = require("games.linden.scenery.traces.paint")
local stone,sash = M.concrete+0xa59a86,M.iron+0x2b3133
local glass = {M.glass+0x5d6f70,M.glass+0x4c5f64,M.glass+0x6c7a74}
local height,step,pier,depth = 6.1,5.3,0.72,0.14

-- High panes of wired glass light the workshop and keep curious eyes out.
local function window(face,tint)
    Paint.face(face,0,3.86,0.02,2.96,1.56,tint)
    if face.detail>1 then return end
    for s=-1,1,2 do Paint.face(face,0,3.86+s*0.82,0.03,3.14,0.1,sash) end
    for i=-2,2 do Paint.face(face,i*0.74,3.86,0.035,0.07,1.64,sash) end
    if face.detail==0 then Paint.face(face,0,3.95,0.04,2.96,0.06,sash) end
    face:box(0,2.94,0.1,3.42,0.17,0.2,stone)
    if face.detail==0 then face:box(0,4.87,0.045,3.42,0.24,0.09,stone) end
end

local function bay(k,x,z,turn,gap,color,tint)
    local face = k:at(x,0,z,turn)
    window(face,tint)
    if face.detail>0 then return end
    for i=-1,1 do face:box(i*gap/4,height-0.4,0.06,0.34,0.24,0.12,color) end
end

local function post(k,x,z,turn,color)
    if k.detail>1 then return end
    local face = k:at(x,0,z,turn)
    Masonry.pier(face,0,height/2,0,pier,height,depth,color)
    if k.detail==0 then Paint.face(face,0,height-0.42,depth+0.01,pier,0.24,stone) end
end

-- The painted base and the corbelled head run through behind the piers.
local function length(k,x,z,turn,span,p,color)
    local face = k:at(x,0,z,turn)
    Paint.face(face,0,0.5,0.02,span,1,p.paint)
    if k.detail>1 then return end
    Paint.face(face,0,1.03,0.03,span,0.07,p.ink)
    face:box(0,height-0.14,0.085,span,0.28,0.17,color)
end

-- Brick piers give the blind walls of a garage the rhythm of its bays. Nobody walks through them.
local function wall(b,p,turn,span,out,color)
    local a = math.rad(turn)
    local c,s = math.cos(a),math.sin(a)
    local function at(u,v) return u*c+(out+v)*s,p.front-10.5+(out+v)*c-u*s end
    local bays = math.floor(span/step+0.5)
    local gap = span/bays
    local x,z = at(0,0)
    b:part(length,x,z,turn,span,p,color)
    for i=0,bays do
        x,z = at((i-bays/2)*gap-(i==0 and -1 or i==bays and 1 or 0)*pier/2,0)
        b:part(post,x,z,turn,color)
        b:solid(x+s*depth/2,height/2,z+c*depth/2,pier,height,depth,turn)
    end
    for i=1,bays do
        x,z = at((i-(bays+1)/2)*gap,0)
        b:part(bay,x,z,turn,gap,color,glass[(i+turn/90)%#glass+1])
    end
end

return function(b,p,color)
    wall(b,p,180,48.32,10.66,color)
    if p.kind=="new" then return end
    for s=-1,1,2 do wall(b,p,s*90,21,24.16,color) end
end
