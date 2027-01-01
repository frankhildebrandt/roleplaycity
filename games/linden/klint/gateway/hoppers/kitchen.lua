local M = require("games.linden.scenery.materials")
local Kitchen = {}
local steel,dark,tile = M.lacquer+0xa9b0b2,0x2b3032,0xe9e4d6
local line = -15.35

-- The cold and the wet side stand left, the hot side stands behind the tills.
function Kitchen.fit(b)
    b:prop("restaurant_kuehlschrank",-9.9,line,0)
    b:prop("restaurant_kuehlschrank",-8.6,line,0)
    b:prop("restaurant_spuele",-7.1,line,0)
    b:prop("restaurant_spuelmaschine",-5.85,line,0)
    b:prop("restaurant_arbeitstisch",-4.6,line,0)
    b:prop("restaurant_bord",-5.2,-15.68,0,1.75)
    b:solid(-1.9,0.47,line,3.9,0.94,0.9)
    b:solid(2.2,0.47,line,3.6,0.94,0.9)
    b:solid(-0.2,0.47,-12.2,6.4,0.94,0.9)
    b:prop("restaurant_arbeitstisch",-9.95,-11.6,90)
    b:prop("restaurant_kasten",-9.95,-11.6,90,0.94)
end

local function fryer(k)
    k:bevel(0,0.47,0,0.86,0.94,0.9,steel,0.02)
    k:box(0,0.945,0.05,0.74,0.012,0.62,dark)
    for s=-1,1,2 do
        k:box(s*0.19,0.96,0.05,0.28,0.05,0.5,M.iron+0xb3a77a)
        k:rod(s*0.19,0.99,0.3,s*0.19,1.07,0.56,0.012,dark,6)
        k:ball(s*0.24,0.75,0.452,0.03,0xc0322b)
    end
    k:box(0,0.3,0.455,0.74,0.46,0.01,M.iron+0x8c9496)
end

local function grill(k)
    k:bevel(0,0.47,0,1.9,0.94,0.9,steel,0.02)
    k:box(0,0.95,0.03,1.78,0.03,0.72,dark)
    for i=0,7 do k:post(-0.72+(i%4)*0.42,0.966,-0.14+math.floor(i/4)*0.3,0.058,0.018,0x5a2c1d,nil,12) end
    for i=-1,1 do k:ball(i*0.5,0.72,0.455,0.032,dark) end
end

local function hood(k,w)
    k:bevel(0,2.5,0.1,w,0.5,1.15,steel,0.06,0.05)
    k:box(0,2.235,0.1,w-0.3,0.02,0.16,0x01fff3dc)
    k:box(0,3.12,-0.15,0.7,0.76,0.5,steel)
end

-- Boxes and wrapped burgers wait in the chute between kitchen and counter.
local function pass(k,meal)
    k:bevel(0,0.47,0,6.4,0.9,0.9,steel,0.02)
    k:bevel(0,0.95,0,6.5,0.05,1,steel,0.015)
    k:bevel(0,1.5,-0.1,4.4,0.05,0.5,steel,0.015)
    for s=-1,1,2 do k:rod(s*2.1,0.97,-0.1,s*2.1,1.5,-0.1,0.02,steel,8) end
    k:box(0,1.47,0.1,4.2,0.02,0.05,0x01ffb066)
    for i=-4,4 do
        if i%2==0 then meal.burger(k:at(i*0.42,0.976,0.05,i*31)) else meal.fries(k:at(i*0.42,0.976,0.05,8*i)) end
    end
    for i=-3,3 do k:bevel(i*0.5,1.57,-0.1,0.14,0.09,0.14,i%2==0 and 0xc62f2a or 0xfbeed2,0.012) end
end

function Kitchen.draw(k,meal)
    k:box(-3.1,1.7,-15.82,15.4,3.4,0.02,tile)
    for i=1,10 do k:box(-3.1,i*0.3,-15.808,15.4,0.012,0.006,0xcbc5b5) end
    grill(k:at(-1.9+0.95,0,line))
    grill(k:at(-1.9-1,0,line))
    hood(k:at(-1.9,0,line),4)
    for i=-1,2 do fryer(k:at(1.75+i*0.9,0,line)) end
    hood(k:at(2.2,0,line),3.6)
    pass(k:at(-0.2,0,-12.2),meal)
end

return Kitchen
