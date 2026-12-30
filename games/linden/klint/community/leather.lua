local M = require("games.linden.scenery.materials")
local Shop = require("games.linden.klint.community.shop")
local Goods = require("games.linden.klint.community.leather_goods")
local Workshop = require("games.linden.klint.community.leather_workshop")
local black,copper,tin = 0x1b1a20,0xc9764a,0xcfd6dd
local shade,gloss,satin,drape = 0x111013,M.lacquer+0x0d0c10,M.lacquer+0x1e1b24,M.wear+0x131216
local neon = 0xff3d68
local Leather = {
    shop=true, curtained=true, dim=0.25, trim=black, floor=gloss,
    skin=M.exterior(M.plaster)+0x474649, stone=M.exterior(M.plaster)+0x2c2b2f,
}
local front,back = -9.6,-12.6

-- Neon tubes follow the side walls, the foot of both curtains and the counter.
local function glow(b)
    local tube = 0x01000000+neon
    for s=-1,1,2 do
        b:box(s*6.7,3.78,-5.7,0.03,0.03,7.6,tube)
        b:box(s*4.12,0.31,-1.48,5,0.026,0.026,tube)
        b:light(s*6.1,3.5,-3.9,5,neon,5)
        b:light(s*6.1,3.5,-7.7,5,neon,5)
        b:light(s*4.12,0.7,-1.3,3,neon,3.6)
    end
    b:box(3.5,0.05,-7.42,2.2,0.026,0.026,tube)
    b:light(3.5,0.25,-7.1,2.2,neon,3.4)
    b:light(0,2.1,0.9-b.depth,3.6,0xffa070,2)
end

-- Four places for figures. A place without a figure shows a corset on a stand.
local places = {
    {x=-3.9, z=-1.02, yaw=-8, base=0.26, figure="koppel"},
    {x=3.9, z=-1.02, yaw=8, base=0.26, figure="regen"},
    {x=-3.2, z=-7.5, yaw=20, base=0, figure="gitter"},
    {x=3.2, z=-3.3, yaw=-20, base=0, figure="schwalbe"},
}
local step = 0.16

local function podium(b,p)
    b:solid(p.x,p.base+step/2,p.z,0.84,step,0.84)
    if p.figure then
        b:prop("thornbuckle_figur_"..p.figure,p.x,p.z,p.yaw+180,p.base+step)
    else
        b:solid(p.x,0.8,p.z,0.4,1.6,0.4)
    end
end

-- Black linings cover the pale shell and the walls of the passage.
local function linings(b)
    for s=-1,1,2 do
        b:box(s*6.82,2,-6.3,0.1,4,12.56,shade)
        b:box(s*4.105,1.99,back+0.12,5.33,3.98,0.06,shade)
        b:box(s*1.5,3.61,2.7-b.depth,0.06,0.74,5.3,shade)
        b:box(s*1.5,2.845,2.7-b.depth,0.02,0.79,1.7,shade)
        for t=-1,1,2 do b:box(s*1.48,1.62,2.7-b.depth+t*1.81,0.06,3.24,1.78,shade) end
    end
    b:box(0,3.975,-b.depth/2,13.7,0.03,b.depth-0.2,shade)
    b:box(0,3.61,back+0.12,3,0.74,0.06,shade)
    b:box(0,2,0.13-b.depth,3.02,4,0.06,shade)
end

-- One cabin per side opens onto the passage before the office and washroom.
local function cabin(b,s)
    local x,u,z = s*3.9,s*5.4,(front+back)/2
    b:wall(u,1.51,front,3,3.02,0.14,shade)
    for t=-1,1,2 do b:wall(x,1.51,z+t*1.14,0.14,3.02,0.72,shade) end
    b:wall(x,2.735,z,0.14,0.57,1.56,shade)
    b:door(s<0 and 4 or 5,x,z,1.56,-s*90,"ebony")
    b:prop("mode_haus_spiegel",s*6.71,z,-s*90,0.11)
    b:prop("mode_haus_haken",u,back+0.16,0,1.52)
    b:prop("mode_haus_bank",s*5.8,front-0.42,180)
    b:prop("mode_haus_matte",u,z)
    b:box(u,3.05,z,3.14,0.06,3,black)
    b:box(u,2.99,z,1.7,0.06,0.16,0x01ffe6c8)
    b:light(u,2.63,z,3.4,0xffe6cf,0.94)
end

