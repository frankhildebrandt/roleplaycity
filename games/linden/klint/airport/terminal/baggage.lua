local F = require("games.linden.klint.airport.terminal.fixtures")
local M = require("games.linden.scenery.materials")
local Frame = require("games.linden.scenery.city.frame")
local Lost = require("games.linden.scenery.traces.models.lost")
local Baggage = {}
local iron,steel,amber = M.iron+0x343b3c,0x939b95,0xdf9935
local x,z,r,run = 76,37.5,1.48,15.2
local sorting = require("games.linden.klint.airport.terminal.sorting")
local half = run+math.pi*r

-- Arc length parametrisation keeps each bag moving at the same speed around both ends.
local function track(distance)
    local s = distance% (2*half)
    local sign = s < half and 1 or -1
    s = s%half
    if s < run then return sign*r,sign*(s-run/2),sign==1 and 0 or math.pi end
    local a = (s-run)/r
    return sign*r*math.cos(a),sign*(run/2+r*math.sin(a)),(sign==1 and 0 or math.pi)-a
end

-- The half-discs meet the straight run at its ends without covering the deck twice.
local function layer(k,radius,low,high,color)
    k:box(0,(low+high)/2,0,2*radius,high-low,run,color)
    local steps = k.detail==0 and 32 or 16
    for s=-1,1,2 do
        local centre = s*run/2
        local u,v = s*radius,centre
        for i=1,steps do
            local a = math.pi*i/steps
            local p,q = s*radius*math.cos(a),centre+s*radius*math.sin(a)
            k:tri(0,high,centre,p,high,q,u,high,v,color)
            k:tri(0,low,centre,u,low,v,p,low,q,color)
            k:tri(u,low,v,u,high,v,p,high,q,color)
            k:tri(u,low,v,p,high,q,p,low,q,color)
            u,v = p,q
        end
    end
end

local function belt(k)
    if k.detail > 1 then return end
    local start = k.g.smooth and k.g:triangles()
    local bottom = 0.026
    for _,v in ipairs({{1.91,0.49,iron},{1.93,0.52,amber},{1.95,0.59,steel},{1.86,0.61,0x212626},
                       {0.82,0.69,steel},{0.74,0.75,iron}}) do
        local radius,h,c = unpack(v)
        layer(k,radius,bottom,h,c)
        bottom = h
    end
    if start then k.g:smooth(15,start) end
    for i=0,195 do
        local u,v,a=track(i*half/98)
        k:box(u,0.615,v,0.76,0.01,0.022,0x4a5050,math.deg(a))
    end
    sorting(k,run,r)
end

function Baggage.install(site)
    site.part(belt,x,z,0)
    site.solid(x-1.94,z,3.91,20.78,6.3)
    site.solid(x+1.05,z,2.15,run,0.79)
    for s=-1,1,2 do
        site.solid(x+0.48,z+s*(run/2+r),1.04,2.19,2.14)
        site.solid(x+0.89,z+s*(run/2+0.69),1.85,1.4,0.79)
        site.solid(x+0.63,z+s*(run/2+1.5),1.32,0.52,0.79)
        site.light(x+0.86,3.46,z+s*5.9,6.1,0xffe6bd,1.34)
    end
    F.sign(site,"01   BAGGAGE CLAIM",x+0.35,3,z,90,6.1,3.73)
end

local function suitcase(k,color)
    k:box(0,0.15,0,0.69,0.29,0.47,color)
    k:box(0,0.15,0,0.7,0.027,0.48,iron)
    for s=-1,1,2 do
        k:box(s*0.19,0.15,0,0.048,0.31,0.49,iron)
        k:post(-0.3,0.01,s*0.2,0.063,0.095,iron)
    end
    k:box(0.37,0.15,0,0.064,0.05,0.17,steel)
    k:box(0.26,0.3,0.08,0.12,0.012,0.21,0xddd4bd,-12)
end

function Baggage.draw(cache,renderer,eye,seconds)
    if math.abs(eye.z-z-13056)>32 or math.abs(eye.x-x)>32 then return end
    for i,color in ipairs({0x924431,0,0x234f52,0xc79946,0,0x4c3a30,0x38445c,0x1d3b4b,0x865323,0x437567,0x9c5035,0x476780,0,0x66383a,0xc19147,0x384346}) do
        if not cache[i] then
            local g=Geometry.new()
            local k=Frame.new(g,{x=0,z=0},{x=0,y=0,z=0,yaw=0},0)
            if i==2 or i==13 then Lost.rollkoffer(k)
            elseif i==5 then Lost.rucksack(k)
            else suitcase(k,color) end
            g:upload()
            cache[i]=g
        end
        local u,v,yaw=track(0.59*seconds+half*i/8)
        renderer:draw(cache[i],x+u,0.63,13056+z+v,yaw+i*0.19,0,0)
    end
end

return Baggage
