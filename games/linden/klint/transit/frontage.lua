local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Spills = require("games.linden.scenery.traces.models.spills")
local Fixtures = require("games.linden.klint.furniture.fixtures")
local Surface = require("games.linden.klint.lanes.surface")
local car = require("games.linden.vehicles.body")
local iron,stone = M.iron+0x353838,M.concrete+0x706d65
local zinc = M.iron+0x9b9c9b
local cream,red = M.chalk+0xbdb6a4,M.iron+0x803b2f

-- Taper the service road inland where the original shoreline meets the reclaimed land.
local function street(site,x,z,u,v)
    local dx,dz = u-x,v-z
    local length = math.sqrt(dx*dx+dz*dz)
    local count,angle = math.ceil(length/20),math.deg(math.atan2(-dz,dx))
    for i=1,count do
        local t = (i-0.5)/count
        local a,b = x+t*dx,z+t*dz
        local p = {index=i,length=length/count,clear=i>1 and i<count,worn=true}
        if p.clear and i%2==0 then
            p.lamp,p.shift=-1,0
            site.solid(a+4.74*dz/length,b-4.74*dx/length,0.36,0.36,5.75)
            site.light(a+2.35*dz/length,5.62,b-2.35*dx/length,11,0xffbc73,1.35)
        end
        site.part(Surface.draw,a,b,angle,p)
    end
    site.part(Surface.corner,x,z,0)
end

local function yard(k,w,d)
    Paint.sheet(k,0,0.021,0,w,d,M.asphalt+0x50504d)
    if k.detail>1 then return end
    Paint.sheet(k,0,0.025,d/2-0.7,w,0.34,stone)
    if k.detail==0 then Spills.oelhaut(k:at(1,0.024,2,17)) end
end

local function guard(k,w)
    k:box(0,0.22,0,w,0.49,0.41,stone)
    k:box(0,0.8,0,w,0.23,0.12,iron)
    if k.detail>1 then return end
    local n = math.ceil(w/2.5)
    for i=1,n do
        local x = w*((i-0.5)/n-0.5)
        k:box(x,0.65,0,0.12,0.67,0.13,iron)
        k:box(x,0.84,0,0.17,0.113,0.16,0xd28d38)
    end
end

local function barrier(site,x,z,angle,w)
    site.part(guard,x,z,angle,w)
    site.solid(x,z,w,0.41,0.96,0,angle)
end

local function bay(k,color,last)
    if k.detail==3 then return end
    Paint.sheet(k,-1.34,0.032,0,0.084,5.45,cream)
    if last then Paint.sheet(k,1.34,0.032,0,0.084,5.45,cream) end
    k:box(0,0.097,2.38,1.74,0.16,0.23,stone)
    if color then
        k.triangle = k.tri
        car(k,1,k.detail==0 and 1 or 2,color,color)
        if k.detail==0 then
            for i=-1,1 do k:box(0,0.59+i*0.069,-1.967,0.83,0.021,0.02,zinc) end
            for s=-1,1,2 do
                k:box(s*0.76,1.23,0.24,0.083,0.58,0.13,iron)
                k:box(s*0.88,1.01,-0.73,0.24,0.12,0.17,color)
            end
            k:box(0,0.49,-1.948,0.51,0.14,0.02,0xc0bcac)
        end
    end
end

local coats = {0x39464d,0x867c6d,false,0x543935,0x939793}
local function parking(site,x,z,angle)
    for i=-2,2 do
        local u = x+i*2.7
        local color = coats[(i+math.floor(x))%5+1]
        site.part(bay,u,z,angle or 0,color,i==(angle==180 and -2 or 2))
        if color then site.solid(u,z,1.84,3.94,1.62) end
    end
end

local function key(k)
    k:loop(-0.15,0,0,0.109,0.109,0.023,0xffedcb,true,10)
    k:rod(-0.05,0,0,0.25,0,0,0.027,0xffedcb)
    for i=1,2 do k:box(0.116*i,-0.047,0,0.043,0.091,0.042,0xffedcb) end
end

