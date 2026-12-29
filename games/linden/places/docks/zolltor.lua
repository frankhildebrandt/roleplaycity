local C = require("games.linden.scenery.traces.palette")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Cargo = require("games.linden.scenery.traces.models.cargo")
local Coffee = require("games.linden.scenery.traces.models.coffee")
local Lost = require("games.linden.scenery.traces.models.lost")
local Containers = require("games.linden.places.docks.containers")
local Customs = {distance = 16}
local green, orange, steel = M.iron+0x28615e, 0xe7a129, M.iron+0x33474b
local gate = 9.6

function Customs.build(site)
    for side = -1, 1, 2 do
        site:box(side*8.92,3.04,-4, 0.16,6.08,13.68,green)
        for _, z in ipairs({3,-11}) do
            site:box(side*6,3.04,z, 6,6.08,0.32,green)
        end
        site:box(0,5.51,side*7-4, 6,1.14,0.32,C.tin)
        site:box(side*3.42,2.86,gate, 0.42,5.72,0.56,steel)
        site:box(side*3.42,0.21,10, 0.76,0.42,5.8,C.stone,2)
        site:light(side*4.1,4.35,-3, 10.1,0xffe6bf,1.48)
    end
    site:box(0,6.15,-4, 18.52,0.22,14.7,steel)
    site:box(0,5.63,gate, 8.82,1.26,0.68,green)
    site:box(-6.07,1.44,6.56, 4.1,2.88,0.16,green)
    site:box(-6.07,1.44,10.76, 4.1,2.88,0.16)
    site:box(-4.1,1.44,8.66, 0.16,2.88,4.04)
    site:box(-8.04,1.44,7.63, 0.16,2.88,1.98,green)
    site:box(-6.07,2.97,8.66, 4.78,0.2,4.96,orange)
    site:bench(-6.06,0,7.07)
    site:box(-5.96,0.55,10.19, 3.48,1.1,0.7,C.wood,1)
    site:box(-5.96,0.48,-3.18, 3.52,0.96,1.23)
    site:bench(-5.96,0,-5.22)
    site:box(-6.12,0.57,-8.4, 1.16,1.14,1.26)
    site:label("ZOLLTOR BERNSTEIN",0,5.65,gate+0.38, 0.68,C.cream)
    site:label("UNTERSUCHUNG",0,5.52,3.216, 0.53,C.coal)
    site:label("PROBEN   03",-6.12,2.96,-10.727, 0.395,C.cream)
    site:label("FRACHT   08",5.8,3.62,-10.727, 0.395,C.cream)
    site:label("PAPIERE",-6.08,2.54,10.93, 0.373,C.cream)
    site:label("AUSFAHRT",13.89,4.52,13.21, 0.44,C.cream,180)
    site:box(16.03,2.44,13.34, 0.18,4.88,0.18,steel,2)
    site:box(13.89,4.52,13.34, 4.22,0.66,0.16,green,2)
    site:light(0,4.87,gate+0.2, 9.2,0xffc06a,1.5,true)
    site:light(-6,2.48,8.61, 4.7,0xffd798,1.15)
    Containers.build(site)
end

-- Three north lights break up the roofline without sealing either end of the lane.
local function roof(k)
    for i = -1, 1 do
        local x = i*6
        k:box(x+2.9,7.04,-4, 0.16,1.62,14.27,M.glass+0x8db3aa)
        for s = -1, 1, 2 do
            local z = s*7.136-4
            k:tri(x-s*3,6.22,z, x+s*3,6.22,z, x+3,7.88,z,green)
        end
        k:tri(x-3.1,6.27,3.32, x+3.1,7.94,3.32, x+3.1,7.94,-11.32,steel)
        k:tri(x-3.1,6.27,3.32, x+3.1,7.94,-11.32, x-3.1,6.27,-11.32,steel)
        if k.detail < 2 then
            k:rod(x-3.07,6.275,3.27, x+3.03,7.93,3.27, 0.098,orange)
            for j = -2, 2 do k:box(x+2.985,7.02,-4+3.33*j, 0.087,1.55,0.105,steel) end
        end
    end
end

