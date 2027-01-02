local M = require("games.linden.scenery.materials")
local Hall = require("games.linden.klint.community.hall")
local walnut,gold,blue = M.planks+0x5e3d2c,0xcfac6b,0x243b62
local Masonry = require("games.linden.klint.oldtown.masonry")
local Weather = require("games.linden.klint.civic.weather")
local sand,umber,stone = M.exterior(M.concrete)+0xd2b990,M.exterior(M.concrete)+0x96604a,M.exterior(M.concrete)+0xe2d3b4
local soot,granite,pane = M.exterior(M.concrete)+0x7a664c,M.exterior(M.concrete)+0x8a8377,M.glass+0x27344f
local Synagogue = {skin=M.exterior(M.concrete)+0xd2b990,trim=blue,floor=M.planks+0xad805c}

local function library(b,s)
    local x = s*11.52
    b:wall(x,1.39,-14,0.59,2.78,7.8,walnut)
    local colors = {0x3f4c50,0x723e2c,0x385166,0x825929,0x415847}
    for i=0,4 do
        local y = 0.43+i*0.49
        b:box(x-s*0.31,y-0.21,-14,0.12,0.055,7.83,gold)
        for j=-8,8 do
            local c = colors[(j*7+i)%#colors+1]
            b:box(x-s*0.31,y,-14+j*0.44,0.076,0.3+(i+j)%3*0.04,0.39,c)
        end
    end
    b:prop("polizei_besprechungstisch",s*9.39,-14)
    for i=-1,1,2 do
        b:prop("polizei_stuhl",s*9.39,-14+i*1.64,i<0 and 0 or 180)
    end
    b:prop("polizei_schreibtischlampe",s*9.39,-14.65,38,0.761)
    b:light(s*9.4,2.8,-14,4.2,0xffedcd,0.88)
end

function Synagogue.fit(b)
    Hall.front(b,"Blackwater Synagogue")
    for s=-1,1,2 do
        library(b,s)
        for _,z in ipairs({-7.5,-9.25,-11,-16.9,-18.65,-20.4}) do
            Hall.pew(b,s*4.22,z,5.26,blue)
        end
        b:box(s*2.17,2.52,-23.21,0.44,5.04,0.8,walnut)
        b:box(s*2.17,2.52,-22.79,0.12,5.04,0.091,gold)
        b:wall(s*1.91,0.51,-13.94,0.12,1.02,2.64,walnut)
        b:box(s*1.91,1.06,-13.94,0.18,0.08,2.7,gold)
    end
    b:wall(0,2.46,-23.43,4.8,4.92,0.94,walnut)
    b:box(0,5.02,-23.38,5.39,0.24,1.14,gold)
    b:box(0,0.016,-13.94,4.58,0.032,3.31,M.wear+0x485571)
    b:wall(0,0.55,-13.94,2.16,1.1,0.94,walnut)
    b:box(0,1.13,-13.94,2.48,0.086,1.13,blue)
    b:box(0,1.188,-13.94,1.26,0.032,0.64,0xffefcf)
    b:light(0,3.2,-21.7,6,0xffd68d,1.17)
end

local function star(k,y,z,r)
    for s=-1,1,2 do
        local v = y-s*r/2
        k:cord(r*0.055,gold,{0,y+s*r,z,0.866*r,v,z,-0.866*r,v,z,0,y+s*r,z})
    end
end

-- What the street shows of the synagogue from every distance: striped stone, tall round windows and a round-arched cornice.
function Synagogue.relief(k)
    star(k,5.35,0.34,1.53)
    Hall.courses(k,12,1.15,6.5,0.89,0.34,umber)
    Hall.courses(k,12,0.4,0.4,1,0.7,granite)
    for s=-1,1,2 do
        local x = s*4.4
        Hall.arch(k,x,5.14,0.17,1.49,1.49,0.11,blue)
        for i=-2,2 do
            k:box(x+i*0.54,3.03,0.06,0.062,4.48,0.16,gold)
            k:box(x,3.03+i*1.03,0.06,3.2,0.058,0.15,blue)
        end
        for i=0,2 do
            local u = s*(7.24+i*1.84)
            Hall.blind(k,u,1.5,5.48,0.18,0.86,0.86,stone)
            Hall.blind(k,u,1.7,5.48,0.19,0.66,0.66,pane)
            Hall.arch(k,u,5.48,0.24,0.71,0.71,0.09,gold)
            k:box(u,1.55,0.27,1.8,0.18,0.3,stone)
            for j=-1,1 do k:box(u+j*0.41,3.59,0.22,0.061,3.78,0.063,gold) end
            if k.detail<2 then
                for j=-1,1 do k:box(u,3.3+j*1.25,0.22,1.3,0.06,0.063,gold) end
                Weather.streak(k,u-0.4+i*0.35,0.74,0.172,0.9,0.5,soot,granite)
            end
        end
        if k.detail<2 then
            Weather.wash(k,s*9,6.78,0.172,5.6,0.9,soot,sand)
            for i=0,8 do Masonry.pier(k,s*(6.6+i*0.62),6.96,0.155,0.3,0.34,0.22,stone) end
        end
    end
end

function Synagogue.draw(k,b)
    Synagogue.relief(k)
    Hall.drawPews(k,b)
    for s=-1,1,2 do
        for i=0,3 do
            local z = -6.8-i*5.2
            Hall.arch(k,s*5.8,4.91,z,5.68,2.4,0.16,walnut)
        end
        k:rod(s*0.65,1.244,-14.35,s*0.65,1.244,-13.53,0.061,walnut,8)
    end
    for i=-10,10 do k:post(i*0.18,0.32,-22.87,0.117,4.39,blue) end
    star(k,3.02,-22.69,0.79)
    k:post(0,4.49,-21.91,0.032,3.11,gold)
    k:post(0,4.41,-21.91,0.31,0.12,gold,0.15)
    k:ball(0,4.29,-21.91,0.162,0x01ff9a43,0.25)
    for _,z in ipairs({-9,-14,-19}) do Hall.pendant(k,0,z,4.32,1.47) end
end

return Synagogue
