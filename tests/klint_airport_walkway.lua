local Frame = require("games.linden.scenery.city.frame")
local walkway = require("games.linden.klint.airport.airfield.walkway")
local Finishes = require("games.linden.klint.airport.terminal.finishes")
local mat = require("games.linden.klint.airport.terminal.mat")
local origin = {x=0,y=0,z=0,yaw=0}
local green,markings,wear = {},{},{}

local function side(a,b,p)
    return (b.z-a.z)*(p.x-a.x)-(b.x-a.x)*(p.z-a.z)
end

local function triangle(_,x,y,z,u,v,w,a,b,c)
    if y<0.054 then return end
    local face = {{x=x,z=z},{x=u,z=w},{x=a,z=c}}
    assert(y==v and y==b and y<=0.058 and side(unpack(face))>0)
    local layer = y==0.054 and green or y==0.058 and markings or wear
    layer[#layer+1]=face
end

local function onPath(p)
    for _,face in ipairs(green) do
        local a,b,c = unpack(face)
        if side(a,b,p)>=0 and side(b,c,p)>=0 and side(c,a,p)>=0 then return true end
    end
end

-- A separating edge catches even a narrow wheel mark crossing a rotated arrowhead.
local function separate(face,other)
    local a = face[3]
    for _,b in ipairs(face) do
        if side(a,b,other[1])<0 and side(a,b,other[2])<0 and side(a,b,other[3])<0 then return true end
        a=b
    end
end

walkway(Frame.new({triangle=triangle},origin,origin,0))
assert(#markings==8*2+5*3 and #wear>0)
for _,face in ipairs(wear) do
    for _,p in ipairs(face) do assert(onPath(p),"Wear outside the green lane") end
    for _,mark in ipairs(markings) do
        assert(separate(face,mark) or separate(mark,face),"Wear on the apron crossing or an arrow")
    end
end
print(("Ironhook · %d wear triangles clear of %d marking triangles"):format(#wear,#markings))

-- Each bevel meets the hall floor and each rib meets its backing. Only door mats get wet.
local mats,wet = 0,0
local function part(draw,x,z,turn,w,d,...)
    if draw~=mat then return end
    local area,water,ribs = 0,false,0
    local mesh = {}
    function mesh:triangle(x,y,z,u,v,t,a,b,c)
        local twice = (t-z)*(a-x)-(u-x)*(c-z)
        local lo,hi = math.min(y,v,b),math.max(y,v,b)
        assert(twice>0 and lo>=0.026 and hi<=0.038)
        if hi<=0.035 then
            assert((lo==0.026 or lo==0.035) and hi==0.035)
            area = area+twice/2
        elseif hi==0.038 then
            assert(lo==0.035)
            ribs = ribs+1
        else
            assert(lo==hi and hi==0.0365 and math.max(math.abs(z),math.abs(t),math.abs(c))<d/2-0.065)
            water = true
        end
    end
    draw(Frame.new(mesh,origin,origin,0),w,d,...)
    assert(math.abs(area-w*d+2*0.045^2)<1e-8,"Gap at mat corner")
    assert(ribs>19*6 and water==(z<2 or z>46))
    mats = mats+1
    if water then wet = wet+1 end
end
Finishes.install({part=part})
assert(mats==5 and wet==2)
print(("Ironhook · %d fitted mats, %d wet thresholds"):format(mats,wet))
