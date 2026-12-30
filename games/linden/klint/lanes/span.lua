local M = require("games.linden.scenery.materials")
local Span = {footing={z=6.78,w=4.2,d=2.4,h=2.48}}
local iron, concrete = M.iron+0x343b3c, M.concrete+0x68675f
local granite, coping = M.exterior(M.concrete)+0x757169, M.concrete+0x9a9287
local steel, zinc = M.iron+0x494b48, M.iron+0x968d7d
local cable, beacon = 0x383c3b, 0x01ff4d31
local ribs = M.palette(M.iron, {0x947960,0x844732,0x4c6164})
local radius = {[0]=0.105,0.12,0.157,0.202}
local railEnd = 1.83
local base = {z=6.57,w=5.86,d=3.8,y=-12,h=12.6}

-- Local +X points ashore. Both chords close into the same shoe at the springing.
local function abutment(k,side,color)
    local f = Span.footing
    local z = side*6.37
    k:bevel(0,-6,side*f.z,3.98,12,2.24,granite,0.13)
    -- Set the coping back from the rail face and sink the end post past the shoe's bottom edge.
    k:bevel(0,0.02,side*(f.z+0.02),f.w,0.4,f.d-0.04,coping,0.075,0.04)
    k:bevel(0,0.29,side*6.59,3.64,0.16,1.74,iron,0.05)
    k:bevel(0,0.65,z,1.53,0.6,1.33,steel,0.13,0.06)
    k:bevel(0,1.53,z,0.48,1.8,0.65,color,0.045)
    k:rod(0,2.2,z,1.39,0.53,z,0.236,color,8)
    k:box(1.38,0.458,z,0.62,0.197,0.74,steel)
    k:rod(0,0.86,z-0.7,0,0.86,z+0.7,0.47,iron,12)
    k:bevel(-railEnd,0.77,side*5.8,0.38,1.20,0.42,granite,0.04)
    k:box(-railEnd,1.37,side*5.8,0.39,0.082,0.43,iron)
    if k.detail>1 then return end
    k:bevel(0,-0.51,side*f.z,4.08,0.22,2.32,concrete,0.065)
    k:bevel(0,2.187,z,0.55,0.554,0.72,steel,0.052)
    for s=-1,1,2 do
        local face = z+s*0.71
        k:rod(0,0.86,face-s*0.04,0,0.86,face+s*0.026,0.316,steel,16)
        k:rod(0,0.86,face,0,0.86,face+s*0.065,0.154,zinc,8)
        for i=-1,1 do
            k:post(i*1.6,0.368,side*6.59+s*0.766,0.071,0.098,zinc,nil,6)
        end
        if k.detail==0 then
            for i=0,7 do
                local a = i*math.pi/4
                local x,y = 0.39*math.cos(a),0.86+0.39*math.sin(a)
                k:rod(x,y,face-s*0.03,x,y,face+s*0.022,0.038,zinc,6)
            end
        end
    end
    k:box(-railEnd+0.193,1.105,side*5.8,0.018,0.149,0.238,0x18f2ab53)
end

-- Divide the structure at the same stations as its deck to avoid distant pop-in.
local function bow(k, p, color)
    local half = p.span/2
    local rise = math.min(29,p.span*0.13)
    local function y(x)
        return 0.8 + rise*(1-((x+p.mid)/half)^2)
    end
    for side = -1, 1, 2 do
        local z = side*6.37
        for i = 0, 3 do
            local x, u = (i-2)*p.length/4,(i-1)*p.length/4
            k:rod(x,y(x),z, u,y(u),z, 0.58,color,6)
            k:rod(x,y(x)+1.4,z, u,y(u)+1.4,z, 0.24,color,5)
            k:rod(x,y(x),z, u,y(u)+1.4,z, 0.137,color,4)
            if i%2 == 0 then k:rod(x,0,z, x,y(x),z,radius[k.detail],iron) end
        end
    end
    if y(0) > 8 then
        k:box(0,y(0),0, 0.43,0.54,12.76,color)
    end
