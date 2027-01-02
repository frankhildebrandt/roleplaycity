local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Lost = require("games.linden.scenery.traces.models.lost")
local Lastcall = require("games.linden.scenery.traces.models.lastcall")
local Balcony = require("games.linden.scenery.traces.models.balcony")
local gold,silver,dark,bone = 0xd8ab4e,0xc9d1d5,0x1d1c1d,0xf2e6c9
local Goods = {}

-- Every pledge carries its paper ticket on a short string.
function Goods.ticket(k,x,y,z,turn)
    k:rod(x,y+0.09,z,x,y+0.03,z,0.002,bone,3)
    Paint.face(k,x,y,z,0.055,0.085,bone,turn)
    Paint.face(k,x,y+0.012,z+0.001,0.035,0.008,0x7a2b22,turn)
end

-- An acoustic guitar hangs from its head. Y is the height of the sound hole.
function Goods.guitar(k,x,y,wood)
    k:rod(x,y-0.17,0.03,x,y-0.17,0.11,0.19,dark,20)
    k:rod(x,y+0.05,0.03,x,y+0.05,0.11,0.145,dark,18)
    k:rod(x,y-0.17,0.11,x,y-0.17,0.113,0.18,wood,20)
    k:rod(x,y+0.05,0.11,x,y+0.05,0.113,0.135,wood,18)
    k:rod(x,y,0.11,x,y,0.115,0.048,dark,14)
    k:box(x,y-0.21,0.118,0.15,0.025,0.012,dark)
    k:box(x,y+0.36,0.11,0.055,0.66,0.025,M.planks+0x3c2a20)
    k:box(x,y+0.76,0.1,0.075,0.15,0.02,dark)
    for i=-1,1 do k:rod(x+i*0.014,y-0.21,0.126,x+i*0.01,y+0.72,0.126,0.0018,silver,3) end
    k:box(x,y+0.705,0.05,0.12,0.03,0.1,gold)
end

local function watch(k,x,z,metal)
    k:box(x,0.02,z,0.075,0.04,0.09,0x50272b)
    k:box(x,0.045,z,0.02,0.012,0.13,dark)
    k:post(x,0.05,z,0.026,0.012,metal,nil,14)
    k:post(x,0.063,z,0.021,0.001,bone,nil,14)
end

local function ringTray(k,x,z)
    k:box(x,0.014,z,0.34,0.028,0.24,0x50272b)
    for i=0,11 do
        k:loop(x-0.125+i%4*0.083,0.045,z-0.075+math.floor(i/4)*0.075,0.011,0.011,0.003,i%3==0 and silver or gold,true,9)
    end
end

local function chain(k,x,z,metal)
    k:box(x,0.01,z,0.16,0.02,0.22,dark)
    k:loop(x,0.024,z-0.02,0.05,0.075,0.003,metal,false,16)
    k:post(x,0.02,z+0.065,0.016,0.006,metal,nil,10)
end

-- Jewellery, watches and small machines lie in two rows. Y starts at the cloth.
function Goods.valuables(k)
    for i=0,6 do watch(k,-1.5+i*0.13,0.24,i%3==0 and gold or silver) end
    for i=0,1 do ringTray(k,-0.35+i*0.4,0.2) end
    for i=0,3 do chain(k,0.5+i*0.2,0.2,i%2==0 and gold or silver) end
    Lost.fotoapparat(k:at(-1.3,0,-0.13,18))
    Balcony.fernglas(k:at(-0.85,0,-0.12,-12))
    Lastcall.mundharmonika(k:at(-0.4,0,-0.12,8))
    Lastcall.sturmfeuerzeug(k:at(-0.1,0,-0.1,-20))
    Lost.kopfhoerer(k:at(0.35,0,-0.12,10))
    for i=0,4 do Paint.sheet(k,-1.3+i*0.62,0.004,0.37,0.07,0.045,bone,i*9-14) end
end

local wraps = {0xa57f56,0x8a6a48,0x4b5d57,0xb9a684,0x6e4038}

-- Wrapped pledges wait on three boards until their owners return. Local X runs along the wall.
function Goods.store(k,length)
    for s=-1,1,2 do k:box(s*(length/2-0.02),1.1,0.16,0.04,2.2,0.32,M.iron+0x33383b) end
    for row=0,2 do
        local y,x = 0.35+row*0.68,0.1-length/2
        k:box(0,y-0.015,0.16,length-0.08,0.03,0.32,M.planks+0x6b4a35)
        for i=0,20 do
            local w,h = 0.2+(i*5+row*3)%4*0.07,0.16+(i*3+row)%5*0.07
            if x+w>length/2-0.08 then break end
            if (i+row*2)%6~=4 then
                k:box(x+w/2,y+h/2,0.15,w,h,0.22,wraps[(i+row*2)%#wraps+1],(i*7+row)%5-2)
                k:box(x+w/2,y+h/2,0.15,0.014,h+0.006,0.235,bone)
                Goods.ticket(k,x+w/2+0.05,y+h-0.11,0.272,i%3*5-5)
            end
            x = x+w+0.04
        end
    end
end

return Goods
