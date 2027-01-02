local Retail = require("games.linden.klint.houses.retail")
local patches = require("games.linden.klint.houses.patches")
local ends = require("games.linden.klint.houses.ends")
local M = require("games.linden.scenery.materials")
local Shops = require("games.linden.klint.houses.shops")
local Rooms = require("games.linden.klint.window_rooms")
local slats = require("games.linden.klint.slats")
local Masonry = require("games.linden.klint.houses.masonry")
local Plan = require("games.linden.klint.houses.front.plan")
local Walls = require("games.linden.klint.houses.front.walls")
local Bays = require("games.linden.klint.houses.front.bays")
local Hall = require("games.linden.klint.houses.front.hall")
local Flank = require("games.linden.klint.houses.front.flank")
local Storefront = require("games.linden.klint.houses.front.storefront")
local spray = require("games.linden.klint.houses.front.spray")
local dress = require("games.linden.klint.houses.front.dress")
local iron, bronze = M.iron+0x383c3c, 0xb99660
local stone = M.exterior(M.concrete)+0x877b6b
local shutters = M.palette(M.iron,{0x67665a,0x505350,0x43504f,0x634438,0x797265})
local glass = M.glass+0x33444b

-- Goods doors face the kerb, with hit-and-miss ventilation and a salvaged lintel.
local function shutter(k, x, z, w, c)
    k:box(x, 1.68, z, k.detail==0 and w-0.16 or w, 3.36, 0.16, c)
    k:box(x, 3.45, z, w+0.38, 0.28, 0.48, iron)
    k:panel(x, 2.45, z+0.097, w-0.6, 0.34, glass)
    if k.detail > 0 then return end
    slats(k, x, z+0.08, 0, 3.31, w-0.16, c)
    for i = -2, 2 do k:panel(x+i*w/6, 2.45, z+0.12, 0.08, 0.38, iron) end
    for s = -1, 1, 2 do k:box(x+s*w/2, 1.67, z, 0.16, 3.34, 0.39, iron) end
end

local function portico(k, b, z)
    local w = 6.4
    k:box(0, 1.68, z, w, 3.36, 0.34, iron)
    k:panel(0, 1.77, z+0.19, w-0.56, 2.99, Rooms.tint(Rooms.plan(b,true),b.seed))
    for i = -2, 2 do
        k:box(i*(w-0.56)/4, 1.68, z+0.215, 0.076, 3.36, 0.09, bronze)
    end
    k:box(0, 2.61, z+0.2, w-0.08, 0.092, 0.14, bronze)
    k:box(0, 3.49, z+0.86, w+1.2, 0.28, 2.18, iron)
    k:box(0, 3.56, z+1.94, w+1.22, 0.062, 0.06, bronze)
    for s = -1, 1, 2 do
        k:box(s*0.18, 1.2, z+0.32, 0.053, 0.64, 0.09, bronze)
        k:box(s*w/3, 3.33, z+1, 1.04, 0.05, 0.12, 0x01ffd89a)
        k:box(s*(w/2+0.68), 2.38, z+0.04, 0.23, 1.22, 0.22, iron)
        k:box(s*(w/2+0.68), 2.38, z+0.17, 0.12, 0.89, 0.12, 0x01ffd89a)
    end
end

local function residential(k, z, rough)
    k:box(0, 1.46, z-0.08, 2.04, 3, 0.38, stone)
    k:panel(0, 1.33, z+0.13, 1.63, 2.66, iron)
    k:panel(0, 1.76, z+0.15, 1.4, 1.44, glass)
    k:box(0, 3.04, z+0.27, 2.65, 0.21, 1.16, rough and iron or stone)
    k:box(0, 2.92, z+0.32, 0.51, 0.085, 0.14, 0x01ffca83)
    if k.detail > 0 then return end
    k:box(0.65, 1.05, z+0.21, 0.052, 0.37, 0.07, bronze)
    k:box(1.37, 1.32, z, 0.36, 0.57, 0.16, iron)
    for i = -2, 2 do
        k:panel(1.34, 1.32+i*0.092, z+0.09, 0.2, 0.044, 0xafa38c)
        k:panel(i*0.24, 1.76, z+0.18, 0.036, 1.44, iron)
    end
end

local function streetBay(k, x, z, w, rough, tint)
    k:panel(x, 1.91, z, w, 2.09, iron)
    k:panel(x, 1.91, z+0.042, w-0.21, 1.89, tint)
    k:panel(x, 2.38, z+0.077, w, 0.08, iron)
    k:panel(x, 1.91, z+0.077, 0.079, 2.09, iron)
    if k.detail > 0 then return end
    k:box(x, 0.83, z, w+0.24, 0.156, 0.46, stone)
    if not rough then return end
    for i = -3, 3 do k:box(x+i*w/7, 1.84, z+0.17, 0.041, 2, 0.043, iron) end
    k:box(x, 2.81, z+0.17, w, 0.058, 0.068, iron)
end

-- A window of the old row. Houses with many of them differ in their grilles.
local function window(k,b,u,z,plan)
    local tint = plan.rooms and Rooms.tint(plan.rooms,b.seed+u.side*u.index) or glass
    streetBay(k,u.x,z,u.w-0.71,plan.rough,tint)
end

local function bay(k,b,u,z,plan)
    if u.kind=="shop" then return Storefront.draw(k,u,z) end
    if u.kind=="window" then return window(k,b,u,z,plan) end
    if u.kind=="garage" then return shutter(k,u.x,z,u.w-0.53,M.iron+0x574b3e) end
    if u.kind=="hall" then return Hall.draw(k,u,z,plan.trim,plan.grand) end
    u.rooms,u.key = plan.rooms,b.seed+(u.side or 1)*(u.index or 1)
    Bays[u.kind](k,u.x,z,u.w-(plan.grand and 0.44 or 0.71),u,plan.trim)
end

-- The goods door in the middle. The studios paint theirs themselves.
local function loading(k,b,z)
    local color = shutters[b.seed%#shutters+1]
    shutter(k,0,z,5.6,color)
    if k.detail<2 and b.style~="loft" then spray(k,0,z+0.108,0,2.3,5,color,b.seed) end
end

local function entrance(k,b,z,plan)
    if b.store then Retail.draw(k,b)
    elseif b.shop then Shops.draw(k,b)
    elseif plan.grand then portico(k,b,z)
    elseif plan.loading then loading(k,b,z)
    else residential(k,z,plan.rough) end
end

-- The corner posts stand beside the downpipe and share its color.
local function posts(k,b,z)
    local color = Masonry.scheme(b).drain or iron
    for s = -1, 1, 2 do k:box(s*(b.w/2-0.54), 2.04, z-0.05, 0.13, 4.12, 0.13, color) end
end

return function(k, b)
    local z = b.d/2
    local plan = Plan.of(b)
    plan.rough,plan.grand = b.style=="tenement" or b.style=="estate",Plan.grand(b)
    plan.rooms,plan.trim = not b.store and Rooms.plan(b,true) or nil,Masonry.scheme(b).trim
    ends(k,b,plan.bays)
    patches(k,b,plan.count,plan.rough,Plan.covers(plan,b))
    entrance(k,b,z,plan)
    for _,u in ipairs(plan.units) do bay(k,b,u,z,plan) end
    posts(k,b,z)
    Flank.draw(k,b,plan,bay)
    if b.store then return end
    Walls.base(k,b,plan)
    dress(k,b,plan)
end
