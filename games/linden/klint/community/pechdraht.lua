local M = require("games.linden.scenery.materials")
local Boutique = require("games.linden.klint.community.boutique")
local Shop = require("games.linden.klint.community.shop")
local pitch,copper,tin,hide = 0x15161a,0xb95624,0xb5b6be,M.wear+0x5c3524
local fund,havn = "mode_salon_fundstueck_","mode_salon_havn_"
local Pechdraht = {
    shop=true, name="Pechdraht", trim=pitch, ink=copper,
    skin=M.exterior(M.brick)+0x6e4436, floor=M.planks+0x6b4a35, lines={fund,fund}, furniture={havn,havn},
    racks={{havn.."staender_mantel_en",fund.."staender_denim_en"},{havn.."staender_mantel_en","zweitfaden_jeans"}},
}

-- The signet shows a seam: one waxed thread laces two edges of leather together and ends in a needle.
local function seam(k,x,y,z,size)
    for s=-1,1,2 do k:box(x,y+s*0.34*size,z,1.16*size,0.1*size,0.05*size,tin) end
    local points = {}
    for i=0,5 do
        for _,v in ipairs({x+(i*0.2-0.54)*size,y+(i%2==0 and -0.31 or 0.31)*size,z+0.05}) do points[#points+1] = v end
    end
    k:cord(0.042*size,copper,points)
    k:tube(x+0.46*size,y+0.31*size,z+0.05,x+0.78*size,y-0.5*size,z+0.05,0.045*size,0.006*size,6,tin)
end

-- Pairs of boots stand on open boards at the back, across from the till.
local function boots(k)
    for row=0,3 do
        k:box(0,0.35+row*0.52,0.2,3.07,0.045,0.42,M.planks+0x4a3428)
        for i=-3,3 do
            local shade = (i+row)%3==0 and hide or M.lacquer+0x1b1a1f
            for s=-1,1,2 do
                local x = i*0.43+s*0.075
                k:bevel(x,0.42+row*0.52,0.24,0.1,0.09,0.29,shade,0.02)
                k:post(x,0.45+row*0.52,0.15,0.055,0.25,shade,0.062,8)
            end
        end
    end
    for s=-1,1,2 do k:box(s*1.56,1.15,0.2,0.05,2.3,0.42,tin) end
end

function Pechdraht.fit(b)
    Boutique.fit(b)
    b:solid(-5.4,1.15,-8.88,3.2,2.3,0.4)
    b:prop("asphalt_plakate",5.2,-9.05,0,1.9)
end

function Pechdraht.draw(k)
    seam(k,-3.2,3.54,0.27,0.72)
    seam(k,0,2.4,0.13-18,1.5)
    boots(k:at(-5.4,0,-9.08))
    for i=-1,1 do Shop.pendant(k,0,-5.4+i*2.6,3.1,pitch) end
    for i=0,4 do k:rod(-7.3,3.72,-2-i*1.6,7.3,3.72,-2-i*1.6,0.05,M.iron+0x33383b,8) end
end

return Pechdraht