end

-- A pair of raked steel legs carries a fan of stays on each side of the road.
local function mast(k, x, h, lean, color)
    for side = -1, 1, 2 do
        local z = side*base.z
        k:box(x,base.y+base.h/2,z, base.w,base.h,base.d,concrete)
        k:tube(x,0,z, x+lean,h,z, 1.44,0.74,4,color)
        k:box(x+lean,h,z, 1.8,0.79,1.9,iron)
        k:post(x+lean,h+0.38,z, 0.18,0.54,beacon)
    end
    k:box(x,-1.7,0, 5.4,1.63,13.4,concrete)
    for _, t in ipairs({0.52,0.96}) do
        k:box(x+lean*t,h*t,0, 1.16,1.27,13.3,color)
    end
end

-- Concrete mast bases project inwards beyond the rail on the cable-stayed spans.
function Span.bases(p,solid)
    if p.bridge==2 then return end
    local half = p.span/2
    local twin = p.bridge == 3
    p.foot = twin and half*0.53 or -half*0.21
    if twin and p.mid < 0 then p.foot=-p.foot end
    local x = p.foot-p.mid
    if x < -p.length/2 or x >= p.length/2 then return end
    p.mast = true
    for side=-1,1,2 do solid(p,x,side*base.z,base.w,base.d,base.h,base.y) end
end

local function stays(k, p, color)
    local half = p.span/2
    local twin = p.bridge == 3
    local h = math.min(twin and 43 or 57,half*(twin and 0.36 or 0.52))
    local x,foot = p.foot-p.mid,p.foot
    local lean = twin and h*0.19 or -h*0.29
    if twin and p.mid < 0 then lean=-lean end
    if p.mast then mast(k,x,h,lean,color) end
    local count = twin and 1 or 2
    for i = 1,count do
        local anchor = ((i-0.5)/count-0.5)*p.length
        local reach = math.abs(x-anchor)
        local extent = anchor < x and half+foot or half-foot
        if twin then extent = math.min(extent,math.abs(foot)) end
        if reach > 5 then
            local t = 0.58+0.39*math.min(1,reach/extent)
            for s = -1, 1, 2 do
                k:rod(anchor,0.3,s*6.05, x+lean*t,h*t,s*base.z,radius[k.detail],cable,5)
                k:box(anchor,0,s*6.05, 0.84,1.54,0.7,color)
            end
        end
    end
end

function Span.draw(k,p)
    local color = ribs[p.bridge]
    -- The edge beams start at the parapet's inner face, 5.58 m from the centreline.
    k:box(0,-0.75,0,p.length,1.44,11.16,iron)
    k:box(0,-1.03,0,0.56,1.67,13.2,color)
    if p.bridge == 2 then bow(k,p,color) else stays(k,p,color) end
    local center,length = 0,p.length
    if p.bridge==2 and math.abs(p.mid)+p.length/2 >= p.span/2-0.001 then
        local shore = p.mid<0 and -1 or 1
        local endFrame = k:at(shore*p.length/2,0,0,shore<0 and 180 or 0)
        for side=-1,1,2 do abutment(endFrame,side,color) end
        center,length = -shore*railEnd/2,p.length-railEnd
    end
    for side = -1, 1, 2 do
        local z = side*5.79
        k:box(0,-0.54,side*5.98,p.length,1.14,0.8,color)
        k:box(center,0.24,z,length,0.42,0.42,concrete)
        k:box(center,1.27,z,length,0.11,0.12,iron)
        if k.detail < 3 then
            k:box(center,0.77,z,length,0.076,0.085,iron)
            local n = math.ceil(length/2.5)
            for i = 0,n-1 do
                local x = center+length*(i/n-0.5)
                k:box(x,0.85,z,0.105,0.87,0.1,iron)
            end
            k:box(0,0.27,z-side*0.216,0.31,0.085,0.034,0x18f2ab53)
        end
    end
end

return Span
