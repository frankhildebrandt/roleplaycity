local M = require("games.linden.scenery.materials")
local yellow,faded = M.iron+0xd49126,M.iron+0xc58a30
local iron,black,gasket,glass = M.iron+0x353c3b,0x191f20,0x2b2620,0x303638
local bottom,top,back,front = -0.68,0.68,-0.2,0.2
local side,radius,lip = 0.255,0.07,0.03

-- Two chords turn each rear corner in three equal steps. An inset keeps the centre of the bend.
local function outline(inset)
    local r = radius-inset
    local x,z = side-inset,back+radius
    local u,v = x-0.366*r,z-0.634*r
    return {{x,front},{x,z},{u,v},{x-r,z-r},{r-x,z-r},{-u,v},{-x,z},{-x,front}}
end
local rim,crown,seam = outline(0),outline(lip),outline(-0.002)

local function quad(k,color,x,y,z,u,v,w,a,b,c,d,e,f)
    k:tri(x,y,z, u,v,w, a,b,c, color)
    k:tri(x,y,z, a,b,c, d,e,f, color)
end

-- Join two outlines around both sides and the back. The door closes the front.
local function band(k,color,low,y,high,v)
    for i=1,#low-1 do
        local a,b,c,d = low[i],low[i+1],high[i+1],high[i]
        quad(k,color, a[1],y,a[2], b[1],y,b[2], c[1],v,c[2], d[1],v,d[2])
    end
end

-- Raise a cover with sloping edges. A negative rise faces the back of the signal.
local function cover(k,color,y,z,w,h,rise,inset)
    local s = rise>0 and 1 or -1
    local base,face = {},{}
    for i,p in ipairs({{-1,-1},{1,-1},{1,1},{-1,1}}) do
        base[i] = {s*p[1]*w/2,y+p[2]*h/2}
        face[i] = {s*p[1]*(w/2-inset),y+p[2]*(h/2-inset)}
    end
    for i=1,4 do
        local a,b,c,d = base[i],base[i%4+1],face[i%4+1],face[i]
        quad(k,color, a[1],a[2],z, b[1],b[2],z, c[1],c[2],z+rise, d[1],d[2],z+rise)
    end
    local a,b,c,d = unpack(face)
    z = z+rise
    quad(k,color, a[1],a[2],z, b[1],b[2],z, c[1],c[2],z, d[1],d[2],z)
end

local function body(k)
    band(k,yellow,crown,bottom,rim,bottom+lip)
    band(k,yellow,rim,bottom+lip,rim,top-lip)
    band(k,yellow,rim,top-lip,crown,top)
    local a = crown[1]
    for i=2,#crown-1 do
        local b,c = crown[i],crown[i+1]
        k:tri(a[1],top,a[2], b[1],top,b[2], c[1],top,c[2], yellow)
        k:tri(a[1],bottom,a[2], c[1],bottom,c[2], b[1],bottom,b[2], yellow)
    end
    local x,y = side-lip,top-lip
    quad(k,yellow, -side,-y,front, side,-y,front, side,y,front, -side,y,front)
    quad(k,yellow, -side,y,front, side,y,front, x,top,front, -x,top,front)
    quad(k,yellow, -x,bottom,front, x,bottom,front, side,-y,front, -side,-y,front)
end

-- The hood reaches furthest above the lens and tapers to nothing below it, so side views stay open.
local face,edge = 0.25,0.17
local ribs = {}
for i,reach in ipairs({0,0.036,0.1,0.165,0.19,0.165,0.1,0.036,0}) do
    local a = (i-5)*math.pi/6
    ribs[i] = {x=math.sin(a),y=math.cos(a),reach=reach}
end

-- One skin runs from its radius on the door to the common front edge. Descending ribs face inwards.
local function skin(k,y,r,first,last)
    local step = first<last and 1 or -1
    for i=first,last-step,step do
        local a,b = ribs[i],ribs[i+step]
        local ar,br = a.reach>0 and edge or r,b.reach>0 and edge or r
        local x,z,u,w = a.x*ar,face+a.reach,b.x*br,face+b.reach
        local ay,by = y+a.y*ar,y+b.y*br
        if a.reach>0 then k:tri(a.x*r,y+a.y*r,face, x,ay,z, u,by,w, black) end
        if b.reach>0 then k:tri(a.x*r,y+a.y*r,face, u,by,w, b.x*r,y+b.y*r,face, black) end
    end
end

-- The crown of the dark glass stops just behind the lit lens.
local function lens(k,y)
    local r,n = 0.158,12
    for i=1,n do
        local a,b = 2*math.pi*(i-1)/n,2*math.pi*i/n
        k:tri(0,y,0.2585, r*math.cos(a),y+r*math.sin(a),0.2535, r*math.cos(b),y+r*math.sin(b),0.2535, glass)
    end
end

-- The saddle wraps the mast arm and sits in the crown of the casting.
local function saddle(k)
    k:box(0,0.717,0,0.2,0.2,0.19,iron)
end

-- A cast body in three sections, seen from the pavement and the windows. The centre of the lenses is the origin.
return function(k,pitch)
    local start = k.g.smooth and k.g:triangles()
    body(k)
    cover(k,black,0,front,0.438,1.26,face-front,0.012)
    for i=-1,1 do
        local y = i*pitch
        cover(k,faded,y,back,0.33,0.3,-0.018,0.015)
        lens(k,y)
        skin(k,y,0.177,1,#ribs)
        skin(k,y,0.163,#ribs,1)
    end
    for s=-1,1,2 do band(k,gasket,seam,s*pitch/2-0.006,seam,s*pitch/2+0.006) end
    saddle(k)
    if start then k.g:smooth(32,start) end
end
