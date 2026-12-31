local M = require("games.linden.scenery.materials")
local Shop = require("games.linden.klint.community.shop")
local Paint = require("games.linden.scenery.traces.paint")
local oxblood,gold,iron = 0x4f2019,0xffcf5c,M.iron+0x33383b
local Pawnshop = {shop=true,safe=true,skin=M.exterior(M.brick)+0x7a4a3a,trim=oxblood,floor=M.concrete+0x8f8674}

-- Customers deal through the hatch. The goods behind the grille stay out of reach.
local function counter(b)
    b:wall(-4.2,0.51,-4.1,6.4,1.02,0.7,oxblood)
    b:box(-4.2,1.04,-4.1,6.5,0.05,0.8,M.planks+0x6b4a35)
    b:solid(-4.2,2.4,-4.2,6.4,2.7,0.12)
    b:wall(-1.05,1.5,-6.8,0.14,3,5.3,oxblood)
    b:prop("friseur_kasse",-3.1,-4.5,180,1.065)
    b:prop("mode_salon_kartenleser",-3.8,-3.95,-9,1.065)
    b:prop("polizei_drehstuhl",-3.1,-5.6,0)
    b:prop("polizei_schreibtischlampe",-5.4,-4.15,30,1.065)
end

function Pawnshop.fit(b)
    Shop.front(b,"Three Tides Pawn",gold,false)
    counter(b)
    b:prop("kcpd_safe",-6.7,-8.6,90)
    b:prop("eigenheim_buecherwand",-4.2,-10.2)
    b:prop("inselgut_rad_rot",3.6,-9.6,0)
    b:prop("ton_gitarre",2.3,-10.3,14)
    b:prop("ton_gitarre",5.6,-10.3,-11)
    b:prop("moewenhof_regal",7.1,-8.2,-90)
    b:prop("lichtflut_flightcase",6.4,-9.9,-30)
    b:prop("motel_koffer",6.4,-9.9,12,0.77)
    b:prop("moewenhof_plattenspieler",4.3,-5.1,0,0.94)
    b:prop("friseur_wartebank",7,-2.7,-90)
    b:solid(4.3,0.47,-5.1,3.4,0.94,0.9)
    b:solid(7.2,1.2,-5.2,0.5,2.4,2.6)
end

-- Three balls of different height hang from one bracket: low, half and high tide.
local function balls(k,x,y,z,size)
    k:box(x,y+0.44*size,z,1.16*size,0.07*size,0.07*size,gold)
    for i=-1,1 do
        local drop = (i+1)*0.13*size
        k:rod(x+i*0.4*size,y+0.44*size,z,x+i*0.4*size,y-0.02*size-drop,z,0.018*size,gold)
        k:oval(x+i*0.4*size,y-0.1*size-drop,z,0.17*size,0.17*size,0.17*size,12,gold)
    end
end

local function grille(k)
    for i=0,32 do
        local x = -7.4+i*0.2
        if x< -4.4 or x> -3.2 then k:rod(x,1.06,-4.2,x,3.7,-4.2,0.014,iron) end
    end
    for _,y in ipairs({1.9,2.7,3.7}) do k:box(-4.2,y,-4.2,6.4,0.05,0.05,iron) end
end

-- Watches, rings and coins lie on dark cloth below the glass.
local function showcase(k)
    k:box(0,0.37,0,3.4,0.74,0.9,oxblood)
    k:box(0,0.75,0,3.34,0.02,0.86,M.wear+0x1f2a2a)
    k:box(0,0.93,0,3.4,0.02,0.9,M.pane+0xeef6f5)
    for s=-1,1,2 do k:box(s*1.69,0.84,0,0.03,0.2,0.9,gold) end
    for i=-6,6 do
        local x,z = i*0.24,(i%3-1)*0.24
        if i%2==0 then k:loop(x,0.775,z,0.065,0.065,0.012,gold,false,12)
        else k:post(x,0.76,z,0.045,0.018,i%3==0 and gold or 0xd6dde2,nil,12) end
    end
end

-- A wall of tools and framed pictures, each with its paper ticket.
local function pledges(k)
    k:box(0,1.3,0.03,2.6,2.2,0.05,M.planks+0x6b4a35)
    for i=0,2 do
        local x = -0.85+i*0.85
        k:box(x,1.85,0.08,0.6,0.46,0.05,gold)
        Paint.face(k,x,1.85,0.112,0.5,0.36,({0x3d6a7c,0x7c5a3d,0x4e6b44})[i+1])
        k:rod(x-0.2,0.7,0.1,x+0.16,1.4,0.1,0.028,i==1 and 0xb2412e or iron,6)
        k:box(x+0.17,1.42,0.1,0.22,0.09,0.06,0xb9bfc0)
        Paint.face(k,x+0.24,1.54,0.12,0.12,0.08,0xf2e6c9,12)
    end
end

function Pawnshop.draw(k)
    balls(k,-3.75,3.55,0.33,0.72)
    balls(k,0,2.5,0.3-16,1.4)
    grille(k)
    showcase(k:at(4.3,0,-5.1))
    pledges(k:at(7.4,0,-5.2,-90))
    for s=-1,1,2 do Shop.pendant(k,s*4.2,-2.2,2.9,oxblood) end
end

return Pawnshop