local function lane(k)
    Paint.sheet(k,0,0.021,-2, 37,42,M.asphalt+0x777e79)
    for side = -1, 1, 2 do
        Paint.sheet(k,side*2.35,0.037,1.25, 0.134,27.5,C.cream)
        Paint.sheet(k,13.42+side*2.35,0.037,0.7, 0.116,26.4,orange)
        local curve, radius = {}, 6.71+side*2.35
        for i = 0, 16 do
            local angle = i*math.pi/16
            curve[2*i+1], curve[2*i+2] = 6.71-radius*math.cos(angle), -12.5-radius*math.sin(angle)
        end
        Paint.stroke(k,0.037,0.134,orange,curve)
        k:box(side*3.42,3.14,gate+0.321, 0.23,2.96,0.136,orange)
        k:box(side*5.96,1,3.16, 5.94,1.91,0.086,C.stone)
        k:box(side*6,4.84,3.19, 6,1.55,0.096,M.glass+0x729693)
        k:box(side*4.1,5.2,-3, 0.31,0.086,9.81,0x18fff1d2)
        k:rod(side*4.1,5.23,-3, side*4.1,6.06,-3, 0.041,C.coal)
        if k.detail == 0 then
            for j = 0, 8 do k:box(side*(3.25+j*0.68),4.84,3.256, 0.062,1.59,0.047,steel) end
            for j = 0, 5 do Paint.face(k,side*3.42,0.72+j*0.263,gate+0.315, 0.41,0.124,C.yellow,-28) end
        end
    end
    Paint.sheet(k,0,0.036,12.58, 4.56,0.36,C.cream)
    Paint.stroke(k,0.039,0.23,C.cream,{6.33,-18.34, 7.16,-19.21, 6.33,-20.08})
    Paint.sheet(k,0,0.034,7.85, 4.17,7.3,steel)
    for i = 0, 1 do
        local a = k:at(i*13.42,0,13.85-4.1*i,180*i)
        Paint.stroke(a,0.041,0.23,C.cream,{-0.83,0.42, 0,-0.28, 0.83,0.42})
    end
    k:box(0,6.29,gate, 8.93,0.146,0.92,orange)
    k:box(0,4.91,gate+0.11, 2.16,0.105,0.28,0x18ffd891)
    k:box(2.94,4.54,gate+0.16, 0.59,0.94,0.41,C.coal)
    for i = 0, 1 do
        local y = 4.34+0.4*i
        k:rod(2.94,y,gate+0.37, 2.94,y,gate+0.43, 0.156,i == 0 and 0x1870ff9a or 0x733931,8)
    end
    for i = 0, 8 do
        k:rod(3.42,0.6+i*0.45,8.68, 3.42,1.05+i*0.45,8.68, 0.106,i%2 == 0 and C.red or C.cream)
    end
end

local function hall(k)
    k:box(-6.12,2.96,-10.81, 3.86,0.76,0.089,steel)
    k:box(5.8,3.62,-10.81, 3.86,0.76,0.089,steel)
    for s = -1, 1, 2 do
        Paint.sheet(k,s*5.96,0.044,-1.7, 5.23,0.093,orange)
        Paint.sheet(k,s*3.39,0.044,-6.02, 0.091,8.64,orange)
        if k.detail == 0 then
            for i = -1, 1 do
                k:box(8.76*s,3,-4+i*5.14, 0.212,6,0.24,steel)
                k:rod(8.76*s,4.05,-4+i*5.14, 6.96*s,6,-4+i*5.14, 0.123,steel)
                k:box(8.726*s,0.74,-4+i*5.14, 0.242,1.48,0.283,orange)
            end
        end
    end
end

local function booth(k)
    for _, face in ipairs({k:at(-6.07,0,10.76), k:at(-4.1,0,8.66,90)}) do
        face:box(0,0.52,0, 4.04,1.04,0.16,green)
        face:box(0,2.56,0, 4.04,0.66,0.16,green)
        for j = -1, 1 do face:box(j*1.94,1.63,0, 0.1,1.23,0.14,steel) end
        face:box(0,1.043,0.12, 4.07,0.075,0.386,C.tin)
    end
    k:box(-6,2.84,8.61, 1.83,0.06,0.2,0x18ffecbb)
    k:box(-5.96,0.92,-3.18, 3.52,0.118,1.23,C.pine)
    for side = -1, 1, 2 do k:box(-5.96+side*1.52,0.46,-3.18, 0.135,0.91,1.09,steel) end
    if k.detail > 0 then return k:box(-6.12,0.57,-8.4, 1.16,1.14,1.26,C.wood) end
    Cargo.holzpalette(k:at(-6.12,0.026,-8.4))
    for j = -1, 1, 2 do Cargo.frachtplombe(k:at(-6.12,0.18,-8.4+j*0.31)) end
    Cargo.umreifung(k:at(-6.12,0.75,-8.4))
    Cargo.frachtplombe(k:at(-7.13,0.98,-3.18))
    Cargo.spannband(k:at(-6,0.984,-3.16,12))
    Lost.briefmappe(k:at(-5.03,0.98,-3.38,-15))
    Lost.schluesselbund(k:at(-4.74,0.98,-3.01))
    Coffee.zeitung(k:at(-6.73,1.1,10.16,11))
    Coffee.pappbecher(k:at(-6.36,1.1,10.26))
    k:box(-5.24,1.39,10.18, 0.79,0.54,0.11,C.coal)
    k:box(-5.24,1.4,10.118, 0.72,0.44,0.028,0x1895c9b8)
end

function Customs.draw(k)
    roof(k)
    Containers.draw(k)
    if k.detail > 2 then return end
    lane(k)
    hall(k)
    booth(k)
end

return Customs
