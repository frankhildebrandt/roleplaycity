local M = require("games.linden.scenery.materials")
local Hall = require("games.linden.klint.community.hall")
local Fittings = require("games.linden.klint.community.mosque_fittings")
local jade,gold,cedar = 0x166666,0xd7b16e,M.planks+0x905738
local lime = M.exterior(M.plaster)+0xe9d8b8
local Weather = require("games.linden.klint.civic.weather")
local terra,stain = M.exterior(M.plaster)+0xb5714c,M.exterior(M.plaster)+0x8f7d62
local Mosque = {skin=lime,trim=jade,floor=M.concrete+0xdacdb6}

-- Shoe racks face the vestibule. The washing places are screened from the carpet on both sides.
local function ablution(b,s)
    local x = s*5.15
    b:solid(x,0.81,-5.1,3.62,1.62,0.6)
    b:solid(x,0.234,-3.93,2.88,0.468,0.48)
    for i=-1,1 do b:seat(x+i*0.88,-3.93,math.pi) end
    b:wall(s*8.9,1.13,-8.66,0.15,2.26,2.24,0xb7ccb9)
    b:wall(s*10.86,1.13,-9.78,4.04,2.26,0.15,0xb7ccb9)
    b:wall(s*11.05,0.16,-9.33,2.93,0.32,0.72,0xe4ddca)
    for i=-1,1 do
        local u = s*(11.05+i*0.95)
        b:solid(u,0.235,-8.32,0.54,0.47,0.47)
        b:seat(u,-8.32,0)
        b:box(u,0.33,-9.34,0.79,0.04,0.43,jade)
    end
    b:light(s*10.88,2.8,-8,4.1,0xe0fff6,0.81)
end

function Mosque.fit(b)
    Hall.front(b,"Ashbank Mosque")
    for s=-1,1,2 do
        ablution(b,s)
        b:box(s*1.67,1.74,-24.39,0.36,3.48,0.76,gold)
        b:box(s*1.67,1.74,-23.95,0.24,3.48,0.15,jade)
    end
    b:box(0,0.013,-14.3,17.1,0.026,16.9,M.wear+0x1d5b55)
    for i=0,9 do
        local z = -6.31-i*1.74
        b:box(0,0.031,z,16.85,0.01,0.08,gold)
        b:box(0,0.031,z+0.13,16.85,0.01,0.038,0xbbd8ae)
    end
    b:box(0,1.75,-24.76,3.22,3.5,0.21,jade)
    b:box(0,1.75,-24.59,2.28,3.5,0.14,0x154247)
    for i=1,4 do b:solid(4.29,i*0.14,-21.45-i*0.47,1.22,i*0.28,0.47) end
    b:solid(4.29,1.55,-23.72,1.38,3.1,0.44)
    for s=-1,1,2 do b:solid(4.29+s*0.64,1.55,-21.59,0.13,3.1,0.13) end
    b:solid(-12.68,0.9,-14.6,0.34,1.8,2.42)
    for i=0,2 do b:solid(-11.5,0.14,-12.9-i*1.5,0.32,0.28,0.34) end
    Fittings.dado(b)
    b:light(0,3,-22,5.6,0xffdb94,1.14)
end

-- Eight-point rosettes repeat in the entrance screen and the mihrab.
local function rosette(k,x,y,z,r)
    local points = {}
    for i=0,16 do
        local a,u = i*math.pi/8,i%2==0 and r or r*0.61
        local n = #points
        points[n+1],points[n+2],points[n+3] = x+u*math.cos(a),y+u*math.sin(a),z
    end
    k:cord(0.048*r,gold,points)
end

