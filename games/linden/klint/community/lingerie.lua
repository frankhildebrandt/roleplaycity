local M = require("games.linden.scenery.materials")
local Shop = require("games.linden.klint.community.shop")
local Goods = require("games.linden.klint.community.lingerie_goods")
local plum,blush,brass,cream = 0x3b1f33,0xf0c6b4,0xc3a36a,0xf5eadc
local Lingerie = {shop=true,skin=M.exterior(M.plaster)+0xe9d5cb,trim=plum,floor=M.planks+0xd9b998}
local front,back = -13,-20.6

local function plinth(b,x,z,radius)
    b:solid(x,0.09,z,2*radius,0.18,2*radius)
end

local function figure(b,name,x,z,yaw,lift)
    b:prop("corvane_figur_"..name,x,z,yaw,lift)
end

-- Two cabins per side open onto the lingerie salon.
local function cabins(b,s)
    local x,u,depth = s*7.6,s*9.3,(front-back)/2
    b:wall(u,1.51,front-depth,3.4,3.02,0.12,cream)
    for i=0,1 do
        local z = front-(i+0.5)*depth
        for t=-1,1,2 do b:wall(x,1.51,z+t*1.34,0.14,3.02,1.12,plum) end
        b:wall(x,2.735,z,0.14,0.57,1.56,plum)
        b:door(4+i*2+(s>0 and 1 or 0),x,z,1.56,-s*90,"privacy")
        b:prop("mode_haus_spiegel",s*10.84,z,-s*90,0.11)
        b:prop("mode_haus_haken",u,z-1.6,0,1.52)
        b:prop("mode_haus_bank",s*8.5,z+1.4,180)
        b:prop("mode_haus_matte",u,z)
        b:box(u,2.98,z,1.9,0.06,0.18,0x01fff2dc)
    end
    b:light(u,2.63,front-depth,4.6,0xffefe3,0.94)
end

local function salon(b)
    for s=-1,1,2 do
        b:wall(s*6.6,2,front,8.8,4,0.16,plum)
        b:box(s*2.24,1.55,front,0.12,3.1,0.3,brass)
        cabins(b,s)
        b:prop("eigenheim_leinensofa",s*5.7,-16.8,-s*90)
        b:prop("friseur_couchtisch",s*4.3,-16.8)
        b:prop("krankenhaus_blumen",s*4.3,-16.8,0,0.484)
        plinth(b,s*6.55,-20.02,0.44)
        plinth(b,s*2.7,-16.8,0.44)
        b:light(s*4,3,-16.8,6,0xffdcc8,0.92)
    end
    b:solid(0,3.55,front,4.4,0.9,0.16)
    b:box(0,3.55,front,4.4,0.9,0.16,plum)
    b:sign("Lingerie",0,3.5,front+0.1,0.34,0,blush,true)
    b:box(0,0.012,-16.8,14.9,0.024,7.3,M.wear+0x6d4657)
    figure(b,"korsage",6.55,-20.02,-14,0.18)
    figure(b,"robe",-6.55,-20.02,14,0.18)
    figure(b,"spitze",-2.7,-16.8,12,0.18)
    figure(b,"halter",2.7,-16.8,-12,0.18)
    plinth(b,-6.85,-13.62,0.44)
    figure(b,"kavalier",-6.85,-13.62,140,0.18)
    b:prop("krankenhaus_gruenpflanze",6.95,-13.55)
    for i=-1,1 do b:solid(i*2.8,1.1,0.3-b.depth,2.5,2.2,0.62) end
end

