local M = require("games.linden.scenery.materials")
local Shop = require("games.linden.klint.community.shop")
local Paint = require("games.linden.scenery.traces.paint")
local Goods = require("games.linden.klint.community.pawn_goods")
local Tools = require("games.linden.klint.community.wall_tools")
local Lost = require("games.linden.scenery.traces.models.lost")
local oxblood,gold,iron = 0x4f2019,0xffcf5c,M.iron+0x33383b
local Pawnshop = {shop=true,safe=true,skin=M.exterior(M.brick)+0x7a4a3a,trim=oxblood,floor=M.concrete+0x8f8674}

-- Customers deal through the hatch. The goods behind the grille stay out of reach.
local function counter(b)
    b:wall(-4.2,0.51,-4.1,6.4,1.02,0.7,oxblood)
    b:box(-4.2,1.04,-4.1,6.5,0.05,0.8,M.planks+0x6b4a35)
    b:solid(-4.2,2.4,-4.2,6.4,2.7,0.12)
    b:wall(-1.05,1.5,-6.8,0.14,3,5.3,oxblood)
    b:prop("klint_kasse",-3.1,-4.5,180,1.065)
    b:prop("mode_salon_kartenleser",-3.8,-3.95,-9,1.065)
    b:prop("polizei_drehstuhl",-3.1,-5.6,0)
    b:prop("polizei_schreibtischlampe",-5.4,-4.15,30,1.065)
    b:prop("polizei_wanduhr",-7.38,-5.9,90,1.9)
    b:solid(-1.28,1.1,-7.2,0.34,2.2,3.7)
end

-- The best pieces face the street on a low step behind the right window.
local function windowDisplay(b)
    b:wall(3.55,0.22,-0.72,3.7,0.44,0.86,oxblood)
    b:box(3.55,0.45,-0.72,3.78,0.025,0.94,M.planks+0x6b4a35)
    b:prop("ton_keys",4.5,-0.72,0,0.46)
    b:prop("ton_amp",3.2,-0.78,-8,0.46)
    b:prop("motel_koffer",2.25,-0.72,11,0.46)
    b:prop("moewenhof_plattenspieler",2.25,-0.72,-6,0.73)
end

-- One long board above the bikes carries the large machines.
local function rearShelf(b)
    b:box(4.8,1.6,-10.33,4.7,0.04,0.42,M.planks+0x6b4a35)
    for i=-2,2 do b:box(4.8+i*1.1,1.48,-10.35,0.04,0.2,0.36,iron) end
    b:prop("lotsen_fernseher",3.4,-10.33,0,1.62)
    b:prop("ton_amp",4.7,-10.32,6,1.62)
    b:prop("kcpd_radio",5.3,-10.3,20,1.62)
    b:prop("polizei_funkgeraet",5.85,-10.32,-8,1.62)
end

function Pawnshop.fit(b)
    Shop.front(b,"Three Tides Pawn",gold,false)
    counter(b)
    windowDisplay(b)
    rearShelf(b)
    b:prop("kcpd_safe",-6.7,-8.6,90)
    b:prop("eigenheim_buecherwand",-4.2,-10.2)
    b:prop("inselgut_rad_rot",3.6,-9.6,0)
    b:prop("ton_gitarre",2.3,-10.3,14)
    b:prop("ton_gitarre",5.6,-10.3,-11)
    b:prop("moewenhof_regal",7.1,-8.2,-90)
    b:prop("lichtflut_flightcase",6.4,-9.9,-30)
    b:prop("motel_koffer",6.4,-9.9,12,0.77)
    b:box(0,0.008,-1.1,1.7,0.016,0.9,M.wear+0x2b2624)
    b:prop("moewenhof_plattenspieler",5.5,-5.1,0,0.94)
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

-- Watches, rings and cameras lie on dark cloth behind glass on all sides.
local function showcase(k)
    k:box(0,0.06,0,3.3,0.12,0.8,iron)
    k:box(0,0.3,0,3.4,0.36,0.9,oxblood)
    for s=-1,1,2 do
        for i=-2,2 do k:box(i*0.66,0.3,s*0.455,0.58,0.26,0.02,M.planks+0x6b4a35) end
        k:box(0,0.7,s*0.44,3.36,0.42,0.012,M.pane+0xeef6f5)
        k:box(s*1.69,0.7,0,0.012,0.42,0.88,M.pane+0xeef6f5)
        for t=-1,1,2 do k:box(s*1.69,0.7,t*0.44,0.026,0.46,0.026,gold) end
        for _,y in ipairs({0.49,0.92}) do
            k:box(0,y,s*0.44,3.4,0.022,0.026,gold)
            k:box(s*1.69,y,0,0.026,0.022,0.88,gold)
        end
    end
    k:box(0,0.49,0,3.36,0.02,0.86,M.wear+0x1f2a2a)
    k:box(0,0.925,0,3.38,0.014,0.88,M.pane+0xeef6f5)
    k:box(0,0.9,-0.41,3.3,0.02,0.03,0x01ffe9c4)
    if k.detail==0 then Goods.valuables(k:at(0,0.5,0)) end
end

-- Guitars and tools hang on slats along the aisle. Local X runs from the counter to the back.
local function aisle(k)
    k:box(0,0.12,0.015,5.3,0.24,0.03,iron)
    k:box(0,2.94,0.02,5.3,0.08,0.04,gold)
    for i=0,7 do k:box(0,0.98+i*0.25,0.012,5.1,0.17,0.024,M.planks+(i%2==0 and 0x6b4a35 or 0x74513a)) end
    if k.detail>0 then return end
    for i=0,4 do
        Goods.guitar(k,-2.2+i*0.52,1.78+i%2*0.12,({0xc98a45,0xe0b877,0x8f3326,0x3d2a20,0xd0a05c})[i+1])
        Goods.ticket(k,-2.08+i*0.52,2.3,0.14,i*6-12)
    end
    local wall = k:at(0,0,0.024)
    for i=0,4 do Tools.spanner(wall,0.45+i*0.1,2.35,0.22+i*0.04) end
    for i=0,2 do Tools.hammer(wall,1.2+i*0.24,2.35,0.4) end
    Tools.saw(wall,0.75,1.72,0.62)
    Tools.saw(wall,1.6,1.72,0.5)
    for i=0,5 do Tools.driver(wall,2+i*0.08,2.33,0.24,i%2==0 and 0xb2412e or 0xe2b13c) end
    for i=0,2 do Goods.ticket(k,0.7+i*0.75,1.38,0.05,i*8-7) end
    Lost.klappschirm(k:at(2.3,1.3,0.06))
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
    Lost.pausenradio(k:at(6.35,1.62,-10.3,-12))
    aisle(k:at(-0.98,0,-6.8,90))
    k:box(-4.2,0.1,-3.735,6.4,0.2,0.03,iron)
    for i=0,5 do k:box(-6.86+i*1.07,0.58,-3.74,0.95,0.66,0.025,M.planks+0x6b4a35) end
    if k.detail==0 then Goods.store(k:at(-1.12,0,-7.2,-90),3.7) end
    for s=-1,1,2 do Shop.pendant(k,s*4.2,-2.2,2.9,oxblood) end
end

return Pawnshop