function Leather.fit(b)
    Shop.front(b,"Thornbuckle",copper,false)
    linings(b)
    glow(b)
    for s=-1,1,2 do
        cabin(b,s)
        b:wall(s*4.1,0.13,-1.02,5.2,0.26,1.5,black)
        b:box(s*4.1,0.272,-1.02,5.24,0.024,1.54,satin)
        b:solid(s*4.12,1.95,-1.63,5.2,3.9,0.16)
    end
    for _,p in ipairs(places) do podium(b,p) end
    b:solid(-6.37,0.45,-4.3,0.8,0.9,2.6)
    b:solid(-5.45,0.3,-4.3,0.36,0.6,0.36)
    b:solid(-3.2,0.82,-4.5,1.14,1.64,0.62)
    b:solid(-6.54,1.1,-7.6,0.48,2.2,2.2)
    b:solid(6.5,1.1,-4.9,0.56,2.2,4.9)
    b:solid(3.2,0.61,-5.5,1.9,1.22,0.8)
    b:solid(3.5,0.51,-7.8,2.3,1.02,0.7)
    b:prop("polizei_schreibtischlampe",-6.5,-3.3,60,0.895)
    b:prop("friseur_kasse",3.1,-7.8,180,1.02)
    b:prop("mode_salon_kartenleser",3.8,-7.62,-9,1.02)
    b:light(-5.2,2.7,-4.4,5.4,0xffdcb8,1.3)
    b:light(4.6,2.7,-4.9,5.4,0xffdcb8,1.3)
    b:light(0,3.2,-6.4,6.4,0xffe2c6,0.7)
end

local function counter(k)
    k:bevel(0,0.49,0,2.3,0.98,0.7,black,0.03)
    k:bevel(0,1,0,2.4,0.04,0.78,M.lacquer+0x8b929a,0.012)
    k:box(0,0.9,0.356,2.26,0.02,0.012,copper)
end

local function stand(k,p,i)
    k:bevel(p.x,p.base+step/2,p.z,0.84,step,0.84,satin,0.02)
    k:box(p.x,p.base+0.02,p.z,0.855,0.02,0.855,copper)
    if not p.figure then Goods.bust(k:at(p.x,step,p.z,p.yaw),0.92,i) end
end

-- Busts, gloves and a mask stand in front of a heavy black curtain.
local function window(k,s)
    k:rod(s*1.5,3.85,-1.63,s*6.74,3.85,-1.63,0.02,copper,8)
    k:box(s*4.14,2.04,-1.705,5.24,3.5,0.02,drape)
    for i=0,47 do k:post(s*(1.56+i*0.11),0.285,-1.63,i%2==0 and 0.075 or 0.06,3.5,drape,nil,8) end
    for i=0,1 do
        local x = s*(2.55+i*3.3)
        k:bevel(x,0.62,-1,0.42,0.68,0.42,gloss,0.02)
        k:box(x,0.95,-1,0.43,0.012,0.43,copper)
        Goods.bust(k:at(x,0.96,-1,s*(i==0 and 8 or -8)),0.12,i*2+(s>0 and 2 or 1))
    end
    for i=0,1 do
        local x = s*(3.4+i*1.6)
        k:bevel(x,0.41,-0.72,0.36,0.26,0.36,satin,0.02)
        if i==0 then
            for t=-1,1,2 do Goods.glove(k:at(x+t*0.08,0.54,-0.72),Goods.cloth(2)) end
        else
            Goods.mask(k:at(x,0.54,-0.72),Goods.cloth(2),copper)
        end
    end
end

-- Satin lozenges in a black gloss floor. The panels on the walls repeat the same two blacks.
local function finish(k)
    for i=-7,6 do
        for j=0,10 do k:box((i+0.5)*0.93,0.003,-2.35-j*0.93,0.62,0.006,0.62,satin,45) end
    end
    for s=-1,1,2 do
        for i=0,5 do
            local z = -2.55-i*1.24
            k:at(s*6.77,0,z,-s*90):bevel(0,2.05,0,1.16,3.3,0.05,satin,0.02)
        end
        k:box(s*6.75,0.2,front/2,0.03,0.02,-front,copper)
    end
end

function Leather.draw(k)
    Goods.signet(k,-2.75,3.54,0.3,0.7)
    Goods.neon(k,0,2.1,0.2-18,1.6)
    finish(k)
    for i,p in ipairs(places) do stand(k,p,i) end
    for s=-1,1,2 do
        window(k,s)
        Shop.pendant(k,s*3.2,-5,2.9,black)
    end
    Workshop.bench(k:at(-6.77,0,-4.3,90))
    Workshop.stool(k:at(-5.45,0,-4.3))
    Workshop.frame(k:at(-3.2,0,-4.5,24))
    Goods.shelves(k:at(-6.77,0,-7.6,90),2.2)
    Goods.straps(k:at(-5.4,0,front+0.07),2.7)
    for i=0,1 do Goods.rack(k:at(6.77,0,-3.65-i*2.5,-90),2.3,i*3) end
    Goods.vitrine(k:at(3.2,0,-5.5))
    counter(k:at(3.5,0,-7.8))
    Goods.shelves(k:at(5.4,0,front+0.07),2.2)
end

return Leather
