-- The skin of a flat roof: wide sheets in slightly different tones that stay the same from every distance, and up close
-- the seams, repairs, drains and dried puddles that age it.
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Roofing = {}
local tar,lead = M.asphalt+0x272b2d,M.iron+0x555d5e

-- Every kind names its sheets, the colour of repairs and of the seal along the parapet, and the way between two seams.
Roofing.kinds = {
    bitumen = {tones=M.palette(M.asphalt,{0x43474a,0x4a4e50,0x3c4144,0x515556}),patch=M.asphalt+0x313638,seal=tar,seam=3.1,wet=true},
    silver = {tones=M.palette(M.concrete,{0xa9adab,0x9da3a3,0xb4b6b1,0x8f9698}),patch=tar,seal=tar,seam=2.6,wet=true},
    gravel = {tones=M.palette(M.gravel,{0x9c9484,0x92897a,0xa59d8c,0x8b8475}),patch=M.asphalt+0x54575a,seal=lead},
    ballast = {tones=M.palette(M.gravel,{0xbab6aa,0xb0ada3,0xc2beb2}),patch=M.gravel+0x9b978c,seal=lead},
    pavers = {tones=M.palette(M.pavers,{0xa39c8d,0x9b9485,0xaaa393}),patch=M.pavers+0x8b8477,seal=lead,seam=1.2,cross=true},
    rust = {tones={M.iron+0x5a463e,M.asphalt+0x4a4543,M.iron+0x624b41,M.asphalt+0x3f4143},patch=M.iron+0x565b5a,seal=tar,seam=2.2,wet=true},
    lead = {tones=M.palette(M.iron,{0x6d777a,0x646e72,0x747d7f}),patch=M.iron+0x596367,seal=lead,seam=0.9},
    green = {tones=M.palette(M.grass,{0x66703f,0x727a47,0x5d6a42}),patch=M.grass+0x86593f,seal=M.gravel+0xaaa69a},
}

-- Cut the field across its long side into a few sheets.
local function sheets(s,w,d,kind,roll)
    local long = w>=d
    local size = long and w or d
    local count = math.max(1,math.min(4,math.floor(size/8+roll())))
    local at,first = -size/2,math.floor(roll()*#kind.tones)
    for i=1,count do
        local to = i==count and size/2 or -size/2+size*(i+0.44*(roll()-0.5))/count
        local middle,span = (at+to)/2,to-at
        local color = kind.tones[(first+i)%#kind.tones+1]
        if long then s:flat(middle,0,0,span,d,color) else s:flat(0,0,middle,w,span,color) end
        at = to
    end
end

local function seal(s,w,d,color)
    for side=-1,1,2 do
        s:flat(0,0.012,side*(d/2-0.16),w,0.32,color)
        s:flat(side*(w/2-0.16),0.012,0,0.32,d-0.64,color)
    end
end

-- Repairs run along the sheets in both directions, some of them on top of each other.
local function patches(s,w,d,kind,roll)
    for i=1,2+math.floor(roll()*w*d/130) do
        local u,v = 0.8+roll()*2.6,0.5+roll()*1.1
        if roll()<0.5 then u,v = v,u end
        s:flat((roll()-0.5)*(w-u-1),0.014+i*0.002,(roll()-0.5)*(d-v-1),u,v,roll()<0.7 and kind.patch or kind.tones[1])
    end
end

-- Water stands in low places and leaves a pale rim behind. It runs to an outlet under a strainer.
local function outlets(s,w,d,kind,roll)
    for side=-1,1,2 do
        local x,z = side*w*(0.2+0.17*roll()),(roll()<0.5 and -1 or 1)*(d/2-1.1)
        s:flat(x,0.034,z,0.62,0.62,lead)
        s:tube(x,0.03,z,x,0.17,z,0.15,0.1,8,M.iron+0x2c3132)
        if kind.wet then
            local radii = {}
            for i=1,11 do radii[i] = 0.72+0.28*roll() end
            local rx,rz = 0.9+roll()*1.3,0.7+roll()
            local middle = z-(z<0 and -1 or 1)*rz*0.5
            Paint.spot(s,x,0.03,middle,rx,rz,M.concrete+0x7c7a72,radii)
            Paint.spot(s,x,0.032,middle,rx*0.88,rz*0.86,M.asphalt+0x2c3032,radii)
        end
    end
end

local function seams(s,w,d,kind)
    local long = w>=d
    local size = long and w or d
    for at=-size/2+kind.seam,size/2-0.5,math.max(kind.seam,size/12) do
        if long then s:joint(at,0.022,0,0.05,d-0.7,0.5) else s:joint(0,0.022,at,w-0.7,0.05,0.5) end
    end
    if not kind.cross then return end
    local other = long and d or w
    for at=-other/2+1.2,other/2-0.5,math.max(1.2,other/10) do
        if long then s:joint(0,0.022,at,w-0.7,0.05,0.4) else s:joint(at,0.022,0,0.05,d-0.7,0.4) end
    end
end

function Roofing.draw(s,w,d,name,roll)
    local kind = Roofing.kinds[name]
    sheets(s,w,d,kind,roll)
    if s.detail>1 or w<2 or d<2 then return end
    seal(s,w,d,kind.seal)
    if w>6 and d>6 then
        patches(s,w,d,kind,roll)
        outlets(s,w,d,kind,roll)
    end
    if s.detail==0 and kind.seam then seams(s,w,d,kind) end
end

return Roofing
