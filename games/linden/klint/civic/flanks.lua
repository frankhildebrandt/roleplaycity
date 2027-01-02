local M = require("games.linden.scenery.materials")
local Masonry = require("games.linden.klint.oldtown.masonry")
local Paint = require("games.linden.scenery.traces.paint")
local Sites = require("games.linden.klint.civic.sites")
local Flanks = {proud=0.12}
local glass = {M.glass+0x40525b,M.glass+0x4b5b60,M.glass+0x36474f}
local step,pier,low,high = 3.45,0.62,0.95,3.5

-- A blind window with the measures of those in the front. Files and stairs stand against the wall behind it.
local function window(face,x,y,w,s,tint)
    local middle,h = y+(low+high)/2,high-low
    Paint.face(face,x,middle,0.05,w+0.24,h+0.24,s.trim)
    Paint.face(face,x,middle,0.06,w,h,tint)
    if face.detail>1 then return end
    Paint.face(face,x,middle,0.07,0.074,h,s.trim)
    Paint.face(face,x,y+3.04,0.07,w,0.065,s.trim)
    face:box(x,y+low-0.1,0.13,w+0.5,0.16,0.26,s.ashlar)
    face:box(x,y+high+0.24,0.09,w+0.5,0.26,0.18,s.ashlar)
end

local function side(face,s,length,number)
    local bays = math.floor(length/step)
    local gap = length/bays
    for floor=0,s.top do
        local y,base = floor*Sites.pitch,floor==0 and 0.68 or 0
        Paint.face(face,0,y+(base+Sites.pitch-0.35)/2,0.02,length,Sites.pitch-0.35-base,s.face)
        for i=1,bays do
            local key = i*5+floor*7+number
            local tint = glass[key%#glass+1]
            window(face,(i-(bays+1)/2)*gap,y,gap*0.5,s,key%9==0 and tint-M.glass+M.lit or tint)
        end
    end
    local top = (s.top+1)*Sites.pitch-0.35
    for i=0,bays do
        local x = (i-bays/2)*gap-(i==0 and -1 or i==bays and 1 or 0)*pier/2
        Masonry.pier(face,x,(top+0.68)/2,0,pier,top-0.68,Flanks.proud,s.ashlar)
    end
end

-- Brick fields, stone piers and window bays continue the front of a public building around both corners.
function Flanks.draw(k,s)
    for turn=-90,90,180 do side(k:at(turn/90*s.w/2,0,0,turn),s,s.d,turn+90) end
end

return Flanks
