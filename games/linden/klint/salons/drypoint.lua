local M = require("games.linden.scenery.materials")
local C = require("games.linden.klint.salons.cellar")
local Paint = require("games.linden.scenery.traces.paint")
local Flash = require("games.linden.klint.salons.flash")
local Printshop = require("games.linden.klint.salons.printshop")
local Exhibition = require("games.linden.klint.salons.exhibition")
local Ceiling = require("games.linden.klint.ceiling_parts")
local Zones = require("games.linden.klint.room_zones")
local black,oak,brass = 0x26211f,M.planks+0x6d4a33,0xc79a52
local Drypoint = {}
local display,case = {-2.4,-6.1,0.12,3,2.1},{2.45,-4.85,1.9,0.8,0.98}
local zones = {
    ceiling=3.5, wood=oak, panel=M.planks+0x4a3130, iron=M.iron+0x2c3134, ink=brass, shade=0x3b2238,
    pendants={{2,-4.85,2.1},{2.9,-4.85,2.1}}, screens={{1.95,-6.85,2.7,0.14,1}}, islands={display,case},
}

-- The print shop stands at the rear of the gallery. The way from the door to the stairs stays clear.
function Drypoint.build(b,s)
    for _,o in ipairs(Zones.solids(zones)) do b:solid(o[1],0,o[2],o[3],o[5],o[4]) end
    for i=0,3 do b:box(0,3.62,-1.6-i*2.85,14,0.25,0.17,M.iron+0x343034) end
    b:solid(0.95,0,-8.4,1.3,1.3,1.9)
    b:solid(-1.4,0,-11.58,1.88,0.9,0.82)
    b:solid(3,0,-11.6,1.9,0.9,0.74)
    b:solid(1.55,C.base,-4.42,1.7,0.9,0.74)
    for side=-1,1,2 do
        b:box(side*6.985,0.12,-6,0.03,0.22,12,s.paint)
        b:box(side*6.985,3.1,-6,0.03,0.07,12,s.paint)
    end
    b:box(0,0.12,-11.985,14,0.22,0.03,s.paint)
    b:box(0,3.1,-11.985,14,0.07,0.03,s.paint)
    local wood,top = M.planks+s.paint,-0.19
    b:box(0.85,C.base+0.43,-4.016,10.3,0.86,0.032,wood)
    b:box(0.85,C.base+0.87,-4.025,10.3,0.036,0.05,s.ink)
    b:box(0.85,top-0.05,-4.03,10.3,0.1,0.06,s.paint)
    for side=-1,1,2 do b:box(side*5.97,top-0.05,-10,0.06,0.1,12,s.paint) end
    b:box(0,top-0.05,-12.39,12,0.1,0.06,s.paint)
end

-- Prints and machines fill the middle of the gallery. Spotlights point at the walls.
local function exhibition(k)
    Zones.draw(k,zones)
    Paint.sheet(k,display[1],0.016,display[2],2.1,3.9,M.wear+0x2f3b37)
    Paint.sheet(k,case[1],0.016,case[2],2.9,1.9,M.wear+0x46232c)
    Exhibition.wall(k:at(display[1],0.012,display[2],90),display[4],display[5],display[3])
    Exhibition.case(k:at(case[1],0.012,case[2]),case[3],case[4],case[5])
    Ceiling.track(k:at(-0.9,3.3,-6.1,-90),3.4,4,0.2)
    Ceiling.track(k:at(-3.7,3.3,-6.1,90),3.4,4,0.2)
    Ceiling.track(k:at(0.2,3.3,-9.35,180),8.4,7,0.2)
    Ceiling.duct(k:at(5.75,3.2,-6,90),10.6,0.17,0.3)
end

local function upstairs(k)
    exhibition(k)
    Printshop.press(k:at(0.95,0.012,-8.4,180))
    Printshop.planChest(k:at(-1.4,0.012,-11.58))
    Printshop.inkBench(k:at(3,0.012,-11.6))
    Printshop.line(k:at(1.6,3.2,-10.35),8.4,11,function(h,i) Flash.sheet(h,0,0,0.32,0.43,i%3) end)
    local right,left = k:at(6.97,1.72,-7.6,-90),k:at(-6.97,1.72,-8.1,90)
    for i=0,6 do
        local large = i%3==1
        Flash.sheet(right,-3.3+i*1.05,large and 0.05 or i%2*0.16,large and 0.72 or 0.46,large and 0.96 or 0.6,i+3,i%2==0 and black or oak)
        Flash.sheet(left,-2.9+i*0.97,i%2*0.12,0.5,0.66,i+9,i%3==0 and brass or black)
    end
    for i=0,3 do
        local lamp = k:at(6.97,2.62,-5.2-i*1.6,-90)
        lamp:rod(0,0,0,0,0.06,0.22,0.012,brass,6)
        lamp:rod(-0.14,0.04,0.22,0.14,0.04,0.22,0.035,brass,10)
        lamp:box(0,0.008,0.215,0.24,0.01,0.04,0x01ffe3b0)
    end
end

-- Stencils are traced on the glowing table before they go on the skin.
local function lightTable(k)
    for s=-1,1,2 do for t=-1,1,2 do k:box(s*0.77,0.4,t*0.3,0.06,0.8,0.06,M.iron+0x2c3134) end end
    k:box(0,0.82,0,1.7,0.09,0.74,M.iron+0x3b4146)
    k:box(0,0.868,0,1.5,0.008,0.56,0x01dfeeff)
    for i=0,2 do
        local sheet = k:at(-0.46+i*0.44,0.874+i*0.002,0.02,i*11-9)
        sheet:box(0,0,0,0.3,0.002,0.4,0xd8d2dc)
        sheet:loop(0,0.003,0,0.09,0.12,0.005,0x4b3f78,false,12)
        sheet:rod(-0.08,0.003,-0.1,0.08,0.003,0.1,0.005,0x4b3f78,4)
    end
    for i=0,4 do k:rod(0.66,0.872+i%2*0.01,-0.2+i*0.05,0.8,0.872,-0.18+i*0.05,0.006,({0xb23a32,0x25272b,0xd9a441,0x3f6480,0x25272b})[i+1],6) end
    k:post(0.72,0.865,0.2,0.045,0.11,0x4f7352,nil,12)
end

local function cellar(k)
    lightTable(k:at(1.55,0,-4.42,180))
    Flash.wall(k:at(1.1,1.22,-4.005,180),18,2,0)
    Flash.wall(k:at(0,0.5,-12.42),4,3,5)
end

function Drypoint.draw(k)
    upstairs(k)
    cellar(k:at(0,C.base,0))
end

return Drypoint
