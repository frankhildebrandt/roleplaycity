local M = require("games.linden.scenery.materials")
local Shop = require("games.linden.klint.community.shop")
local Paint = require("games.linden.scenery.traces.paint")
-- The middle of the workshop: a cutting table and a case of ties flank the runner. Their bodies stop whoever walks there.
local Hall = {}
local walnut,loden,brass,chalk = M.planks+0x5c4330,0x2d3b2f,0xe8c98b,0xe9e4d4
local table = {x=2.35,z=-5.3,w=1.15,d=2.7,h=0.9}
local case = {x=-2.05,z=-7.6,w=0.86,d=1.9,h=0.94}
local silks = {0x7a2f38,0x2f4a63,0xb58a3f,0x4f6b52,0x5c3f63,0xc06a3f}

local function solid(b,p) b:solid(p.x,p.h/2,p.z,p.w,p.h,p.d) end

function Hall.fit(b)
    solid(b,table)
    solid(b,case)
    b:prop("zweitfaden_stapel",table.x+0.2,table.z+1,80,table.h)
    b:prop("mode_salon_havn_bueste",-1.95,-4.7,15)
    b:prop("mode_salon_havn_bueste",2.25,-8.55,-15)
end

-- Paper patterns lie pinned on loden. A rule, shears and chalk wait beside them.
local function cutting(k)
    local w,d,h = table.w,table.d,table.h
    k:box(0,h-0.03,0,w,0.06,d,walnut)
    k:box(0,0.24,0,w-0.2,0.04,d-0.3,walnut)
    for x=-1,1,2 do for z=-1,1,2 do k:box(x*(w/2-0.09),h/2-0.03,z*(d/2-0.1),0.09,h-0.06,0.09,loden) end end
    for i=-2,2 do k:rod(-0.36,0.35,i*0.42,0.36,0.35,i*0.42,0.09,M.wool+silks[(i+2)%#silks+1],10) end
    k:box(0.02,h+0.004,-0.35,0.86,0.008,1.7,M.wool+0x3b5148)
    k:box(0.455,h-0.16,-0.35,0.012,0.34,1.7,M.wool+0x3b5148)
    for i,p in ipairs({{-0.14,-0.85,0.34,0.5,4},{0.2,-0.3,0.3,0.62,-7},{-0.18,0.1,0.28,0.42,11}}) do
        Paint.sheet(k,p[1],h+0.009+i*0.001,p[2],p[3],p[4],0xdcc79c,p[5])
        Paint.sheet(k,p[1],h+0.0115+i*0.001,p[2],0.012,p[4]*0.8,0x9a5a3a,p[5])
    end
    k:box(-0.44,h+0.006,-0.2,0.045,0.012,1,brass,2)
    for s=-1,1,2 do
        k:rod(0.1,h+0.02,0.62,0.1+s*0.035,h+0.02,0.88,0.009,M.iron+0xa9afae,5)
        k:loop(0.1-s*0.035,h+0.02,0.53,0.03,0.045,0.008,loden,false,8)
    end
    for i=0,2 do k:box(-0.28+i*0.06,h+0.01,0.72+i*0.03,0.045,0.02,0.03,i==1 and 0xc9655a or chalk,i*25) end
end

-- Rolled ties and folded scarves in compartments below a lip of brass.
local function ties(k)
    local w,d,h = case.w,case.d,case.h
    k:box(0,0.05,0,w-0.1,0.1,d-0.1,loden)
    k:box(0,h/2+0.02,0,w,h-0.16,d,walnut)
    for s=-1,1,2 do
        for i=-1,1 do
            k:box(s*(w/2+0.006),0.5,i*0.6,0.012,0.5,0.52,M.planks+0x6d5039)
            k:ball(s*(w/2+0.025),0.58,i*0.6,0.02,brass)
        end
        k:box(s*(w/2-0.012),h-0.02,0,0.024,0.08,d,brass)
        k:box(0,h-0.02,s*(d/2-0.012),w,0.08,0.024,brass)
    end
    k:box(0,h-0.055,0,w-0.05,0.01,d-0.05,M.velvet+0x26352c)
    for row=-3,3 do
        for col=-1,1 do
            local color = M.wool+silks[(row*2+col+9)%#silks+1]
            if math.abs(row)<3 then
                k:rod(col*0.25-0.05,h,row*0.24,col*0.25+0.05,h,row*0.24,0.055,color,10)
            else k:box(col*0.25,h-0.01,row*0.25,0.2,0.07,0.17,color) end
        end
    end
end

-- Brass lines and a darker field give the runner an edge.
local function runner(k)
    for s=-1,1,2 do
        Paint.sheet(k,s*1.14,0.024,-6.42,0.035,10.1,0xc9a765)
        Paint.sheet(k,s*1.05,0.024,-6.42,0.014,10.1,0xc9a765)
    end
    for i=0,6 do
        Paint.sheet(k,0,0.024,-2.1-i*1.44,0.62,0.62,M.wear+0x4a5843,45)
        Paint.sheet(k,0,0.026,-2.1-i*1.44,0.2,0.2,0xc9a765,45)
    end
end

-- Slats above the runner lower the hall and carry the lamps of both islands.
local function canopy(k)
    for s=-1,1,2 do k:box(s*1.5,3.42,-6.4,0.07,0.16,8.6,loden) end
    for i=0,16 do k:box(0,3.47,-2.3-i*0.512,3.2,0.1,0.06,0x8f6a48) end
    for x=-1,1,2 do for z=0,2 do k:rod(x*1.5,3.5,-2.6-z*3.8,x*1.5,4,-2.6-z*3.8,0.01,loden,4) end end
end

function Hall.draw(k)
    cutting(k:at(table.x,0,table.z))
    ties(k:at(case.x,0,case.z))
    runner(k)
    canopy(k)
    for _,p in ipairs({{table.x,table.z-0.75},{table.x,table.z+0.75},{case.x,case.z}}) do Shop.pendant(k,p[1],p[2],2.5,loden) end
end

return Hall
