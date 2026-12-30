local M = require("games.linden.scenery.materials")
local Hall = require("games.linden.klint.community.hall")
local oak,brass,linen = M.planks+0x663827,0xc59c52,0xf5ebd7
local Church = {skin=M.exterior(M.brick)+0x854639,trim=oak,floor=M.planks+0xb98d64}
local ruby = M.wear+0x802936

local function cross(k,y,z,h,paint)
    k:box(0,y,z,h*0.095,h,0.13,paint)
    k:box(0,y+h*0.19,z,h*0.59,h*0.094,0.14,paint)
end

function Church.fit(b)
    Hall.front(b,"St. Ansgar")
    b:box(0,0.013,-10.71,2.54,0.026,20.8,ruby)
    for s=-1,1,2 do
        b:box(s*1.14,0.029,-10.71,0.052,0.011,20.8,brass)
        for i=1,7 do Hall.pew(b,s*5.05,-6.7-i*1.65,6.7,ruby) end
        b:box(s*3.25,3.55,-24.68,1.12,5.35,0.15,ruby)
        b:box(s*3.25,1.02,-24.58,1.12,0.095,0.095,brass)
        b:prop("krankenhaus_gruenpflanze",s*4.62,-23.9)
    end
    b:wall(0,0.47,-21.75,3.4,0.94,1.26,oak)
    b:box(0,0.99,-21.75,3.65,0.12,1.48,linen)
    b:box(0,0.65,-21.05,0.94,0.78,0.08,ruby)
    b:box(0,0.64,-21,0.065,0.47,0.028,brass)
    b:box(0,0.72,-21,0.28,0.057,0.028,brass)
    b:wall(-4.84,0.57,-20.56,0.76,1.14,0.68,oak)
    b:box(-4.84,1.19,-20.56,0.98,0.12,0.79,oak)
    b:box(-4.84,1.27,-20.56,0.52,0.046,0.36,linen)
    b:solid(4.87,0.5,-20.56,1.36,1,1.36)
    b:light(0,3.41,-22.63,6,0xffce88,1.28)
end

local function glass(k,x,z)
    local colors = {0x3e6089dd,0x3edf922f,0x3eb73846,0x3e3da99d}
    for i=-2,2 do
        local u = x+i*0.58
        k:box(u,3.67,z,0.055,5.8,0.12,oak)
        for j=0,5 do
            local y = 1.37+j*0.94
            k:box(u,y,z,0.53,0.87,0.052,colors[(i+j*3)%4+1])
            k:box(u,y+0.45,z,0.6,0.055,0.11,oak)
        end
    end
end

function Church.draw(k,b)
    Hall.drawPews(k,b)
    cross(k,5.29,0.4,3.15,brass)
    cross(k,4.19,-24.58,4.68,oak)
    for s=-1,1,2 do
        glass(k,s*4.4,0.086)
        for i=0,2 do
            local x = s*(7.3+i*1.65)
            k:box(x,3.9,0.24,0.44,7.09,0.69,0xb88b6d)
            k:box(x,4.44,0.62,0.15,3.31,0.09,0x01ffc978)
        end
        for i=0,3 do
            local z = -6.8-i*5.2
            k:rod(s*11.74,3.94,z,s*8,6.94,z,0.24,oak,4)
            k:box(s*6,7.03,z,12,0.33,0.36,oak)
        end
        for i=-1,1 do
            local x = s*(1.17+i*0.2)
            k:post(x,1.058,-21.92,0.061,0.37,linen)
            k:ball(x,1.48,-21.92,0.039,0x01ffcb61,0.089)
        end
    end
    for _,z in ipairs({-8,-14,-20}) do Hall.pendant(k,0,z,4.53,1.27) end
    k:post(4.87,0,-20.56,0.54,0.76,0xb5a891,0.23)
    k:post(4.87,0.75,-20.56,0.27,0.31,0xddd2bb,0.68,12)
    k:post(4.87,1.06,-20.56,0.55,0.018,0x87a9b5,nil,12)
end

return Church