-- Everyday underwear lies on the tables. Nightwear hangs along the right wall.
local function hall(b)
    for s=-1,1,2 do
        b:wall(s*6.05,0.19,-1.13,9.3,0.38,1.5,plum)
        b:box(s*6.05,0.392,-1.13,9.36,0.036,1.56,blush)
        for i=0,2 do b:solid(s*10.6,1.1,-4.1-i*3.1,0.66,2.2,2.5) end
        Goods.stand(b,s*5.2,-5.2)
    end
    Goods.stand(b,-5.2,-9.4)
    figure(b,"alltag",-7.6,-1.12,-8,0.41)
    figure(b,"body",-4.2,-1.12,10,0.41)
    figure(b,"nacht",4.2,-1.12,-10,0.41)
    figure(b,"herren",7.6,-1.12,8,0.41)
    b:solid(5.4,0.52,-9.6,2.7,1.04,0.86)
    b:prop("friseur_kasse",4.9,-9.6,0,1.04)
    b:prop("mode_salon_kartenleser",5.6,-9.36,-9,1.04)
    b:prop("krankenhaus_blumen",6.4,-9.66,0,1.04)
    b:prop("krankenhaus_gruenpflanze",-9.9,-12.2)
    b:prop("krankenhaus_gruenpflanze",9.9,-12.2)
    b:box(0,0.011,-7,3.2,0.022,11,M.wear+0xcfa79c)
end

function Lingerie.fit(b)
    Shop.front(b,"Corvane",blush,true)
    hall(b)
    salon(b)
end

local function arc(k,x,y,z,radius,wire,color)
    local points = {}
    for i=0,12 do
        local a = -i*math.pi/12
        for _,v in ipairs({x+radius*math.cos(a),y+radius*math.sin(a),z}) do points[#points+1] = v end
    end
    k:cord(wire,color,points)
end

-- Three scallops of a lace edge form the signet, each with one pearl.
local function signet(k,x,y,z,size)
    k:box(x,y+0.17*size,z,0.92*size,0.032*size,0.03,brass)
    for i=-1,1 do
        local u = x+i*0.3*size
        arc(k,u,y+0.1*size,z,0.14*size,0.02*size,blush)
        arc(k,u,y+0.1*size,z,0.082*size,0.012*size,brass)
        k:oval(u,y-0.12*size,z,0.03*size,0.03*size,0.03*size,10,cream)
    end
end

local function counter(k)
    k:bevel(0,0.5,0,2.6,1,0.8,plum,0.05)
    k:bevel(0,1.015,0,2.76,0.05,0.92,cream,0.02)
    k:box(0,0.07,0.41,2.5,0.03,0.02,brass)
    signet(k,0,0.58,0.43,1.2)
end

function Lingerie.draw(k)
    signet(k,-4,3.54,0.31,1.3)
    signet(k,0,3.2,-25.86,1.9)
    counter(k:at(5.4,0,-9.6))
    for i=-1,1 do Goods.wall(k:at(i*2.8,0,-25.9),i==0 and "trays" or "gowns",i+4) end
    for i=0,2 do
        local z = -4.1-i*3.1
        Goods.wall(k:at(-10.86,0,z,90),i==1 and "trays" or "briefs",i)
        Goods.wall(k:at(10.86,0,z,-90),i==1 and "trays" or "gowns",i)
    end
    for s=-1,1,2 do
        Goods.table(k:at(s*5.2,0,-5.2),s)
        Shop.pendant(k,s*5.2,-5.2,2.9,brass)
        Goods.rail(k:at(s*4.9,0,-13.3,180),1.9,1.62,"gowns",s+3)
        k:post(s*6.55,0,-20.02,0.44,0.18,cream,0.44,24)
        k:post(s*2.7,0,-16.8,0.44,0.18,cream,0.44,24)
        for i=0,5 do k:post(s*2.36+s*i*0.075,0.03,front+0.16,0.05,3.02,blush,0.04) end
    end
    Goods.table(k:at(-5.2,0,-9.4),3)
    k:post(-6.85,0,-13.62,0.44,0.18,cream,0.44,24)
    for i=0,11 do
        local a = i*math.pi/6
        k:ball(0.72*math.cos(a),2.95,-16.8+0.72*math.sin(a),0.075,0x01ffe9c9)
    end
    k:loop(0,2.95,-16.8,0.72,0.72,0.03,brass,false,20)
    for s=-1,1,2 do k:rod(s*0.72,2.95,-16.8,0,4,-16.8,0.012,brass) end
end

return Lingerie
