local brands = require("games.linden.klint.houses.shops").list
local mark = require("games.linden.klint.houses.marks")
local Paint = require("games.linden.scenery.traces.paint")
local M = require("games.linden.scenery.materials")
local iron, brass = M.iron+0x263336, 0xbc9761
local arts = {brands.loft[2],brands.loft[3],brands.loft[1]}
local harbor = {brands.quay[1],brands.tenement[3],brands.luxury[2]}

-- Print the same shop emblems as the street signs, flat against the paper.
local function poster(k,shop)
    local paper = 0xe7d8b8
    k:box(0,1.51,0.666,0.764,2.1,0.022,shop.color)
    Paint.face(k,0,1.52,0.679,0.73,0.83,shop.ink)
    Paint.face(k,0,1.52,0.681,0.701,0.8,shop.color)
    mark({box=function(_,x,y,z,w,h,_,ink,a)
        Paint.face(k,x,y,z,w,h,ink,math.deg(a))
    end},shop,0,1.52,0.684)
    for i=0,2 do
        Paint.face(k,0,0.62+i*0.091,0.68,0.68,0.043,shop.ink)
    end
    Paint.face(k,0,2.46,0.68,0.65,0.016,paper)
end

local function column(k,ads)
    if k.detail>1 then return end
    k:post(0,0.03,0,0.87,0.2,iron,0.8,32)
    k:post(0,0.23,0,0.8,0.055,brass,nil,32)
    k:post(0,0.285,0,0.79,0.16,iron,0.76,32)
    k:post(0,0.445,0,0.65,2.14,iron,nil,24)
    for i=0,5 do poster(k:at(0,0,0,i*60),ads[i%3+1]) end
    k:post(0,2.58,0,0.8,0.075,0x01ffe0ae,nil,32)
    k:post(0,2.655,0,0.84,0.15,iron,0.81,32)
    k:post(0,2.805,0,0.82,0.034,brass,nil,32)
    k:post(0,2.839,0,0.79,0.14,iron,0.38,32)
end

local function rack(k)
    if k.detail>1 then return end
    k:box(0,0.085,0,1.03,0.11,0.6,iron)
    k:box(0,0.9,-0.09,0.95,1.54,0.072,iron)
    for row=0,3 do
        local y=0.46+row*0.3
        local ads=row%2==0 and arts or harbor
        k:box(0,y-0.15,0.02,1.01,0.03,0.2,brass)
        for i=-2,2 do
            local x,b=i*0.18,ads[(i+row)%3+1]
            k:box(x,y,0.013,0.155,0.267,0.11,0xe3dbc3)
            Paint.face(k,x,y,0.07,0.155,0.267,b.color)
            Paint.face(k,x,y+0.043,0.073,0.085,0.085,b.ink,45)
            Paint.face(k,x,y-0.036,0.073,0.115,0.014,b.ink)
        end
        k:box(0,y-0.078,0.117,1.01,0.026,0.026,brass)
    end
end

return function(site)
    local function install(x,z,yaw,ads)
        site.part(column,x,z,yaw,ads)
        site.solid(x,z,1.59,1.59,2.98)
        for i=0,5 do
            local angle=yaw+i*60
            local a,b=math.rad(angle),ads[i%3+1]
            local name,trade=b.name:match("^(%S+) (.+)$")
            for j,line in ipairs({name,trade}) do
                site.sign(line,x+0.692*math.sin(a),2.51-j*0.18,z+0.692*math.cos(a),angle,
                    math.min(0.152,0.97/#line),b.ink,b.font)
            end
        end
    end
    install(88.65,38.2,-12,arts)
    install(90.4,30.5,-25,harbor)
    site.part(rack,91.65,31.72,0)
    site.solid(91.65,31.72,1.03,0.6,1.67)
end
