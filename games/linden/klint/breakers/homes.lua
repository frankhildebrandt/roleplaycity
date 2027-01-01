local Entries = require("games.linden.klint.breakers.entries")
local Parcels = require("games.linden.klint.oldtown.parcels")
local M = require("games.linden.scenery.materials")
local Crown = require("games.linden.klint.breakers.crown.site")
local Flint = require("games.linden.klint.breakers.flint.site")
local estate = require("games.linden.klint.breakers.estate")
local Homes = {}

local function finish(stone,trim,wood,metal,glass)
    return {stone=M.concrete+stone,trim=M.plaster+trim,wood=M.planks+wood,
        metal=M.iron+metal,glass=M.glass+glass,lit=M.lit+glass}
end
local chalk = finish(0xc5bca9,0xeee9db,0x976444,0x292d2e,0x4e6874)
local flint = finish(0x605e58,0x36393a,0xb37a4e,0x21242a,0x425962)
local sand = finish(0xb7a58d,0xd7c9b3,0x7b6048,0x453e39,0x526265)
local pearl = finish(0x9a9b97,0xe1e5e3,0x7a6350,0x353c44,0x49637a)
local copper = finish(0x786f65,0xcebba3,0x845c3e,0x394845,0x425659)
local finishes = {chalk,flint,sand,pearl,copper}

-- Keep the headlands low. Apartments cluster around the bus stop and along the inner avenue.
local apartments = {
    ["22 Belmont Drive"]={1,5,pearl}, ["24 Belmont Drive"]={2,4,flint},
    ["28 Belmont Drive"]={3,5,chalk}, ["29 Belmont Drive"]={1,4,sand},
    ["31 Belmont Drive"]={2,5,copper}, ["34 Belmont Drive"]={3,4,pearl},
    ["36 Belmont Drive"]={1,4,flint}, ["5 Breaker Street"]={3,4,sand},
    ["8 Breaker Street"]={2,5,pearl}, ["16 Breaker Street"]={2,4,copper},
    ["17 Breaker Street"]={1,6,chalk}, ["23 Breaker Street"]={3,5,flint},
    ["26 Breaker Street"]={1,4,pearl}, ["27 Breaker Street"]={2,5,sand},
    ["31 Breaker Street"]={3,4,chalk}, ["38 Breaker Street"]={1,4,copper},
    ["7 Tideway"]={1,5,chalk}, ["4 South Reach"]={3,6,pearl},
    ["3 South Reach"]={2,4,sand}, ["12 South Reach"]={1,4,flint},
}

function Homes.assign(b,number)
    local p = apartments[b.address]
    b.home = p and "apartments" or "villa"
    b.variant = p and p[1] or 1+(math.floor(number/2)+number%2*2)%4
    b.floors = p and p[2] or (b.variant==3 and 3 or 2)
    b.palette = p and p[3] or finishes[1+math.floor(b.seed/19)%#finishes]
    b.h = b.floors*3.35
    Entries.layout(b,b.setback-4.84)
end

-- Surveyed foundations front Crown Walk. Local +Z points towards the skyline.
function Homes.ridge(index,houses)
    local function villa(n,x,z,y,w,d,angle,variant,palette,entry)
        local b = Parcels.box(x,z,w,d,-math.cos(angle),-math.sin(angle))
        b.address = n.." Crown Walk"
        assert(Parcels.clear(index,b),b.address)
        b.kind,b.style,b.seed = "block","residential",n*379
        b.home,b.variant,b.palette = "villa",variant,palette
        b.floors,b.y = variant==3 and 3 or 2,y
        b.h = b.floors*3.35
        Entries.layout(b,entry)
        Parcels.reserve(index,b)
        houses[#houses+1] = b
    end
    villa(2,Flint.x,Flint.z,Flint.base,17,14,Flint.angle,2,flint,6.1)
    houses[#houses].interior = require("games.linden.klint.breakers.flint")
    villa(4,710,12597,8.33,19,15,0,1,chalk,5.4)
    villa(6,Crown.x,Crown.z,Crown.base,18,14,Crown.angle,3,copper,5.3)
    houses[#houses].interior = require("games.linden.klint.breakers.crown")
    villa(8,758,12595,10,18,15,0.18,4,pearl,5.1)
    villa(10,782,12588,8.44,19,14,0.4,1,sand,4.9)
    villa(12,806,12578,6.45,18,14,0.4,2,chalk,5.1)
end

-- The newest villa takes the last free corner above the southern shore. Its steel is freshly lacquered.
function Homes.estate(index,houses)
    local fresh = {metal=M.lacquer+0x24282a}
    estate(index,houses,setmetatable(fresh,{__index=chalk}))
end

return Homes
