local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local Spills = require("games.linden.scenery.traces.models.spills")
local Quay = require("games.linden.scenery.coast.quay")
local Refinery = require("games.linden.klint.freight.refinery")
local shed = require("games.linden.klint.airport.airfield.loading")
local truck = require("games.linden.klint.airport.airfield.fleet")
local pallets = require("games.linden.klint.airport.airfield.pallets")
local concrete = M.palette(M.concrete,{0x63615c,0x6a6862,0x74726a,0x636461})
local crates = M.palette(M.iron,{0x683c31,0x3f5154,0x844332,0x6b7064,0x454947})
local iron, rust, ochre = M.iron+0x353c3d,M.iron+0x873930,M.iron+0xb38336
local white, yellow = M.chalk+0xbeb9ac,M.chalk+0xd09d38

local function slab(k,w,d,i)
    Paint.sheet(k,0,0.021,0,w,d,concrete[1+i%4])
    if k.detail > 1 then return end
    for j=-3,2 do
        Paint.sheet(k,j*w/6+0.021,0.024,0,0.04,d,0x474440)
        Paint.sheet(k,0,0.025,j*d/6+0.021,w,0.04,0x474440)
    end
    if k.detail == 0 then
        Repairs.nahtverguss(k:at(6,0.024,d/6))
        Repairs.teerflicken(k:at(-9,0.025,6+i%4,i*32))
        Spills.oelhaut(k:at(9-i%7,0.026,10,i*17))
        Spills.reifenbogen(k:at(7-i%11,0.025,-8,i*41))
    end
end

local function lane(k)
    Paint.sheet(k,0,0.041,0,41,9,M.asphalt+0x434342)
    if k.detail == 3 then return end
    for i=-2,2 do Paint.sheet(k,i*8.2,0.049,0,3.8,0.14,white) end
    for s=-1,1,2 do
        Paint.sheet(k,0,0.049,s*4.14,41,0.14,white)
        if k.detail < 2 then
            local mark = k:at(5*s,0,2.1*s,s==1 and 0 or 180)
            Paint.sheet(mark,0,0.049,0,3.4,0.19,white)
            Paint.stroke(mark,0.05,0.21,white,{0.57,-0.65,1.81,0,0.57,0.65})
        end
    end
end

local function stack(k,i,high)
    local color = crates[i%#crates+1]
    if k.detail > 1 then
        local h = high and 5.2 or 2.6
        k:box(0,h/2,0,6.1,h,2.46,color)
        return
    end
    k.iron,k.cream = iron,0xb7b1a3
    Quay.container(k,{color=color,top=high and crates[(i+2)%#crates+1]})
    for s=-1,1,2 do Paint.sheet(k,s*3.23,0.037,0,0.13,2.75,yellow) end
end

-- Keep the pipe racks and round tank foundations in the same collision cells as their meshes.
local function tanks(site,x,z)
    local cell = {solids={}}
    Refinery.populate(cell,x,z,12)
    site.part(Refinery.draw,x,z,0,12)
    for _,b in ipairs(cell.solids) do
        local angle = b.cos and math.deg(math.atan2(b.sin,b.cos))
        site.solid(b.x,b.z,b.w,b.d,b.h,b.y,angle)
    end
end

local function yardLight(k)
    k:post(0,0,0,0.46,0.93,M.concrete+0x747069)
    k:post(0,0.9,0,0.18,10.4,iron,0.088)
    k:box(0,11.3,0,2.4,0.16,0.2,iron)
    for s=-1,1,2 do
        k:box(s*0.72,11.22,0,0.94,0.57,0.68,iron)
        k:box(s*0.72,11.09,-0.36,0.82,0.28,0.06,0x18ffdb9a)
    end
end

local function pumps(k)
    k:box(0,5.97,0,21,0.58,15,iron)
    k:box(0,6.19,0,21.13,0.19,15.11,ochre)
    k:box(0,0.15,0,1.98,0.31,13,M.concrete+0x827d70)
    for s=-1,1,2 do
        k:box(0,3,s*4.93,0.48,5.9,0.48,iron)
        k:box(0,1.54,s*2.7,1.21,2.5,2.11,M.iron+0x77786e)
        k:box(0,0.82,s*4.93,0.54,1.62,0.54,ochre)
        k:box(5*s,5.64,0,0.29,0.12,8.35,0x18ffdfb6)
        for t=-1,1,2 do
            Paint.sheet(k,s*4.8+t*1.95,0.038,0,0.14,20,yellow)
            if k.detail<2 then
                k:box(t*0.61,1.91,s*2.7,0.088,0.54,1.44,iron)
                k:cord(0.062,0x242526,{0.7*t,2.4,s*2, 0.8*t,0.6,s*2.3, 0.8*t,0.5,s*3.4, 0.68*t,1.86,s*3.6})
            end
        end
    end
end

return function(site)
    for i=0,5 do
        local x=-333.5+i*41
        for j=0,2 do site.pavement(slab,x,13077.5+35*j,0,41,35,i+j*3) end
        site.pavement(lane,x,13134,0)
    end
    tanks(site,-332,13083)
    site.part(pumps,-332,13112,0)
    site.solid(-332,13112,1.72,12.86,5.82)
    site.solid(-332,13112,21,15,0.58,5.68)
    site.light(-332,5.49,13112,17,0xffdbac,1.32)
    truck(site,-327.2,13112,0,"fuel")
    shed(site,-269,13082,8,32,12,M.exterior(M.brick)+0x714734,ochre,1.12)
    shed(site,-199,13084,7,32,14,M.salt+0x596566,rust,1.12)
    shed(site,-137,13079,5,24,9,M.iron+0x62625c,ochre,0)
    truck(site,-289,13105.42,0,"cold")
    truck(site,-265,13105.42,0,"cargo")
    truck(site,-215,13107.42,0,"cold")
    truck(site,-191,13107.42,0,"cargo")
    truck(site,-137,13112,-28,"cargo")
    for _,x in ipairs({-318,-272,-216,-166}) do
        for i=0,4 do
            local u,z = x+i*6.66,13153+(x%3)*1.21
            local high = (x+i)%3~=0
            site.part(stack,u,z,0,i+x,high)
            site.solid(u,z,6.1,2.46,high and 5.2 or 2.6)
        end
    end
    for i,x in ipairs({-290,-262,-208,-174,-140}) do
        pallets(site,x,13120,0,i)
        pallets(site,x+5,13124,180,i+1)
    end
    for _,x in ipairs({-307,-233,-156}) do
        truck(site,x,13119,94,x==-307 and "fuel" or "cold")
    end
    for _,x in ipairs({-330,-257,-184,-116}) do
        site.part(yardLight,x,13148,0)
        site.solid(x,13148,0.88,0.88,11.5)
        site.light(x,10.8,13144,24,0xffd5a1,1.52)
    end

    for i=0,1 do site.pavement(slab,171.75+i*33.5,13082,0,33.5,44,i) end
    shed(site,187,13075,5,20,9,M.exterior(M.brick)+0x663b2f,rust,0)
    truck(site,179,13094,0,"fire")
    truck(site,195,13092,0,"fire")
end
