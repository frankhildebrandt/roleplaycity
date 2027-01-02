-- What the people of an apartment house put out on their terraces, and the timber screens they slide in front.
local M = require("games.linden.scenery.materials")
local Terraces = {}
local teak,canvas,clay = M.planks+0x9a7a55,M.wear+0xeae2d0,M.brick+0xb98e6c
local cushions = {0xd8cdb6,0x50697a,0x8f9a80,0xc08a63,0xe4ddcd}

local function double(k,ax,ay,az,bx,by,bz,cx,cy,cz,color)
    k:tri(ax,ay,az,bx,by,bz,cx,cy,cz,color)
    k:tri(ax,ay,az,cx,cy,cz,bx,by,bz,color)
end

-- A sliding panel of louvres between two stiles. Across the street it is one timber field.
function Terraces.screen(k,x,z,color)
    local w,h = 1.24,2.96
    if k.detail>0 then return k:box(x,h/2+0.02,z,w,h,0.05,color) end
    for s=-1,1,2 do k:box(x+s*(w/2-0.035),h/2+0.02,z,0.07,h,0.06,color) end
    for i=0,15 do
        local y = 0.1+i*0.184
        local u = w/2-0.07
        double(k,x-u,y,z+0.03, x+u,y,z+0.03, x+u,y+0.14,z-0.03,color)
        double(k,x-u,y,z+0.03, x+u,y+0.14,z-0.03, x-u,y+0.14,z-0.03,color)
    end
end

-- An awning that one flat has wound out, with its valance.
function Terraces.awning(k,x,z,w,reach,color)
    if k.detail>1 then return end
    local cloth = M.wear+color
    local y,drop = 2.98,0.62
    double(k,x-w/2,y-drop,z+reach, x+w/2,y-drop,z+reach, x+w/2,y,z,cloth)
    double(k,x-w/2,y-drop,z+reach, x+w/2,y,z, x-w/2,y,z,cloth)
    double(k,x-w/2,y-drop-0.2,z+reach, x+w/2,y-drop-0.2,z+reach, x+w/2,y-drop,z+reach,cloth)
    double(k,x-w/2,y-drop-0.2,z+reach, x+w/2,y-drop,z+reach, x-w/2,y-drop,z+reach,cloth)
end

function Terraces.parasol(k,x,z,color)
    if k.detail>1 then return end
    local cloth,r = M.wear+color,1.15
    k:box(x,1.2,z,0.05,2.4,0.05,teak)
    for i=0,5 do
        local a,c = i*math.pi/3,(i+1)*math.pi/3
        double(k,x+r*math.sin(a),2.1,z+r*math.cos(a), x+r*math.sin(c),2.1,z+r*math.cos(c), x,2.5,z,cloth)
    end
end

-- A low sofa with two cushions and its table.
local function lounge(k,cloth)
    k:box(0,0.2,-0.3,1.9,0.24,0.78,teak)
    k:box(0,0.4,-0.26,1.82,0.18,0.72,cloth)
    k:box(0,0.64,-0.6,1.82,0.42,0.16,cloth)
    k:box(0.2,0.2,0.62,0.8,0.05,0.5,teak)
end

local function dining(k,cloth)
    k:box(0,0.72,0,1.5,0.05,0.8,teak)
    k:box(0,0.36,0,0.5,0.7,0.4,teak)
    for s=-1,1,2 do
        k:box(s*1.06,0.42,0,0.46,0.08,0.5,cloth)
        k:box(s*1.27,0.66,0,0.05,0.5,0.48,teak)
    end
end

-- Two sun beds stand at an angle towards the water.
local function loungers(k,cloth)
    for s=-1,1,2 do
        local own = k:at(s*0.52,0,0,14)
        own:box(0,0.24,0,0.62,0.12,1.5,teak)
        own:box(0,0.34,0,0.58,0.08,1.44,cloth)
        own:box(0,0.5,-0.72,0.58,0.4,0.1,cloth)
    end
end

local function pots(k)
    k:bevel(0,0.24,0,0.46,0.48,0.46,clay,0.05)
    k:bevel(0.62,0.17,0.1,0.34,0.34,0.34,clay,0.04)
end
local sets = {lounge,dining,loungers,pots}

-- Two flats in three keep something outside. Neighbouring floors never show the same.
function Terraces.furnish(k,b,i,x,span,z)
    if k.detail>0 then return end
    local pick = math.floor(b.seed/5)+i*7
    if pick%3==0 then return end
    local side = pick%2==0 and 1 or -1
    sets[pick%#sets+1](k:at(x+side*span*0.22,0,z),M.wool+cushions[pick%#cushions+1])
    if pick%4==2 then Terraces.parasol(k,x-side*span*0.2,z+0.1,canvas%0x1000000) end
end

return Terraces
