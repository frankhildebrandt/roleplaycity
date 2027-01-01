local Site = require("games.linden.klint.tides.site")
local Plan = require("games.linden.klint.tides.plan")
local Planks = require("games.linden.klint.beach.planks")
local Solids = require("games.linden.klint.tides.solids")
local M = require("games.linden.scenery.materials")
local Decks = {}
local sin,cos,sqrt,pi = math.sin,math.cos,math.sqrt,math.pi
local ash = {M.wear+0xc4ae8b,M.wear+0xbba480,M.wear+0xcab694,M.wear+0xb49c78}
local stone,pale,brass = M.concrete+0xd2cabb,M.concrete+0xe2dccf,0xb8925a
local pile,beam = M.bark+0x8a7556,M.wear+0x7d6749
local ivory = 0xf1e9da

-- A flat ring around "v", closed by an edge when it stands proud of the floor.
local function ring(k,u,v,inner,outer,y,color,drop,from,to)
    local n = ({[0]=72,40,20,12})[k.detail]
    from,to = from or 0,to or 2*pi
    n = math.max(3,math.ceil(n*(to-from)/(2*pi)))
    for i=1,n do
        local a,b = from+(to-from)*(i-1)/n,from+(to-from)*i/n
        local s,c,p,q = sin(a),cos(a),sin(b),cos(b)
        k:tri(u+inner*s,y,v+inner*c,u+outer*s,y,v+outer*c,u+outer*p,y,v+outer*q,color)
        if inner>0 then k:tri(u+inner*s,y,v+inner*c,u+outer*p,y,v+outer*q,u+inner*p,y,v+inner*q,color) end
        if drop then
            k:tri(u+outer*s,y,v+outer*c,u+outer*s,y-drop,v+outer*c,u+outer*p,y-drop,v+outer*q,color)
            k:tri(u+outer*s,y,v+outer*c,u+outer*p,y-drop,v+outer*q,u+outer*p,y,v+outer*q,color)
        end
    end
end

