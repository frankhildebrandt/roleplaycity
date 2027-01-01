local Features = {}
local dark,white,brass,steel = 0x1f2426,0xe9e6dc,0xb59961,0xaeb3b0

-- Porter Inn puts breakfast out for early guests.
local function breakfast(k,s)
    k:box(0,0.44,0,3.2,0.88,0.7,s.decor.panel)
    k:box(0,0.9,0,3.3,0.05,0.8,0xd9d0bd)
    for side=-1,1,2 do
        for i=-1,1 do k:box(i*1.05,0.46,side*0.356,0.98,0.7,0.014,s.decor.raised) end
    end
    for i=0,1 do
        k:post(-1.2+i*0.42,0.925,-0.05,0.14,0.44,steel,nil,14)
        k:post(-1.2+i*0.42,1.365,-0.05,0.14,0.05,dark,0.08,14)
        k:box(-1.2+i*0.42,1.02,0.13,0.04,0.05,0.09,dark)
    end
    for i=0,9 do k:post(-0.36+i%5*0.1,0.925,0.04+math.floor(i/5)*0.11,0.04,0.09,white,0.046,10) end
    k:box(0.52,0.95,0.02,0.52,0.05,0.4,0x8a6442)
    for i=0,7 do k:ball(0.36+i%4*0.11,0.99,-0.06+math.floor(i/4)*0.16,0.055,0xc48a4a,0.07) end
    for i=0,2 do
        k:post(1.05+i*0.2,0.925,0,0.085,0.3,0xcfdcda,nil,12)
        k:post(1.05+i*0.2,0.93,0,0.08,0.2,({0xd9a14e,0xb8743a,0xe5cf98})[i+1],nil,12)
        k:post(1.05+i*0.2,1.225,0,0.09,0.03,dark,nil,12)
    end
end

-- The Ravel serves coffee during the day and drinks at night.
local function bar(k,s)
    k:box(0,0.52,0,3.6,1.04,0.62,s.decor.panel)
    k:box(0,1.07,0.04,3.8,0.055,0.8,0x24383a)
    k:box(0,0.16,0.4,3.6,0.035,0.035,brass)
    for side=-1,1,2 do
        for i=-8,8 do k:box(i*0.21,0.55,side*0.32,0.09,0.9,0.03,s.decor.raised) end
    end
    k:box(-1.1,1.28,-0.06,0.66,0.38,0.42,steel)
    k:box(-1.1,1.49,-0.06,0.6,0.04,0.36,dark)
    for i=-1,1,2 do k:box(-1.1+i*0.15,1.2,0.17,0.05,0.05,0.16,dark) end
    for i=0,7 do k:post(-0.5+i%4*0.11,1.1,-0.12+math.floor(i/4)*0.12,0.035,0.1,white,0.045,10) end
    for i=0,6 do
        k:post(0.45+i*0.17,1.1,-0.14,0.036,0.2,({0x3d6b4a,0x8a4a2a,0xb9c8c6,0x5b2b33})[i%4+1],nil,10)
        k:post(0.45+i*0.17,1.3,-0.14,0.013,0.08,({0x3d6b4a,0x8a4a2a,0xb9c8c6,0x5b2b33})[i%4+1],nil,8)
    end
end

local harp = {{-0.73,0.6},{0.73,0.6},{0.73,0},{0.66,-0.28},{0.44,-0.52},{0.25,-0.78},{0.12,-1.06},{-0.12,-1.24},{-0.46,-1.26},{-0.66,-1.14},{-0.73,-0.95}}

-- An even plate of the outline, tilted around its straight left edge.
local function plate(k,outline,y,thick,angle,color)
    local hinge,c,s = outline[1][1],math.cos(angle),math.sin(angle)
    local function at(p,up)
        local u = p[1]-hinge
        return hinge+u*c-up*s,y+u*s+up*c,p[2]
    end
    local function tri(a,ua,b,ub,d,ud)
        local x,v,z = at(a,ua)
        local e,f,g = at(b,ub)
        local l,m,n = at(d,ud)
        k:tri(x,v,z,e,f,g,l,m,n,color)
    end
    for i,p in ipairs(outline) do
        local q = outline[i%#outline+1]
        tri(p,0,q,0,p,thick)
        tri(q,0,q,thick,p,thick)
        if i>1 and i<#outline then
            tri(outline[1],thick,p,thick,q,thick)
            tri(outline[1],0,q,0,p,0)
        end
    end
end

-- A grand piano stands open in the Vesper.
local function piano(k)
    local black = 0x17161a
    for _,p in ipairs({{-0.62,0.55},{0.62,0.55},{0.05,-0.9}}) do k:post(p[1],0,p[2],0.055,0.66,black,0.07,10) end
    plate(k,harp,0.66,0.28,0,black)
    plate(k,harp,0.95,0.03,math.rad(36),black)
    k:box(0,0.76,0.74,1.46,0.16,0.28,black)
    k:box(0,0.85,0.75,1.24,0.02,0.16,white)
    for i=0,16 do if i%7~=2 and i%7~=6 then k:box(-0.56+i*0.07,0.868,0.71,0.03,0.018,0.09,black) end end
    for s=-1,1,2 do k:box(s*0.68,0.84,0.74,0.1,0.06,0.28,black) end
    k:box(0,1.08,0.5,0.7,0.26,0.02,black)
    k:box(0.02,1.09,0.515,0.42,0.22,0.004,white)
    k:rod(0.6,0.94,0.1,0.38,1.52,-0.05,0.012,brass,6)
end

-- Every lobby has one attraction of its own opposite the lift.
function Features.build(b,x,z)
    local s = b.site
    if s.index==1 then
        b:part(breakfast,x,0.02,z,0,s)
        b:solid(x,0.48,z,3.3,0.96,0.8)
    elseif s.index==2 then
        b:part(bar,x,0.02,z,0,s)
        b:solid(x,0.55,z,3.8,1.1,0.8)
    else
        b:part(piano,x,0.02,z,0,s)
        b:solid(x,0.5,z-0.1,1.5,1,1.9)
        b:prop("mode_haus_bank",x,z+1.28,180,0.02)
    end
    b:light(x,3.1,z,5,0.9)
end

return Features
