local M = require("games.linden.scenery.materials")
local Boutique = require("games.linden.klint.community.boutique")
local Shop = require("games.linden.klint.community.shop")
local plum,champagne,stone = 0x241a2e,0xecd2a8,0x9fd8d2
local seide,havn = "mode_salon_seide_","mode_salon_havn_"
local Seradine = {
    shop=true, name="Seradine", serif=true, trim=plum, ink=champagne,
    skin=M.exterior(M.plaster)+0xd9cbbd, floor=M.planks+0x8a6a58, lines={seide,havn},
    racks={{seide.."staender_kleider_en",seide.."staender_blazer_en"},{havn.."staender_anzug_en",seide.."staender_kleider_en"}},
}

-- The signet is a necklace with a single stone.
local function collier(k,x,y,z,size)
    local points = {}
    for i=0,12 do
        local a = math.pi*(1+i/12)
        for _,v in ipairs({x+0.42*size*math.cos(a),y+0.18*size+0.42*size*math.sin(a),z}) do points[#points+1] = v end
    end
    k:cord(0.026*size,champagne,points)
    for i=2,10,2 do
        local a = math.pi*(1+i/12)
        k:ball(x+0.42*size*math.cos(a),y+0.18*size+0.42*size*math.sin(a),z,0.045*size,champagne)
    end
    k:oval(x,y-0.36*size,z,0.075*size,0.12*size,0.05*size,8,stone)
end

function Seradine.fit(b)
    Boutique.fit(b)
    b:prop("eigenheim_samtsofa",-7.4,-8.2,0)
    b:prop("klint_ad_seradine",8.82,-1.95,-90,1.1)
    b:wall(0,0.6,-17.4,0.9,1.2,0.5,plum)
    b:prop(havn.."bueste",0,-17.4,0,1.2)
    for s=-1,1,2 do b:prop("krankenhaus_blumen",s*4.9,-5.9,0,0.84) end
end

-- Strings of warm glass drops hang above the aisle like the lights of a small theatre.
function Seradine.draw(k)
    collier(k,-3.05,3.54,0.31,0.86)
    collier(k,0,2.55,0.14-18,1.5)
    for row=1,3 do
        for i=-3,3 do
            local x,z = i*0.42,-1.6-row*2.1
            local y = 3.1+0.07*i*i
            k:rod(x,4,z,x,y,z,0.006,champagne)
            k:oval(x,y-0.09,z,0.05,0.1,0.05,8,0x01ffe6b8)
        end
    end
    for s=-1,1,2 do Shop.pendant(k,s*4.9,-5.3,2.95,plum) end
end

return Seradine
