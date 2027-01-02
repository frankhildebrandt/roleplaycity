local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Hall = {}
local oak,brass = 0x754c32,0xc3a36a

-- The two tall lights between the portal and the side rooms can be seen from both sides.
function Hall.front(b,name)
    local half,h = b.half,b.height
    local trim,skin = b.design.trim,b.design.skin
    b:box(0,(h+2.55)/2,0,5.6,h-2.55,0.28,skin)
    b:box(0,3.24,0.84,6.43,0.38,1.98,trim)
    b:box(0,3.07,1.85,6.44,0.061,0.07,brass)
    b:box(0,2.95,0.24,5.97,0.73,0.24,trim)
    b:sign(name,0,2.91,0.37,0.31,0,0xffebbc,true)
    for s=-1,1,2 do
        b:box(s*2.03,1.29,0,1.54,2.58,0.27,skin)
        b:box(s*2.66,1.56,0.18,0.38,3.12,0.62,trim)
        b:box(s*4.4,0.4,0,3.2,0.8,0.35,skin)
        b:box(s*4.4,7.125,0,3.2,0.89,0.35,skin)
        b:box(s*4.4,3.74,0,3.2,5.88,0.05,M.pane+0xbdd2d7)
        b:box(s*(half+6)/2,h/2,0,half-6,h,0.31,skin)
        b:box(s*6,h/2,0,0.36,h,0.6,trim)
        b:box(s*4.4,0.82,0,3.4,0.16,0.6,trim)
        b:box(s*4.4,6.65,0,3.4,0.16,0.6,trim)
        b:prop("krankenhaus_gruenpflanze",s*(half-0.98),-6.49)
        b:light(s*5,4.16,-12,10,0xffe6c6,1.05)
        b:light(s*5,4.16,-20,9.5,0xffebd5,1.08)
        for i=0,3 do
            local z = -6.8-i*5.2
            b:box(s*(half-0.18),3.7,z,0.31,7.4,0.39,trim)
            b:box(s*(half-0.39),2.37,z,0.19,1.18,0.25,0x01ffdda2)
        end
    end
    b:box(0,7.38,0,2*half,0.24,0.72,trim)
end

function Hall.pew(b,x,z,width,fabric)
    b:solid(x,0.49,z,width,0.98,0.72)
    local n = math.floor(width/0.93)
    b.pews = b.pews or {}
    b.pews[#b.pews+1] = {x=x,z=z,w=width,fabric=fabric,n=n}
    for i=1,n do b:seat(x+(i-(n+1)/2)*width/n,z,0) end
end

-- End cheeks carry the arm caps. The long span also rests on two inner supports.
local function pew(k,p)
    local w = p.w
    k:box(0,0.391,0,w-0.15,0.049,0.539,oak)
    k:box(0,0.331,-0.19,w-0.15,0.092,0.041,oak)
    k:box(0,0.641,0.275,w-0.15,0.557,0.047,oak)
    k:bevel(0,0.936,0.275,w,0.074,0.104,oak,0.016)
    for s=-1,1,2 do
        local x = s*(w/2-0.055)
        k:bevel(x,0.343,0,0.103,0.686,0.613,oak,0.012)
        k:bevel(x,0.701,0,0.11,0.045,0.661,oak,0.016)
        k:box(x,0.803,0.247,0.1,0.201,0.124,oak)
        k:box(s*w/6,0.184,0,0.066,0.368,0.524,oak)
        if k.detail==0 then
            k:bevel(x,0.038,0,0.13,0.076,0.683,oak,0.013)
            k:rod(x,0.62,0.133,s*(w/2+0.003),0.62,0.133,0.025,brass,10)
        end
    end
    local step = w/p.n
    for i=1,p.n do
        local x = (i-(p.n+1)/2)*step
        local inset = i==1 and 0.051 or i==p.n and -0.051 or 0
        local span = step-2*math.abs(inset)
        k:bevel(x+inset,0.445,-0.009,span-0.014,0.06,0.503,p.fabric,0.024,0.013)
        if k.detail==0 then
            k:bevel(x+inset,0.679,0.301,span-0.073,0.36,0.019,0x663e29,0.008)
            k:box(x+inset,0.882,0.305,span-0.068,0.012,0.019,brass)
        end
    end
end

function Hall.drawPews(k,b)
    for _,p in ipairs(b.pews) do pew(k:at(p.x,0,p.z),p) end
end

function Hall.pendant(k,x,z,y,r)
    k:post(x,y,z,0.036,7.6-y,brass)
    k:loop(x,y,z,r,r,0.056,brass,false,16)
    for i=1,8 do
        local t = i*math.pi/4
        local u,v = x+r*math.cos(t),z+r*math.sin(t)
        k:post(u,y-0.27,v,0.083,0.45,0x01ffe0a2,0.106)
        if i%2==0 then k:rod(x,y+1.23,z,u,y,v,0.023,brass) end
    end
end

function Hall.arch(k,x,y,z,rx,ry,r,color)
    local u,v = x+rx,y
    local count,sides = k.detail<2 and 16 or 8,k.detail<2 and 6 or 4
    for i=1,count do
        local a = i*math.pi/count
        local p,q = x+rx*math.cos(a),y+ry*math.sin(a)
        k:rod(u,v,z,p,q,z,r,color,sides)
        u,v = p,q
    end
end

-- A filled arch: the straight part up to y and a round or pointed head above it. Blind windows fill their frames with it.
function Hall.blind(k,x,low,y,z,rx,ry,color,pointed)
    Paint.face(k,x,(low+y)/2,z,2*rx,y-low,color)
    if pointed then return k:tri(x-rx,y,z,x+rx,y,z,x,y+ry,z,color) end
    local u,v = x+rx,y
    for i=1,6 do
        local a = i*math.pi/6
        local p,q = x+rx*math.cos(a),y+ry*math.sin(a)
        k:tri(x,y,z,u,v,z,p,q,z,color)
        u,v = p,q
    end
end

-- Courses of a second stone run across both closed fields beside the hall windows.
function Hall.courses(k,half,low,high,pitch,h,color)
    local w = half-6.38
    for side=-1,1,2 do
        for y=low,high,pitch do Paint.face(k,side*(half+6.02)/2,y,0.166,w,h,color) end
    end
end

return Hall
