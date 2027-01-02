local Aprons = require("games.linden.klint.homes.aprons")
local Deck = require("games.linden.klint.homes.facade.deck")
local Eaves = require("games.linden.klint.houses.eaves")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Houses = require("games.linden.klint.houses")
local Kit = require("games.linden.scenery.buildings.kit")
local M = require("games.linden.scenery.materials")
local Pictures = require("games.linden.klint.homes.pictures")
local Masonry = require("games.linden.klint.houses.masonry")
local Portal = require("games.linden.klint.homes.facade.portal")
local Shops = require("games.linden.klint.houses.shops")
local Skin = require("games.linden.klint.homes.facade.skin")
local Slab = require("games.linden.klint.homes.facade.slab")
local Terrace = require("games.linden.klint.rooftops.terrace")
local Wall = require("games.linden.scenery.buildings.wall")
local frontage = require("games.linden.klint.homes.frontage")
local roof = require("games.linden.klint.houses.roofs")
local windows = require("games.linden.klint.houses.windows")
local slate = M.iron+0x303638


-- The street wall as the city draws it, with the measures of this home.
local function house(origin,b)
    return {kind="block",address=b.address,style=b.style,seed=b.seed,x=b.x-origin.x,y=b.y,z=b.z-origin.z,facing=b.facing,
        w=b.w+0.24,d=b.d+0.24,h=b.h,residents=true,rhythm=b.rhythm,cuts=b.cuts,pictures=Pictures.wall(b),shop=b.shop and Shops.list[b.shop[1]][b.shop[2]]}
end

local function shopfront(k,b)
    local h,middle,width = k.b,frontage(b)
    local own = setmetatable({x=h.x+h.facing*middle,w=width+1},{__index=h})
    Shops.draw(Kit.new(k.g,own,k.detail),own)
end

local function ground(k,b,h,scheme)
    local colors = {wall=scheme.base,trim=scheme.trim}
    local low = b.heights[0]
    if b.storeys[b.top].below then
        Skin.storey(k,b,b.top,-0.5,low-0.12,colors)
        colors.blind = Masonry.infill
        Skin.storey(k,b,0,low-0.12,4.12,colors,h.shop)
        for _,a in ipairs(Aprons.block(b)) do k:box(a.x,a.top-0.035,a.z,a.w,0.07,a.d,M.pavers+0x8c877c) end
    else
        colors.blind = Masonry.infill
        Skin.storey(k,b,0,-0.5,4.12,colors,h.shop)
    end
    if h.shop then shopfront(k,b) end
    for _,d in ipairs(b.plans[0].doors) do
        if d.street then Portal.draw(k,b,d,b.d/2,scheme.trim) end
    end
end

local Block = {}

-- The name stays on the fascia of the shop below the flats.
function Block.label(fonts,b)
    if not b.shop then return end
    local x,z = b:point((frontage(b)),0)
    Shops.label(fonts,house({x=0,z=0},b),x,z)
end

function Block.draw(g,origin,b,detail)
    local h = house(origin,b)
    local k = Kit.new(g,h,detail)
    if detail==0 then k.furniture = origin.furniture end
    local first = g:vertexCount()
    local color,scheme = Houses.color(h),Masonry.scheme(h)
    local w,d,top = b.w,b.d,h.h-0.39
    for s=-1,1,2 do
        local front = Wall.new(k,w,s*d/2,color)
        local side = Wall.new(Frame.turn(k),d,s*w/2,color)
        front.bottom,side.bottom = 4.12,4.12
        if detail==3 then front.bottom,side.bottom = -0.5,-0.5 end
        windows(front,h,4.12,top)
        windows(side,h,4.12,top,true)
    end
    if detail<3 then ground(k,b,h,scheme) end
    local deck = b.storeys[b.top].open and b.top
    if deck then Slab.draw(k,b,deck,0,top+0.18,0,w+0.46,0.39,d+0.46,slate)
    else k:box(0,top+0.195,0,w+0.46,0.39,d+0.46,slate) end
    if deck then
        Terrace.draw(k,b,color)
        Eaves.front(k,h,color)
    else roof(k,h,color) end
    if detail<3 then
        for n=1,b.top do Deck.draw(k,b,n,n==deck and (scheme.walls and color or scheme.base)) end
        if deck then Deck.heads(k,b,deck,color) end
        Slab.draw(k,b,1,0,4,0,w+0.24,0.2,d+0.24,scheme.trim)
        Portal.steps(k,b)
        g:wallUV(first,h.x,h.y,h.z,h.w,h.d)
    end
end

return Block