-- What the street shows of the mosque: courses of two stones, pointed niches and a tall gate between two slender turrets.
-- From afar the screens are too fine to draw.
function Mosque.relief(k)
    rosette(k,0,5.29,0.31,1.62)
    Hall.courses(k,13,0.95,6.6,0.94,0.4,terra)
    for s=-1,1,2 do
        k:post(s*2.95,3.44,0.3,0.24,4.3,lime,0.2,8)
        k:post(s*2.95,7.74,0.3,0.3,0.7,jade,0.04,8)
        for i=0,2 do
            local x = s*(7.36+i*2.08)
            Hall.blind(k,x,0.1,4.38,0.18,1,1.73,lime)
            Hall.blind(k,x,0.5,4.38,0.19,0.78,1.44,0x12403f)
            Hall.arch(k,x,4.38,0.22,1,1.73,0.129,jade)
            for t=-1,1,2 do k:post(x+t,0,0.22,0.13,4.38,jade) end
            if k.detail<2 then
                for j=0,2 do rosette(k,x,1.35+j*1.4,0.21,0.58) end
                Weather.streak(k,x+0.3,0.48,0.192,0.9,0.36,stain,lime)
            end
            for j=0,k.detail<2 and 4 or -1 do rosette(k,s*(3.46+i*0.94),1.46+j*1.12,0.13,0.54) end
        end
        if k.detail<2 then Weather.runs(k,s*9.6,7.2,0.158,6.4,5,0.5,7+s,stain,lime) end
        for i=0,10 do
            local x = s*(6.5+i*0.6)
            k:tri(x-0.28,6.86,0.2,x+0.28,6.86,0.2,x,7.4,0.2,i%2==0 and jade or gold)
        end
    end
end

function Mosque.draw(k)
    Mosque.relief(k)
    Hall.arch(k,0,3.42,-24.13,1.72,2.45,0.18,jade)
    Hall.arch(k,0,3.42,-24.05,1.49,2.13,0.07,gold)
    rosette(k,0,4.14,-24.3,0.87)
    Fittings.minbar(k:at(4.29,0,-21.54))
    k:rod(0,5.3,-23.6,0,2.75,-23.6,0.008,gold,4)
    k:post(0,2.5,-23.6,0.09,0.26,0x01ffdca0,0.12,10)
    k:loop(0,2.76,-23.6,0.125,0.125,0.014,gold,false,12)
    if k.detail==0 then
        Fittings.mosaic(k)
        Fittings.niches(k)
        Fittings.bookcase(k:at(-12.84,0,-14.6,90))
        for i=0,2 do Fittings.stand(k:at(-11.5,0.01,-12.9-i*1.5,90)) end
    end
    for s=-1,1,2 do
        local seat = s*5.15
        Fittings.shoeRack(k:at(seat,0,-5.1),s)
        if k.detail==0 then Fittings.washing(k,s) end
        k:box(seat,0.363,-3.93,2.74,0.099,0.072,0x905738)
        for i=-1,1 do
            k:bevel(seat,0.44,-3.93+i*0.162,2.88,0.056,0.148,0xa86d49,0.009)
            k:bevel(seat+i*1.17,0.207,-3.93,0.081,0.414,0.437,0x8c522f,0.012)
            local x = s*(11.05+i*0.95)
            k:post(x,0,-8.32,0.211,0.076,jade,0.184,10)
            k:post(x,0.073,-8.32,0.157,0.326,0x8caa9c,0.127,10)
            k:post(x,0.393,-8.32,0.145,0.021,gold,0.185,10)
            k:bevel(x,0.44,-8.32,0.54,0.06,0.47,0x8caa9c,0.047,0.014,true)
            k:cord(0.037,0xb1bab9,{x,0.86,-9.71,x,0.86,-9.39,x,0.76,-9.39})
            k:post(x,0.86,-9.59,0.051,0.1,gold)
        end
        k:rod(4.29+s*0.61,1.13,-21.7,4.29+s*0.61,2.25,-23.5,0.045,gold,8)
        for i=1,4 do k:post(4.29+s*0.61,i*0.28,-21.45-i*0.47,0.03,0.96,cedar) end
        for i=0,2 do Hall.pendant(k,s*5.5,-8.6-i*5.8,4.27,0.72) end
    end
    k:oval(0,7.53,-14.4,5.8,1.32,5.8,16,0x276968)
    for i=0,2 do k:loop(0,6.17+i*0.17,-14.4,1.1+i*1.26,1.1+i*1.26,0.068,gold,false,32) end
    Hall.pendant(k,0,-14.4,4.44,2.24)
end

return Mosque
