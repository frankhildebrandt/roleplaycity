local M = require("games.linden.scenery.materials")
local Boutique = require("games.linden.klint.community.boutique")
local night,violet,cyan = 0x24232b,0x8340ff,0x39e3fc
local fund,wind = "mode_salon_fundstueck_","mode_salon_wind_"
local Klangbeton = {
    shop=true, curtained=true, name="Klangbeton", trim=night, ink=cyan,
    skin=M.exterior(M.concrete)+0x8a8c92, floor=M.concrete+0x7d7f86, lines={fund,wind},
    racks={{fund.."staender_shirts_en",wind.."staender_fleece_en"},{wind.."staender_parka_en",fund.."staender_denim_en"}},
}

-- The signet is a loudspeaker cast in a square block.
local function speaker(k,x,y,z,size)
    k:box(x,y,z,0.98*size,0.98*size,0.06,violet)
    k:rod(x,y,z,x,y,z+0.07,0.4*size,night,24)
    k:rod(x,y,z+0.07,x,y,z+0.085,0.31*size,cyan,24)
    k:rod(x,y,z+0.085,x,y,z+0.1,0.23*size,night,24)
    k:rod(x,y,z+0.1,x,y,z+0.12,0.1*size,cyan,16)
end

-- Every trainer lies on its own little board with a strip of light below.
local function trainers(k)
    local paints = {0xf0ede2,0x8340ff,0x20242b,0xc8f128,0x39e3fc,0xff5135}
    for row=0,3 do
        for i=-3,3 do
            local x,y = i*0.46,0.6+row*0.46
            k:box(x,y,0.14,0.36,0.03,0.28,night)
            k:box(x,y-0.022,0.24,0.32,0.012,0.02,0x01000000+(row%2==0 and violet or cyan))
            local shoe = k:at(x,y+0.015,0.15,-62)
            shoe:bevel(0,0.02,0,0.1,0.035,0.28,0xf4f3ee,0.012)
            shoe:bevel(0,0.065,0.02,0.092,0.07,0.2,paints[(i+row*2)%#paints+1],0.02)
            shoe:bevel(0,0.12,0.07,0.085,0.07,0.1,paints[(i+row*2)%#paints+1],0.02)
        end
    end
end

local function stack(k)
    for i=0,1 do
        k:bevel(0,0.46+i*0.9,0,0.86,0.88,0.6,night,0.02)
        for s=-1,1,2 do speaker(k:at(s*0.2,0.46+i*0.9+s*0.2,0.29),0,0,0,0.37) end
    end
end

function Klangbeton.fit(b)
    Boutique.fit(b)
    b:solid(-5.4,1.2,-8.98,3.3,2.4,0.3)
    for s=-1,1,2 do
        b:solid(s*2.68,0.92,-8.75,0.86,1.84,0.6)
        b:box(s*7.36,3.6,-5.2,0.05,0.05,7,0x01000000+(s<0 and violet or cyan))
        b:light(s*6.9,3.4,-4,5,s<0 and violet or cyan,2.2)
        b:light(s*6.9,3.4,-7.4,5,s<0 and violet or cyan,2.2)
    end
end

function Klangbeton.draw(k)
    speaker(k,-3.4,3.54,0.24,0.74)
    speaker(k,0,2.3,0.1-18,1.6)
    trainers(k:at(-5.4,0,-9.08))
    for s=-1,1,2 do stack(k:at(s*2.68,0,-8.75,-s*14)) end
end

return Klangbeton
