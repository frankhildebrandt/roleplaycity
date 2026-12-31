if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Clubs = require("games.linden.klint.clubs")
local abs,floor,sqrt = math.abs,math.floor,math.sqrt

-- Match the linear colour and adaptation in native/graphics/color.hpp.
local function linear(color)
    return (floor(color/65536)%256/255)^2.2,(floor(color/256)%256/255)^2.2,(color%256/255)^2.2
end

local function light(color,level)
    local r,g,b = linear(color)
    local grey = 0.55*(0.3*r+0.6*g+0.1*b)
    local function reflected(surface)
        local x,y,z = linear(surface)
        local luma = (0.299*x*r+0.587*y*g+0.114*z*b)/(0.299*x+0.587*y+0.114*z)
        return 1.6*level*(grey+0.45*luma)
    end
    return reflected(0xffffff),reflected(0x589289)
end

-- Use the room lights sent to the renderer, including the interior dimmer.
local function room(address,power)
    local site = Clubs.sites[address]
    local lamps = {origin=site.origin}
    function lamps:light(x,y,z,r,color,level,open)
        if z>site.origin.z then return assert(open) end
        assert(not open and level>0,address)
        local lamp = {x=x-site.origin.x,y=y,z=z-site.origin.z,r2=r*r,color=color}
        lamp.white,lamp.teal = light(color,level)
        self[#self+1] = lamp
    end
    Clubs.lights(lamps,{clubHouse={club=site}},power)
    assert(#lamps==8,address)
    return lamps
end

-- Direct diffuse light on a horizontal surface or an upright face. The shadow atlas extends
-- the reach, while the core in lamps.glsl always uses the original radius. Assume a clear ray.
local function sample(lamps,reach,x,y,z,nx,nz,surface)
    local sum = 0
    for _,lamp in ipairs(lamps) do
        local u,v,w = lamp.x-x,lamp.y-y,lamp.z-z
        local d2 = u*u+v*v+w*w
        local edge = d2/(reach*reach*lamp.r2)
        if edge<1 then
            local dot = nx and u*nx+w*nz or v
            local diffuse = 0.16+0.84*math.max(0,dot/sqrt(d2))
            sum = sum+2*lamp[surface or "white"]*diffuse*(1-edge*edge)^2/(1+d2/(0.35^2*lamp.r2))
        end
    end
    return sum
end

-- Keep the mean within five percent of the original room on a half-metre grid.
local function exposure(lamps,reach,target)
    local o,sum = lamps.origin,0
    for i=-13,13 do
        for j=1,35 do
            local x,z = i/2,-j/2
            local y = Clubs.ground(o.x+x,o.z+z) or 0
            sum = sum+sample(lamps,reach,x,y+0.02,z)
        end
    end
    assert(abs(sum/(27*35)-target)<target*0.05,"Club floor exposure")
end

-- Each west bench has two seats 47 cm either side of centre, facing the dance floor.
-- The clear aisle spans four by seventeen walkable quarter-metre samples.
local function westBenches(lamps,reach)
    local low = reach==1
    for _,z in ipairs({-10.48,-12.58}) do
        for side=-1,1,2 do
            local face = sample(lamps,reach,-6.317,1.27,z+side*0.47,1,0)
            assert(face>(low and 0.038 or 0.15),"Aftercut seated eye level")
        end
    end
    local sum = 0
    for i=-23,-20 do
        for j=-54,-38 do
            local floorLight = sample(lamps,reach,i/4,0.02,j/4)
            assert(floorLight>(low and 0.021 or 0.082),"Dark spot by the west benches")
            sum = sum+floorLight
        end
    end
    assert(sum/68>(low and 0.04 or 0.152),"Aftercut west aisle")
end

-- The front truss turns through 180 degrees. Both emitters must clear their own filter.
local function lens(lamps,color,x,z,direction)
    for _,lamp in ipairs(lamps) do
        if lamp.color==color then
            local angle = math.rad(25)
            local t = (3.75-0.813-lamp.y)/math.cos(angle)
            -- The rear flag still clips the last seated guest at 0.34 m on the near rig.
            local clearance = direction>0 and 0.345 or 0.224
            assert(t>clearance and t<0.7 and abs(lamp.x-x)<0.001)
            return assert(abs(lamp.z-z-direction*t*math.sin(angle))<0.001)
        end
    end
    error("Missing Aftercut filter")
end

for power=0,1 do
    local ruby = room("7 East Cut Avenue",power)
    local cut = room("21 Civic Avenue",power)
    lens(cut,0x89dbf5,-0.7135,-12.45,1)
    lens(cut,0xff7855,2.1405,-7.55,-1)
    for _,reach in ipairs({1,1.9}) do
        assert(sample(ruby,reach,-5.36,1.58,-16.10,0,1)>0.20,"Jo")
        assert(sample(ruby,reach,-2.28,0.16,-10)>0.24,"Stage edge")
        assert(sample(ruby,reach,-5.62,0.996,-15.74)>0.22,"Jo's record")
        assert(sample(ruby,reach,-2.78,0.996,-15.74)>0.84,"Ruby second deck")
        assert(sample(cut,reach,5.34,1.58,-10.51,-1,0)>0.24,"Cam")
        assert(sample(cut,reach,3.783,0.46,-12.7,-1,0)>0.09,"Rear bass cabinet")
        assert(sample(cut,reach,4.87,1.156,-10.64)>0.15,"Cam's record")
        assert(sample(cut,reach,4.87,1.156,-9.36)>0.28,"Aftercut second deck")
        assert(sample(cut,reach,4.88,1.05,-8.77)>0.34,"Laptop")
        assert(sample(cut,reach,-2.87,0.02,-12.3)>0.15,"West edge")
        local fader = sample(cut,reach,4.882,1.13,-9.802,nil,nil,"teal")
        assert(fader>(reach==1 and 0.216 or 0.308),"Teal fader")
        westBenches(cut,reach)
        exposure(ruby,reach,reach==1 and 0.328 or 0.500)
        exposure(cut,reach,reach==1 and 0.220 or 0.393)
    end
end
print("Klint · day and night club lighting with and without the shadow atlas")
