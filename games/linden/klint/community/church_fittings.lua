local M = require("games.linden.scenery.materials")
local Hall = require("games.linden.klint.community.hall")
local Paint = require("games.linden.scenery.traces.paint")
local oak,walnut,brass = M.planks+0x663827,0x5a3826,0xc59c52
local linen,stone,ruby,bronze = 0xf5ebd7,M.concrete+0xcfc3ad,0x802936,0x8a6a42
local Fittings = {}

-- Oak panels with raised stiles protect the walls behind the pews.
function Fittings.wainscot(b)
    for s=-1,1,2 do
        b:box(s*11.865,0.7,-15.2,0.06,1.4,19.4,oak)
        b:box(s*11.845,1.42,-15.2,0.12,0.06,19.4,walnut)
        b:box(s*11.83,0.1,-15.2,0.05,0.2,19.4,walnut)
        for i=0,16 do b:box(s*11.83,0.78,-5.9-i*1.16,0.03,1.18,0.09,walnut) end
        b:box(s*7.02,0.7,-24.87,9.6,1.4,0.06,oak)
        b:box(s*7.02,1.42,-24.85,9.6,0.06,0.12,walnut)
    end
end

-- A shallow painted niche lifts the cross off the wall.
function Fittings.niche(k)
    k:box(0,2.35,-24.87,4.2,4.7,0.05,M.plaster+0xb98a5a)
    k:rod(0,4.7,-24.895,0,4.7,-24.845,2.1,M.plaster+0xb98a5a,32)
    for s=-1,1,2 do
        k:box(s*2.14,2.35,-24.82,0.2,4.7,0.16,stone)
        k:box(s*2.14,4.68,-24.81,0.3,0.16,0.2,stone)
        k:box(s*2.14,0.12,-24.81,0.3,0.24,0.2,stone)
    end
    Hall.arch(k,0,4.7,-24.82,2.14,2.14,0.1,stone)
end

-- The mensa rests on a panelled front. Local +Z faces the nave.
function Fittings.altar(k)
    k:bevel(0,0.09,0,3.4,0.18,1.26,stone,0.02)
    k:box(0,0.52,0,3.14,0.7,1.02,oak)
    for i=-2,2 do
        if i~=0 then
            k:box(i*0.66,0.5,0.515,0.48,0.56,0.02,walnut)
            k:loop(i*0.66,0.52,0.53,0.14,0.14,0.012,brass,true,16)
            k:box(i*0.66,0.52,0.53,0.016,0.26,0.012,brass)
            k:box(i*0.66,0.52,0.53,0.26,0.016,0.012,brass)
        end
    end
    for s=-1,1,2 do
        for t=-1,1,2 do k:post(s*1.56,0.18,t*0.52,0.065,0.7,walnut,nil,10) end
        k:box(s*1.24,1.061,0,0.04,0.004,1.44,0xe0cfae)
    end
    k:bevel(0,0.93,0,3.46,0.09,1.3,stone,0.02)
    k:box(0,1.0,0,2.6,0.05,1.36,linen)
    for s=-1,1,2 do k:box(0,0.9,s*0.685,2.6,0.2,0.012,linen) end
    for i=0,25 do k:box(-1.25+i*0.1,0.79,0.685,0.05,0.03,0.01,linen) end
end

-- The slanted desk carries an open book. Local +Z faces the pews.
function Fittings.ambo(k)
    k:bevel(0,0.06,0,0.8,0.12,0.7,walnut,0.02)
    k:box(0,0.56,0,0.46,0.9,0.38,oak)
    for s=-1,1,2 do k:box(s*0.25,0.56,0.02,0.05,0.9,0.44,walnut) end
    k:box(0,0.6,0.2,0.08,0.5,0.016,brass)
    k:box(0,0.7,0.2,0.28,0.07,0.016,brass)
    local function slope(y,w,d,color)
        local a,b = -d/2,d/2
        k:tri(-w/2,y-0.1,a,-w/2,y+0.12,b,w/2,y+0.12,b,color)
        k:tri(-w/2,y-0.1,a,w/2,y+0.12,b,w/2,y-0.1,a,color)
    end
    k:box(0,1.06,0.05,0.7,0.1,0.5,walnut)
    slope(1.17,0.82,0.6,oak)
    slope(1.19,0.48,0.34,linen)
    k:box(0,1.16,0.31,0.84,0.3,0.03,walnut)
    k:box(0,1.07,-0.32,0.82,0.05,0.04,walnut)
end

-- Cast reliefs show a figure and the cross at fourteen angles, one for each station.
local function station(k,i)
    k:bevel(0,0,0.03,0.66,0.84,0.06,walnut,0.012)
    k:box(0,0.02,0.062,0.52,0.68,0.01,0xcdbb98)
    k:box(0,-0.25,0.075,0.52,0.14,0.03,bronze)
    local lean = ({0,18,34,24,30,12,48,20,58,8,76,0,-12,86})[i]
    Paint.face(k,0.05,0.02,0.072,0.05,0.5,walnut,lean)
    local a = math.rad(lean)
    Paint.face(k,0.05-0.13*math.sin(a),0.02+0.13*math.cos(a),0.073,0.27,0.05,walnut,lean)
    for n=0,i%3 do
        local x,h = -0.13+n*0.12,0.27-n%2*0.06
        k:post(x,-0.2,0.085,0.052,h,bronze,0.03,8)
        k:oval(x,-0.16+h,0.09,0.033,0.04,0.03,8,bronze)
    end
    k:box(0,-0.37,0.064,0.1,0.05,0.01,brass)
