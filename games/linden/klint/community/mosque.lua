local M = require("games.linden.scenery.materials")
local Hall = require("games.linden.klint.community.hall")
local jade,gold,cedar = 0x166666,0xd7b16e,M.planks+0x905738
local lime = M.exterior(M.plaster)+0xe9d8b8
local Mosque = {skin=lime,trim=jade,floor=M.concrete+0xdacdb6}

-- Shoe racks face the vestibule. The washing places are screened from the carpet on both sides.
local function ablution(b,s)
    local x = s*5.15
    b:wall(x,0.79,-5.1,3.54,1.58,0.55,cedar)
    for i=-2,2 do
        for j=0,2 do b:box(x+i*0.68,0.3+j*0.48,-4.81,0.59,0.39,0.046,0x42322c) end
    end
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
    for i=1,4 do
        b:wall(4.29,i*0.14,-21.45-i*0.47,1.22,i*0.28,0.47,cedar)
    end
    b:wall(4.29,1.23,-23.79,1.38,2.46,0.31,cedar)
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

function Mosque.draw(k)
    rosette(k,0,5.29,0.31,1.62)
    Hall.arch(k,0,3.42,-24.13,1.72,2.45,0.18,jade)
    Hall.arch(k,0,3.42,-24.05,1.49,2.13,0.07,gold)
    rosette(k,0,4.14,-24.3,0.87)
    for s=-1,1,2 do
        local seat = s*5.15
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
        for i=0,2 do
            for j=0,4 do rosette(k,s*(3.46+i*0.94),1.46+j*1.12,0.13,0.54) end
        end
        for i=0,2 do
            local x = s*(7.36+i*2.08)
            Hall.arch(k,x,4.38,0.22,1,1.73,0.129,jade)
            for t=-1,1,2 do k:post(x+t,0,0.22,0.13,4.38,jade) end
        end
        k:rod(4.29+s*0.61,1.13,-21.7,4.29+s*0.61,2.25,-23.74,0.067,gold)
        for i=1,4 do k:post(4.29+s*0.61,i*0.28,-21.45-i*0.47,0.043,0.98,cedar) end
        for i=0,2 do Hall.pendant(k,s*5.5,-8.6-i*5.8,4.27,0.72) end
    end
    k:oval(0,7.53,-14.4,5.8,1.32,5.8,16,0x276968)
    for i=0,2 do k:loop(0,6.17+i*0.17,-14.4,1.1+i*1.26,1.1+i*1.26,0.068,gold,false,32) end
    Hall.pendant(k,0,-14.4,4.44,2.24)
end

return Mosque
