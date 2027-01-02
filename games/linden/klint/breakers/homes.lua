local Entries = require("games.linden.klint.breakers.entries")
local Parcels = require("games.linden.klint.oldtown.parcels")
local M = require("games.linden.scenery.materials")
local Finishes = require("games.linden.klint.breakers.finishes")
local Crown = require("games.linden.klint.breakers.crown.site")
local Flint = require("games.linden.klint.breakers.flint.site")
local estate = require("games.linden.klint.breakers.estate")
local Homes = {}

-- Keep the headlands low. Apartments cluster around the bus stop and along the inner avenue. Each house names its plan,
-- its floors, its materials and what its architect did with the terraces.
local apartments = {
    ["22 Belmont Drive"]={1,5,"stucco",{rail="solid",cheeks=true}},
    ["24 Belmont Drive"]={2,4,"slate",{screens=2}},
    ["28 Belmont Drive"]={3,5,"limestone",{rail="bars"}},
    ["29 Belmont Drive"]={1,4,"mission",{grid=true,rail="bars",awning=0xb8683f}},
    ["31 Belmont Drive"]={2,5,"pavilion",{screens=1}},
    ["34 Belmont Drive"]={3,4,"coral",{rail="solid",awning=0xe9dfc9}},
    ["36 Belmont Drive"]={1,4,"anthracite",{screens=3,rail="glass"}},
    ["5 Breaker Street"]={3,4,"brick",{awning=0x3f6274}},
    ["8 Breaker Street"]={2,5,"limestone",{cheeks=true}},
    ["16 Breaker Street"]={2,4,"coral",{rail="bars"}},
    ["17 Breaker Street"]={1,6,"limestone",{grid=true}},
    ["23 Breaker Street"]={3,5,"slate",{screens=1}},
    ["26 Breaker Street"]={1,4,"brick",{cheeks=true,rail="bars"}},
    ["27 Breaker Street"]={2,5,"mission",{rail="bars",awning=0xe7dcc2}},
    ["31 Breaker Street"]={3,4,"pavilion",{screens=2}},
    ["38 Breaker Street"]={1,4,"limestone",{cheeks=true,rail="glass",awning=0x8d9a86}},
    ["7 Tideway"]={1,5,"stucco",{screens=2,cheeks=true,rail="glass"}},
    ["4 South Reach"]={3,6,"pavilion",{rail="bars"}},
    ["3 South Reach"]={2,4,"cedar",{rail="glass"}},
    ["12 South Reach"]={1,4,"coral",{grid=true,rail="solid"}},
}

function Homes.assign(b,number)
    local p = apartments[b.address]
    b.home = p and "apartments" or "villa"
    b.variant = p and p[1] or 1+(math.floor(number/2)+number%2*2)%4
    b.floors = p and p[2] or (b.variant==3 and 3 or 2)
    b.palette = Finishes.choose(b,p and p[3])
    b.terraces = p and p[4]
    b.h = b.floors*3.35
    Entries.layout(b,b.setback-4.84)
end

-- Surveyed foundations front Crown Walk. Local +Z points towards the skyline.
function Homes.ridge(index,houses)
    local function villa(n,x,z,y,w,d,angle,variant,look,entry)
        local b = Parcels.box(x,z,w,d,-math.cos(angle),-math.sin(angle))
        b.address = n.." Crown Walk"
        assert(Parcels.clear(index,b),b.address)
        b.kind,b.style,b.seed = "block","residential",n*379
        b.home,b.variant,b.palette = "villa",variant,Finishes[look] or Finishes.choose(b,look)
        b.floors,b.y = variant==3 and 3 or 2,y
        b.h = b.floors*3.35
        Entries.layout(b,entry)
        Parcels.reserve(index,b)
        houses[#houses+1] = b
    end
    villa(2,Flint.x,Flint.z,Flint.base,17,14,Flint.angle,2,"flint",6.1)
    houses[#houses].interior = require("games.linden.klint.breakers.flint")
    villa(4,710,12597,8.33,19,15,0,1,"limestone",5.4)
    villa(6,Crown.x,Crown.z,Crown.base,18,14,Crown.angle,3,"copper",5.3)
    houses[#houses].interior = require("games.linden.klint.breakers.crown")
    villa(8,758,12595,10,18,15,0.18,4,"cedar",5.1)
    villa(10,782,12588,8.44,19,14,0.4,1,"stucco",4.9)
    villa(12,806,12578,6.45,18,14,0.4,2,"whitewash",5.1)
end

-- The newest villa takes the last free corner above the southern shore. Its steel is freshly lacquered.
function Homes.estate(index,houses)
    local fresh = {metal=M.lacquer+0x24282a}
    estate(index,houses,setmetatable(fresh,{__index=Finishes.chalk}))
end

return Homes