end

function Fittings.stations(k)
    local places = {-8.2,-10.6,-13.1,-14.6,-16.1,-18.6,-21}
    for i,z in ipairs(places) do
        station(k:at(-11.885,2.35,-29.2-z,90),i)
        station(k:at(11.885,2.35,z,-90),i+7)
    end
end

-- Pipes rise towards both sides above the portal. Local +Z faces the nave.
function Fittings.organ(k)
    k:box(0,3.5,0.3,5.3,0.34,0.6,oak)
    k:box(0,3.69,0.32,5.4,0.05,0.66,walnut)
    k:box(0,3.35,0.28,5.1,0.05,0.5,walnut)
    for s=-1,1,2 do
        k:box(s*2.58,5.1,0.24,0.14,2.8,0.48,oak)
        k:box(s*2.58,6.55,0.26,0.24,0.1,0.58,walnut)
        for t=-1,1,2 do k:rod(s*1.9+t*0.2,3.34,0.52,s*1.9+t*0.2,2.96,0.06,0.04,walnut,6) end
    end
    for i=-11,11 do
        local n = math.abs(i)
        local h,r = 1.3+n%6*0.13+n*0.07,0.07+n*0.0028
        k:post(i*0.212,3.7,0.34,r*0.4,0.22,0xb5ae9c,r,10)
        k:post(i*0.212,3.92,0.34,r,h,0xcac5b6,nil,12)
        k:box(i*0.212,4.02,0.34+r,r,0.05,0.008,walnut)
        if n<11 then k:post((i+0.5)*0.212,3.7,0.16,0.045,1.15+(n*5)%4*0.1,0xa39d8d,nil,8) end
    end
    k:box(0,4.55,0.42,5.04,0.05,0.03,brass)
end

-- Hymn books fill two shelves behind the last pew. Some are still on the benches.
function Fittings.hymnals(k)
    for s=-1,1,2 do k:box(s*0.98,0.55,0,0.05,1.1,0.34,oak) end
    for i=0,2 do k:box(0,0.06+i*0.5,0,1.96,0.04,0.34,oak) end
    k:box(0,0.55,-0.16,1.96,1.1,0.02,walnut)
    for row=0,1 do
        for i=0,33 do
            if (i*7+row*5)%17>2 then
                k:box(-0.91+i*0.055,0.2+row*0.5,0.03,0.042,0.2+i%3*0.006,0.15,i%6==1 and 0x2f4a5c or ruby)
            end
        end
    end
    for i=0,3 do k:box(0.55+i%2*0.01,1.095+i*0.036,0,0.15,0.034,0.21,ruby,i*9-12) end
end

function Fittings.leftBooks(k)
    for i=0,17 do
        local side,row = i%2*2-1,1+(i*3)%7
        k:box(side*(2.5+(i*37%53)/10),0.492,-6.7-row*1.65-0.05,0.15,0.034,0.21,i%5==0 and 0x2f4a5c or ruby,i*23%50-25)
    end
end

-- The lights burn on three iron steps below the patron with crook and mitre.
function Fittings.votives(k)
    local iron = M.iron+0x2c2e30
    for s=-1,1,2 do for t=-1,1,2 do k:rod(s*0.68,0,t*0.2,s*0.62,0.72,t*0.16,0.014,iron,6) end end
    for row=0,2 do
        k:box(0,0.72+row*0.1,0.2-row*0.17,1.4,0.02,0.15,iron)
        for i=0,8 do
            if (i*5+row*4)%9<7 then
                local x,z,y = -0.6+i*0.15,0.2-row*0.17,0.73+row*0.1
                k:post(x,y,z,0.032,0.06,0x9c2c2f,0.038,8)
                if (i+row)%3>0 then k:oval(x,y+0.085,z,0.011,0.024,0.011,6,0x01ffcb61) end
            end
        end
    end
    k:box(0,1.42,-0.24,0.56,0.07,0.34,stone)
    k:box(0,1.33,-0.3,0.36,0.14,0.22,stone)
    k:post(0,1.455,-0.24,0.16,0.5,0xd9cdb4,0.12,12)
    k:oval(0,2.16,-0.24,0.15,0.1,0.1,12,ruby)
    k:post(0,1.6,-0.235,0.155,0.5,ruby,0.125,12)
    k:oval(0,2.34,-0.23,0.072,0.09,0.075,12,0xd8b394)
    k:post(0,2.4,-0.23,0.078,0.18,linen,0.018,8)
    k:rod(0.2,1.46,-0.14,0.2,2.45,-0.14,0.011,brass,6)
    k:loop(0.15,2.45,-0.14,0.05,0.06,0.011,brass,true,10)
end

return Fittings
