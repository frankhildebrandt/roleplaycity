local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.klint.expressway.retaining.paint")
local Steel = require("games.linden.klint.expressway.steel")
local tag = require("games.linden.klint.expressway.retaining.tags")
local quad,pick = Paint.quad,Paint.pick
local plinth,guard,black = M.concrete+0x555753,M.concrete+0xb08a35,M.concrete+0x2b2c2b
local scar,ink = M.concrete+0xa9a69b,M.concrete+0x26272a
local flat,skin = 0.53,0.625

-- Slanted bars on the guard paint, scraped by everything that has turned too tightly.
local function bumper(k,roll)
    local d = skin+0.0135
    for i=0,2 do
        local x = -0.5+i*0.36
        k:tri(x,0.36,d, x+0.17,0.36,d, x+0.3,1.15,d,black)
        k:tri(x,0.36,d, x+0.3,1.15,d, x+0.13,1.15,d,black)
    end
    if k.detail>0 then return end
    local y = 0.55+0.3*roll(9)
    k:tri(-0.5,y,d+0.004, 0.5*roll(8),y+0.02,d+0.004, -0.46,y+0.07,d+0.004,scar)
end

local function bearing() return 6.74 end

-- Cracked lift joints, runs from the bearing and the layers that people add below.
local function side(k,roll,tone)
    local d = skin+0.004
    for i=1,4 do quad(k,-flat,1.41*i-0.012,flat,1.41*i+0.012,d,Paint.seam) end
    local x,fall = -0.3+0.6*roll(1),0.9+2.6*roll(2)
    local color = roll(3)<0.5 and Paint.rust or Paint.chalk
    local w = 0.14+0.2*roll(4)
    Paint.run(k,x,w,0.02,bearing,6.74-fall,d+0.008,tone,color)
    local choice = roll(5)
    if choice<0.3 then
        quad(k,-flat,1.5,flat*(0.4+0.6*roll(6)),2.1+0.6*roll(7),d+0.004,pick(Paint.buffs,roll(6)))
    elseif choice<0.44 then
        tag(k,-0.46,1.75,0.31,ink,roll(7),d+0.004)
    end
end

-- The gutter of the deck empties beside the crosshead and falls down the sheltered face.
local function downpipe(k,color)
    local sides = k.detail==0 and 6 or 4
    k:rod(0,8.44,1.34, 0,7.15,1.34, 0.1,color,sides)
    k:rod(0,7.2,1.34, 0,6.5,0.71, 0.1,color,sides)
    k:rod(0,6.56,0.71, 0,0.42,0.71, 0.1,color,sides)
    k:rod(0,0.47,0.71, 0,0.24,0.84, 0.1,color,sides)
    if k.detail>0 then return end
    for y=1.5,5.7,1.4 do k:box(0,y,0.7,0.27,0.07,0.22,Steel.rust) end
end

-- X and Z are the place in town, so that every support ages in its own way.
-- The one beside the planted joint keeps its bare foot.
return function(k,x,z,bare)
    local function roll(key) return Paint.chance(x,z,key) end
    local tone = pick(Paint.pours,roll(1))
    local painted = not bare and roll(2)<0.45
    k:bevel(0,3.54,0,1.25,7.57,1.25,tone,0.094)
    if k.detail==3 then return end
    local coat = Steel.at(x,z)
    k:bevel(0,0.62,0,1.269,1.34,1.269,painted and guard or plinth,0.095)
    k:bevel(0,6.87,0,1.62,0.24,1.62,plinth,0.078)
    k:bevel(0,7.0475,0,1.88,0.115,1.98,coat.plate,0.041)
    if k.detail>1 then return end
    if roll(3)<0.6 then downpipe(k:at(0,0,0,roll(4)<0.5 and 90 or -90),coat.lattice) end
    for i=1,4 do
        local front = k:at(0,0,0,i*90)
        local function own(key) return roll(10*i+key) end
        if painted then bumper(front,own) end
        if k.detail==0 then side(front,own,tone) end
    end
end
