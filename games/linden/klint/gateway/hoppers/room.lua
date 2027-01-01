local M = require("games.linden.scenery.materials")
local Room = {}
local cream,red,wood = 0xf0e6d2,M.lacquer+0xb92d28,M.planks+0xa9764a
local steel = M.lacquer+0xa9b0b2
local booths = {-1.75,-4.55,-7.35}
local tables = {{-5.4,-2.3},{5.4,-2.3},{-5.4,-5.4},{5.4,-5.4}}

-- Two doors in the rear partition lead to the kitchen and the washroom. Between them the counter stays open.
local function partition(b)
    local h = 3.44
    local function across(x1,x2,z,low)
        b:wall((x1+x2)/2,(low+h)/2,z,x2-x1,h-low,0.16,low>0 and red or cream)
    end
    across(-10.9,-7.7,-9,0)
    across(-7.7,-6.3,-9,2.5)
    across(-6.3,-4.6,-9,0)
    across(4.6,6.2,-9,0)
    across(6.2,7.6,-9,2.5)
    across(7.6,10.9,-9,0)
    b:door(2,-7,-9,1.4,0,"oak")
    b:door(3,6.9,-9,1.4,0,"privacy")
    b:wall(4.68,h/2,-12.45,0.16,h,6.74,cream)
    b:wall(7.8,h/2,-14.25,6.2,h,3.3,cream)
    b:sign("WC",6.9,2.68,-8.9,0.2,0,0xfff2d8)
end

local function washroom(b)
    b:prop("polizei_wc",9.9,-11.3,-90)
    b:prop("polizei_papierhalter",10.78,-10.6,-90,0.67)
    b:prop("polizei_waschbecken",6.6,-12.28,0)
    b:prop("polizei_spiegel",6.6,-12.58,0,1.18)
    b:prop("krankenhaus_spender",7.35,-12.58,0,1.31)
    b:prop("autohaus_treteimer",5.6,-12.2)
    b:light(7.8,2.9,-10.8,4.4,0xfff0d7,1)
end

local function seating(b)
    for s=-1,1,2 do
        for _,z in ipairs(booths) do
            b:prop("restaurant_tisch",s*9.5,z)
            for t=-1,1,2 do b:prop("restaurant_bank",s*9.5,z+t,t>0 and 180 or 0) end
        end
    end
    for _,t in ipairs(tables) do
        b:prop("bistrotisch",t[1],t[2])
        for s=-1,1,2 do b:prop("restaurant_stuhl",t[1],t[2]+s*0.99,s>0 and 180 or 0) end
    end
end

local function counter(b)
    b:solid(0,0.54,-9,9.2,1.08,0.9)
    b:prop("klint_kasse",-1.5,-9.05,0,1.1)
    b:prop("klint_kasse",1.5,-9.05,0,1.1)
    for s=-1,1,2 do
        b:prop("mode_salon_kartenleser",s*1.5+0.48,-8.82,0,1.1)
        b:solid(s*3.9,0.95,-6.9,0.62,1.9,0.34)
        b:solid(s*10.5,0.6,-0.5,0.5,1.2,0.5)
    end
end

function Room.fit(b)
    partition(b)
    washroom(b)
    seating(b)
    counter(b)
    for _,x in ipairs({-7.4,0,7.4}) do
        for _,z in ipairs({-2.6,-6.3}) do b:light(x,3,z,6.4,0xffdfb0,1.05) end
    end
    b:light(-7.6,2.9,-12.4,6,0xfff3dc,1)
    b:light(0,2.9,-13.4,6.5,0xfff3dc,1.15)
end

-- Five lit boards above the tills. Each one shows a dish instead of describing it.
local function menu(k,meal)
    for i=-2,2 do
        local f = k:at(i*1.72,2.86,-9.02)
        f:bevel(0,0,0,1.64,0.86,0.1,0x23201f,0.03)
        f:box(0,0,0.053,1.54,0.76,0.006,0x3f000000+(i%2==0 and 0x8f2320 or 0xd99327))
        local dish = i%2==0 and "burger" or i>0 and "cup" or "fries"
        for s=-1,1,2 do meal.large(f:at(s*0.36,-0.2,0.14),dish) end
    end
end

local function kiosk(k)
    k:bevel(0,0.95,0,0.62,1.9,0.14,0x23201f,0.04)
    k:bevel(0,0.03,0,0.7,0.06,0.42,steel,0.03)
    k:box(0,1.25,0.073,0.52,0.96,0.006,0x3ff3e2c0)
    k:box(0,1.6,0.078,0.46,0.18,0.004,0x3fc4302b)
    for i=0,5 do k:box((i%2-0.5)*0.23,1.38-math.floor(i/2)*0.19,0.078,0.2,0.15,0.004,0x3f000000+(i%3==0 and 0xf1b441 or 0xffffff)) end
end

local function bin(k)
    k:bevel(0,0.6,0,0.5,1.2,0.5,red,0.05)
    k:box(0,0.94,0.252,0.34,0.2,0.006,0x201c1b)
end

local function pendant(k)
    k:rod(0,1,0,0,1.5,0,0.008,0x2a2624,5)
    k:post(0,0.76,0,0.21,0.24,M.lacquer+0xe9a931,0.05,16)
    k:post(0,0.765,0,0.17,0.012,0x01ffe6ad,nil,14)
end

function Room.draw(k,meal)
    for i=-10,10 do
        for j=0,8 do
            if (i+j)%2==0 then k:box(i*1.03,0.003,-0.5-j*1.0,1.03,0.006,1,0xc9bda6) end
        end
    end
    k:bevel(0,0.5,-9,9.2,1,0.84,red,0.05)
    k:bevel(0,1.07,-8.98,9.4,0.06,0.98,M.lacquer+0xf3ead9,0.03)
    for i=-22,22 do k:box(i*0.2,0.5,-8.575,0.05,0.82,0.02,M.lacquer+0x94201d) end
    k:box(0,0.07,-8.56,9.2,0.03,0.02,0x01ffcf6b)
    menu(k,meal)
    for s=-1,1,2 do
        kiosk(k:at(s*3.9,0,-6.9))
        bin(k:at(s*10.5,0,-0.5))
        k:box(s*7.75,1.25,-8.9,6.2,0.06,0.03,red)
        k:box(s*7.75,0.6,-8.905,6.2,1.2,0.02,wood)
        for _,z in ipairs(booths) do pendant(k:at(s*9.5,1.9,z)) end
        k:box(s*3.6,3.43,-4.6,0.14,0.02,7,0x01fff0d4)
    end
    for i,t in ipairs(tables) do
        if i<4 then meal.tray(k:at(t[1]+0.05,0.782,t[2]+0.24,i*9)) end
    end
    meal.tray(k:at(-9.3,0.781,-1.5,4))
    meal.tray(k:at(9.6,0.781,-4.3,-5))
end

return Room
