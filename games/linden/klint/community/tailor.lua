local M = require("games.linden.scenery.materials")
local Hall = require("games.linden.klint.community.tailor_hall")
local Shop = require("games.linden.klint.community.shop")
local loden,brass,cloth = 0x2d3b2f,0xe8c98b,M.wear+0x6b5a45
local seide,havn = "mode_salon_seide_","mode_salon_havn_"
local Tailor = {shop=true,skin=M.exterior(M.brick)+0x8a5a45,trim=loden,floor=M.planks+0xa9805a}
local bolts = {0x26324a,0x5a2430,0x3d4a3a,0x8a7a62,0x2b2b30,0xb79c76,0x54607a,0x6f3b2a}

-- Two sewing places face the windows, so passers-by see the work.
local function bench(b,x)
    b:prop("zweitfaden_tisch",x,-1.9)
    b:prop("zweitfaden_naehmaschine",x+0.2,-1.95,0,0.84)
    b:prop("zweitfaden_stapel",x-0.8,-1.92,11,0.84)
    b:prop("polizei_drehstuhl",x+0.16,-3)
    b:prop("polizei_schreibtischlampe",x+0.95,-2.1,40,0.84)
end

-- The fitting corner opens towards the hall with a raised round step and two mirrors.
local function fitting(b)
    b:solid(5.3,0.09,-7.2,1.5,0.18,1.5)
    b:prop(havn.."puppe_rechts",5.3,-7.2,-40,0.18)
    b:prop("mode_haus_spiegel",7.86,-6.3,-90,0.11)
    b:prop("mode_haus_spiegel",7.86,-8.1,-90,0.11)
    b:prop("eigenheim_samtsofa",5.2,-10.6,0)
    b:prop("krankenhaus_gruenpflanze",7.2,-11.6)
end

function Tailor.fit(b)
    Shop.front(b,"Thimble & Tweed",brass,true)
    bench(b,-4.6)
    bench(b,4.6)
    fitting(b)
    b:solid(-7.6,1.2,-7.2,0.6,2.4,5.2)
    b:prop(havn.."tisch_en",-4.2,-6.6,90,0.008)
    b:prop("zweitfaden_tisch",-4.2,-10.2)
    b:prop("zweitfaden_stapel",-4.7,-10.1,-14,0.84)
    b:prop("mode_haus_muster_en",-4.2,-12.45,0,1.4)
    b:prop(havn.."bueste",2.3,-12.1,-12)
    b:prop(seide.."staender_blazer_en",7.4,-3.95,-90)
    Hall.fit(b)
    b:box(0,0.011,-6.42,2.6,0.022,10.4,M.wear+0x59684f)
end

-- A thimble with rows of dimples, standing on its rim.
local function thimble(k,x,y,z,size)
    k:post(x,y-0.42*size,z,0.33*size,0.07*size,brass,nil,16)
    k:post(x,y-0.35*size,z,0.29*size,0.62*size,brass,0.2*size,16)
    k:oval(x,y+0.27*size,z,0.2*size,0.13*size,0.2*size,12,brass)
    for row=0,2 do
        local r = (0.275-row*0.03)*size
        for i=-2,2 do
            local a = i*0.42+(row%2)*0.21
            k:ball(x+r*math.sin(a),y+(-0.2+row*0.17)*size,z+r*math.cos(a),0.032*size,loden)
        end
    end
end

-- Bolts of cloth lie on their boards, the loose ends hang over the edge.
local function shelf(k)
    for row=0,4 do
        k:box(0,0.2+row*0.46,0.3,5.1,0.04,0.58,M.planks+0x5c4330)
        for i=-5,5 do
            local color = M.wear+bolts[(i+row*3)%#bolts+1]
            k:rod(i*0.45,0.36+row*0.46,0.06,i*0.45,0.36+row*0.46,0.58,0.135,color,10)
            if (i+row)%3==0 then k:box(i*0.45,0.24+row*0.46,0.6,0.25,0.22,0.012,color) end
        end
    end
    for i=-1,1 do k:box(i*2.53,1.2,0.3,0.06,2.4,0.6,loden) end
end

function Tailor.draw(k)
    thimble(k,-3.7,3.56,0.3,0.86)
    thimble(k,0,2.2,0.2-18,1.6)
    Hall.draw(k)
    shelf(k:at(-7.9,0,-7.2,90))
    k:post(5.3,0,-7.2,0.75,0.18,M.planks+0x7a5a40,nil,24)
    k:loop(5.3,0.185,-7.2,0.74,0.74,0.016,brass,false,24)
    for s=-1,1,2 do
        Shop.pendant(k,s*4.6,-1.9,2.75,loden)
        for i=0,11 do k:post(s*(2.1+i*0.44),2.35,-0.16,0.05,0.44,cloth,nil,6) end
    end
    for i=0,5 do k:rod(-3.3+i*0.012,0.86,-10.35+i*0.09,-3.05,0.86,-10.3+i*0.09,0.006,i%2==0 and brass or 0xffffff) end
end

return Tailor
