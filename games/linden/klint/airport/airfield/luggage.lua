local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Surface = require("games.linden.klint.airport.airfield.surface")
local black,metal,paper = 0x1f2122,0xa3a49d,0xdcd8c8
local canvas,leather,brass = M.wear+0x8a4434,0x5a3524,0xb08d4c
local olive,tan = M.wear+0x59614a,M.wear+0x9a7a4c
local blue,groove = 0x2f647a,0x24505f
local Luggage = {}

-- A blank airline tag looped through a grip.
local function tag(k,x,y,z,length)
    k:tri(x-0.016,y,z,x-0.024,y-length,z+0.012,x+0.012,y-length,z+0.012,paper)
    k:tri(x-0.016,y,z,x+0.012,y-length,z+0.012,x+0.018,y,z,paper)
end

local function castors(k)
    for x=-1,1,2 do
        if k.detail>0 then
            k:box(x*0.165,0.032,0,0.04,0.064,0.2,black)
        else
            for z=-1,1,2 do
                Surface.turn(k,x*0.165-z*0.012,0.028,z*0.085,
                    {{-0.013,0},{-0.013,0.028,black},{0.013,0.028,black},{0.013,0,metal}},10)
                k:box(x*0.165,0.05,z*0.085,0.045,0.026,0.036,black)
            end
        end
    end
end

-- A hard shell stands on four castors with its telescopic grip pushed in.
local function trolley(k)
    Surface.pad(k,0,0.375,0,0.46,0.63,0.25,blue,0.075,0.045,{upright=true})
    Surface.pad(k,0,0.375,0,0.468,0.638,0.026,black,0.078,0.005,{upright=true,plain=true})
    castors(k)
    k:bevel(0,0.715,-0.055,0.2,0.028,0.034,black,0.009)
    for s=-1,1,2 do
        for i=-2,2 do k:box(i*0.074,0.375,s*0.124,0.026,0.47,0.01,s>0 and blue or groove) end
    end
    if k.detail>0 then return end
    for i=-1,2 do k:box(i*0.074-0.037,0.375,0.1246,0.012,0.44,0.003,groove) end
    k:cord(0.011,black,{-0.07,0.686,0.05, -0.05,0.715,0.05, 0.05,0.715,0.05, 0.07,0.686,0.05})
    k:cord(0.011,black,{0.227,0.3,0.03, 0.256,0.32,0.03, 0.256,0.43,0.03, 0.227,0.45,0.03})
    Paint.face(k,-0.15,0.17,0.1262,0.07,0.007,0x8aa3a8,24)
    Paint.face(k,0.15,0.6,0.1262,0.05,0.006,0x8aa3a8,-31)
    tag(k,0.262,0.33,0.03,0.15)
end

-- An old canvas case lies flat on its leather corners. Two straps hold the lid, and carry the case where the simpler
-- model leaves out the corners.
local function canvasCase(k)
    local w,h,d,y = 0.74,0.25,0.48,0.137
    local foot = k.detail==0 and 0.006 or 0
    local strap = 0.268-foot
    Surface.pad(k,0,y,0,w,h,d,canvas,0.06,0.035)
    k:box(0,0.16,0,w-0.08,0.012,d+0.006,leather)
    for x=-1,1,2 do
        Surface.pad(k,x*0.2,strap/2+foot,0,0.046,strap,d+0.012,leather,0.022,0.02,{plain=true})
        if k.detail==0 then
            k:bevel(x*0.2,0.175,d/2+0.009,0.066,0.05,0.012,brass,0.004)
            for z=-1,1,2 do
                for t=-1,1,2 do
                    Surface.pad(k,x*(w/2-0.04),y+t*0.0945,z*(d/2-0.04),0.104,0.085,0.104,
                        leather,0.048,0.024,{plain=true})
                end
            end
        end
    end
    k:cord(0.014,leather,{-0.08,0.125,d/2, -0.062,0.115,d/2+0.042, 0.062,0.115,d/2+0.042, 0.08,0.125,d/2})
    if k.detail==0 then tag(k,0.045,0.115,d/2+0.056,0.09) end
end

-- Position along the filled bag and its share of the full girth there.
local girth = {{-0.29,0.5},{-0.28,0.8},{-0.25,0.96},{-0.1,1},{0.07,0.965},{0.25,0.97},{0.28,0.81},{0.29,0.5}}

-- The filled body of the bag lies flat where it touches the case below.
local function barrel(k,color)
    local steps = k.detail==0 and 14 or 8
    local rows = {}
    for i,p in ipairs(girth) do
        local row = {}
        for j=1,steps do
            local a = 2*math.pi*(j-0.5)/steps-math.pi/2
            local y,z = 0.135+0.142*p[2]*math.sin(a),0.145*p[2]*math.cos(a)
            row[j] = {p[1],p[2]<0.9 and math.max(0.02,y) or y<0.011 and 0 or y,z}
        end
        row[steps+1] = row[1]
        rows[i] = row
    end
    Surface.smooth(k,50,function()
        Surface.skin(k,rows,color,true)
        for i,row in ipairs({rows[1],rows[#rows]}) do
            for j=3,steps do
                local a,b,c = row[1],row[j-1],row[j]
                if i==2 then b,c = c,b end
                k:tri(a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],color)
            end
        end
    end)
end

-- Webbing runs up both sides of the bag and meets in two soft carrying loops.
local function duffel(k)
    barrel(k,olive)
    if k.detail==0 then k:box(-0.01,0.274,0,0.46,0.008,0.016,black) end
    for side=-1,1,2 do
        local points = {}
        for i,x in ipairs({-0.14,0.14}) do
            local up = {x,0.06,side*0.131, x,0.135,side*0.149, x,0.215,side*0.124, x*0.8,0.27,side*0.075}
            if i==2 then up = {x*0.8,0.27,side*0.075, x,0.215,side*0.124, x,0.135,side*0.149, x,0.06,side*0.131} end
            for _,v in ipairs(up) do points[#points+1] = v end
            if i==1 then
                for _,v in ipairs({-0.06,0.33,side*0.05, 0.06,0.33,side*0.05}) do points[#points+1] = v end
            end
        end
        k:cord(0.0115,tan,points)
        if k.detail==0 then k:rod(-0.05,0.33,side*0.05,0.05,0.33,side*0.05,0.017,leather,6) end
    end
end

-- Resting height above the deck and place of each piece. The bag lies on the straps of the canvas case.
Luggage.pieces = {
    {draw=trolley,x=0.71,y=0,z=0.12,angle=-9},
    {draw=canvasCase,x=-0.4,y=0,z=0.16,angle=4},
    {draw=duffel,x=-0.42,y=0.268,z=0.14,angle=-5},
}

function Luggage.draw(k,deck)
    if k.detail>1 then
        k:box(-0.4,deck+0.24,0.15,0.72,0.48,0.42,canvas)
        return k:box(0.71,deck+0.35,0.12,0.46,0.7,0.25,blue)
    end
    for _,p in ipairs(Luggage.pieces) do p.draw(k:at(p.x,deck+p.y,p.z,p.angle)) end
end

return Luggage