local function booth(k)
    k:box(0,0.54,0,4.52,1.05,2.54,iron)
    k:box(0,1.86,0,4.42,1.62,2.43,M.glass+0x33474b)
    k:box(0,2.81,0,4.96,0.38,3.17,M.iron+0x9d672f)
    k:box(0,1.06,1.39,4.58,0.082,0.58,stone)
    for i=-2,2 do k:box(i*1.11,1.82,1.22,0.084,1.68,0.094,iron) end
    if k.detail>1 then return end
    key(k:at(-1.91,2.81,1.623))
    k:box(0,2.59,1.44,2.45,0.083,0.18,0x18ffda95)
    k:box(-1.64,1.77,1.26,0.83,1.14,0.11,iron)
    for i=-2,2 do
        for j=-1,1 do
            k:box(-1.64+j*0.24,1.77+i*0.208,1.33,0.218,0.18,0.045,stone)
            k:box(-1.59+j*0.24,1.77+i*0.208,1.36,0.031,0.072,0.012,iron)
        end
    end
end

local function motel(k)
    k:box(0,3.54,1.64,9.12,0.29,3.55,iron)
    k:box(0,3.52,3.39,9.14,0.44,0.19,red)
    for s=-1,1,2 do
        k:box(s*4.29,1.79,3.08,0.17,3.57,0.17,iron)
        k:box(s*4.29,0.44,3.08,0.34,0.88,0.34,stone)
        k:box(s*2.6,3.34,1.68,0.21,0.12,2.48,0x18ffcb8b)
    end
    if k.detail>1 then return end
    k:box(0,3.69,3.53,8.96,0.047,0.076,0x18f87a4c)
    k:cord(0.028,0x18ffb07a,{-2.19,3.35,3.53,-2.07,3.62,3.53,-1.92,3.45,3.53,
                             -1.77,3.62,3.53,-1.65,3.35,3.53})
    for i=-2,2 do k:box(i*1.72,3.33,1.67,0.086,0.16,3.34,iron) end
end

local function fixture(site,kind,x,z)
    local item = Fixtures[kind]
    site.part(item.draw,x,z,180,{seed=x})
    site.solid(x,z,item[1],item[2],item[3])
end

return function(site)
    for _,road in ipairs(require("games.linden.klint.transit.access")) do
        street(site,unpack(road))
    end
    for x=-352,-212,20 do barrier(site,x,13025.55,0,19.92) end
    barrier(site,211,13025.55,0,20)
    barrier(site,-366.46,13031,90,7.5)
    barrier(site,224.46,13031,90,7.5)
    for x=-347,-187,32 do site.part(yard,x,13043,0,32,16) end
    for x=-155,37,32 do site.part(yard,x,13038,0,32,26) end
    for x=131,211,20 do site.part(yard,x,13043,0,20,16) end

    require("games.linden.klint.transit.courtyard")(site,parking)
    parking(site,-124.5,13047)
    parking(site,41,13047)
    parking(site,127,13047)
    site.part(booth,131,13040,180)
    site.solid(131,13040,4.52,2.54,3)
    site.light(131,2.43,13038.3,6,0xffcb89,1.17)
    site.sign("CONWAY CAR RENTAL",130.74,2.81,13038.39,180,0.22,0xffedcb)
    site.part(motel,19,13035,180)
    site.solid(19,13033.36,9.12,3.55,0.29,3.39)
    for s=-1,1,2 do site.solid(19+s*4.29,13031.92,0.34,0.34,3.54) end
    site.light(19,3.13,13033,9,0xffb378,1.17)
    site.sign("MARSH MOTEL",18.74,3.49,13031.48,180,0.29,0xffdfa7)

    for _,x in ipairs({-299,-261,-221,-159,-31,160,194}) do
        fixture(site,"dumpster",x,13048)
        fixture(site,"scrap",x+1,13045)
    end
    for _,x in ipairs({-355,-232,-179,154,204}) do fixture(site,"hydrant",x,13036.39) end
    fixture(site,"mailbox",10,13034)
    fixture(site,"fence",42,13050.4)
    fixture(site,"fence",127,13050.4)
end
