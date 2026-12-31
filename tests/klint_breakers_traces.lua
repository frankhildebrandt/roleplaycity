local Frame = require("games.linden.scenery.city.frame")
local residence = require("games.linden.klint.breakers.residence")
local traces = require("games.linden.klint.breakers.traces")
require("games.linden.klint.lanes")
require("games.linden.klint.breakers.gardens")
require("games.linden.klint.homes.stock").all()
local origin = {x=0,y=0,z=0,yaw=0}
local function skip() end

-- Check every vertex in the house frame, including the raised slabs at 2 and 6 Crown Walk.
local function support(b,x,y,z)
    if y>3 then
        local top = b.interior and 3.455 or 3.35
        local offset = z-b.d/2-(b.interior and 0 or 0.025)
        assert(b.home=="villa" and math.abs(x)<b.w/2-0.1 and y>=top-0.314 and y<top-0.026,b.address)
        assert(offset>0.003 and offset<0.03,b.address)
        return "balcony"
    elseif y<0.15 then
        local p = b.path
        assert(math.abs(x-p.center)<p.w/2 and math.abs(x)>0.75,b.address)
        assert(z>p.start and z<p.flat-0.01 and y>=0.105 and y<0.12,b.address)
        return "path"
    end
    for _,bed in ipairs(b.beds) do
        if math.abs(x-bed.x)<bed.w/2-0.09 then
            if y>=0.4725 then
                assert(y<0.52 and math.abs(z-bed.z)<0.34,b.address)
                return "soil"
            end
            assert(y>0.02 and y<0.42 and math.abs(z-bed.z-0.43)<0.0001,b.address)
            return "stone"
        end
    end
    error(b.address.." unsupported garden detail")
end

-- The same faces must reappear in the nearest mesh and disappear from all coarser ones.
local function check(b)
    local probe,seen,faces = {},{},{}
    local cost = 0
    function probe:box(x,y,z,w,h,d)
        local front = b.d/2+(b.interior and 0 or 0.025)
        assert(z-d/2<front and z+d/2>front and y>3 and w<0.25 and h<0.08,b.address)
        cost=cost+12
    end
    function probe:tri(x,y,z,u,v,w,a,c,d,color)
        local on = support(b,x,y,z)
        assert(support(b,u,v,w)==on and support(b,a,c,d)==on,b.address)
        local ny,nz = (w-z)*(a-x)-(u-x)*(d-z),(u-x)*(c-y)-(v-y)*(a-x)
        local flat = on=="path" or on=="soil"
        assert((flat and ny>0) or (not flat and nz>0),b.address)
        seen[on]=true
        faces[#faces+1] = {x,y,z,u,v,w,a,c,d,color}
        cost=cost+1
    end
    traces(probe,b)
    assert(cost<=64 and seen.path and seen.soil and seen.stone and (seen.balcony or b.home=="apartments"),b.address)
    local mesh = {box=skip,tube=skip,oval=skip,plant=skip,grass=skip,still=skip,joint=skip}
    for detail=0,3 do
        local count = 0
        function mesh:triangle(x,y,z,...)
            local f = faces[count+1]
            if not f or f[1]~=x or f[2]~=y or f[3]~=z then return end
            for i=4,10 do if f[i]~=select(i-3,...) then return end end
            count=count+1
        end
        residence(Frame.new(mesh,origin,origin,detail),b)
        assert(count==(detail==0 and #faces or 0),b.address)
    end
    return cost
end

local homes,peak = 0,0
for _,b in ipairs(require("games.linden.klint.oldtown").houses) do
    if b.home then homes,peak = homes+1,math.max(peak,check(b)) end
end
assert(homes>100)
print(("PASS The Breakers · %d gardens · at most %d extra triangles near, none at distance"):format(homes,peak))