-- Boards run along the shore and end below the stone rim.
local function floor(k,deck)
    local count = ({[0]=math.floor(2*deck.r/Planks.pitch),44,14,7})[k.detail]
    local r,depth = deck.r-0.2,2*(deck.r-0.2)/count
    for i=1,count do
        local z = -r+depth*(i-0.5)
        local half = sqrt(math.max(0.01,r*r-z*z))
        local seam = k.detail==0 and half*({-0.36,0.2,-0.08,0.42})[i%4+1] or 0
        for side=-1,1,2 do
            local edge = side*half
            k:box((seam+edge)/2,deck.y-Planks.thick/2,deck.v+z,math.abs(edge-seam),Planks.thick,depth,ash[(i*5+side)%#ash+1])
        end
        if k.detail<2 then
            k:joint(0,deck.y+Planks.lift,deck.v+z+depth/2,2*half,Planks.gap,Planks.shade)
            if k.detail==0 then k:joint(seam,deck.y+Planks.lift,deck.v+z,Planks.gap,depth,Planks.shade) end
        end
    end
    ring(k,0,deck.v,deck.r-Site.rim,deck.r,deck.y+0.012,stone,0.3)
end

-- Piles carry the ceremony above the surf and the ramp above the sand.
local function piles(k)
    local d = Site.vows
    local top = d.y-Planks.thick
    local sides = ({[0]=9,7,5,4})[k.detail]
    for i=0,15 do
        local a = pi*(i+0.5)/8
        k:post((d.r-0.55)*sin(a),-6.2,(d.r-0.55)*cos(a),0.15,6.2+top-0.2,pile,0.14,sides)
    end
    if k.detail>2 then return end
    for i=0,7 do
        local a = pi*i/4
        k:post(4.6*sin(a),-6.2,4.6*cos(a),0.15,6.2+top-0.2,pile,0.14,sides)
    end
    for i=-3,3 do
        local z = i*2.45
        k:box(0,top-0.11,d.v+z,2*sqrt((d.r-0.45)^2-z*z),0.2,0.16,beam)
    end
end

local function ramp(k)
    local r = Site.ramp
    local n = ({[0]=math.floor((r.v2-r.v1)/Planks.pitch),30,6,1})[k.detail]
    local step = (r.v2-r.v1)/n
    local w,thick = r.half,Planks.thick
    for i=1,n do
        local a,b = r.v1+step*(i-1),r.v1+step*i
        local y,h = Plan.slope(a),Plan.slope(b)
        local color = ash[i*7%#ash+1]
        k:tri(-w,y,a,-w,h,b,w,h,b,color)
        k:tri(-w,y,a,w,h,b,w,y,a,color)
        for side=-1,1,2 do
            local p,q,s,t = a,y,b,h
            if side<0 then p,q,s,t = b,h,a,y end
            k:tri(side*w,q,p,side*w,t,s,side*w,t-0.24,s,beam)
            k:tri(side*w,q,p,side*w,t-0.24,s,side*w,q-0.24,p,beam)
        end
        if k.detail<2 and i<n then k:joint(0,h+Planks.lift,b,2*w,Planks.gap,Planks.shade) end
    end
    if k.detail>2 then return end
    for v=r.v1+2.6,r.v2-1.5,2.4 do
        local y = Plan.slope(v)-0.1
        for side=-1,1,2 do k:post(side*(w-0.16),-4,v,0.1,4+y-0.1,pile,0.1,7) end
        k:box(0,y-0.1,v,2*w-0.1,0.16,0.14,beam)
    end
end

-- Two slender ropes between ash posts with brass caps.
local function rail(k)
    if k.detail>2 then return end
    local r,step,base = Solids.rail.r,Solids.rail.step,Site.vows.y+0.012
    local sides = k.detail==0 and 8 or 5
    for i=1,31 do
        local a = pi+step*i
        local u,v = r*sin(a),r*cos(a)
        k:post(u,base,v,0.036,0.86,ash[1],0.03,sides)
        if k.detail==0 then k:post(u,base+0.86,v,0.036,0.03,brass,0.03,8) end
        if i<31 and k.detail<2 then
            for _,height in ipairs({0.8,0.44}) do
                local cells = k.detail==0 and 5 or 2
                local px,py,pz = u,base+height,v
                for j=1,cells do
                    local t = j/cells
                    local b = a+step*t
                    local x,y,z = r*sin(b),base+height-0.24*t*(1-t),r*cos(b)
                    k:rod(px,py,pz,x,y,z,0.013,ivory,k.detail==0 and 6 or 3)
                    px,py,pz = x,y,z
                end
            end
        end
    end
end

-- The signet of the house: two tides that hold each other like rings.
local function signet(k,v,y,size)
    for side=-1,1,2 do ring(k,side*size*0.42,v,size*0.62,size*0.7,y+0.003*(1+side),brass) end
end

local function stage(k)
    local s = Site.stage
    local y = Site.vows.y+s.h
    ring(k,0,s.v,0,s.r-0.16,y,pale)
    ring(k,0,s.v,s.r-0.16,s.r,y,brass,s.h)
end

local function dance(k)
    local f,y,v = Site.floor,Site.feast.y+Site.floor.h,Site.feast.v
    ring(k,0,v,0,f.r-0.14,y,pale)
    ring(k,0,v,f.r-0.14,f.r,y+0.004,brass,0.03)
    if k.detail>1 then return end
    for i=1,2 do ring(k,0,v,f.r-0.5*i-0.03,f.r-0.5*i,y+0.004,stone) end
    signet(k,v,y+0.006,1.35)
end

function Decks.vows(k)
    floor(k,Site.vows)
    piles(k)
    stage(k)
    rail(k)
end

function Decks.feast(k)
    floor(k,Site.feast)
    ramp(k)
    dance(k)
end

return Decks
