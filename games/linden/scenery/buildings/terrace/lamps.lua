local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Store = require("games.linden.scenery.buildings.coastline.store")
local Materials = require("games.linden.scenery.materials")
local bevel = require("games.linden.scenery.city.bevel")
local Lamps = {}
local iron = 0x263839
local cast, enamel = Materials.iron + iron, Materials.lacquer + 0x294440
local brass, clips = Materials.lacquer + 0xb38548, Materials.iron + 0x82948f
local reach, arm = 0.96, 3.107
local quay = {y = 2.47, color = 0xffce8c, radius = 4.7, power = 0.72}
local shop = {y = 2.69, color = 0xffd294, radius = 5.45, power = 0.84}
local office = {y = 2.69, color = 0xd5e7ee, radius = 5.25, power = 0.75}

local function position(b, w, d)
    local business = b.style == "kontor" or b.style == "warehouse"
    return Store.entrance(b, w), d/2 + reach, business and office or shop
end

-- The thin mounting plate fits between the transom and the shop sign.
-- On the quay the arm bolts straight into the solid lintel.
local function bracket(k, detail, x, z, lamp)
    local neck = lamp.y+0.19
    if detail > 0 then
        k:box(x, arm, z-0.47, 0.068, 0.067, 1.01, iron)
        k:box(x, (arm+neck)/2, z, 0.057, arm-neck, 0.057, iron)
        return
    end
    local wall = z-reach
    local start = wall-0.015
    if lamp ~= quay then
        k:box(x, 3.1395, wall+0.108, 0.152, 0.019, 0.24, cast)
        start = wall+0.154
    end
    k:tube(x,arm,start, x,arm,z+0.029, 0.039,0.031,6,cast)
    k:tube(x,neck,z, x,arm,z, 0.055,0.024,6,lamp == office and cast or brass)
end

-- A folded steel hood covers the upper half of the tube. Two clips hold its ends.
local function strip(k, detail, x, y, z, glass)
    if detail > 0 then
        k:box(x, y+0.152, z, 0.711, 0.134, 0.324, iron)
        k:box(x, y+0.052, z, 0.596, 0.104, 0.228, glass)
        return
    end
    bevel(k, x,y+0.152,z, 0.711,0.134,0.324, cast,0.043,0.028)
    k:tube(x-0.3,y+0.1,z, x+0.3,y+0.1,z, 0.1,0.1,8,glass)
    for s = -1, 1, 2 do k:box(x+s*0.306, y+0.06, z, 0.04, 0.154, 0.267, clips) end
end

-- The cone disappears into the socket, leaving no need for a cap above the enamel.
local function fitting(k, detail, x, z, lamp)
    bracket(k, detail, x, z, lamp)
    local y, glass = lamp.y, 0x18000000 + lamp.color
    if lamp == office then return strip(k, detail, x, y, z, glass) end
    local sides = detail == 0 and 8 or 5
    k:tube(x,y,z, x,y+0.133,z, 0.106,0.193,sides,glass)
    k:tube(x,y+0.125,z, x,y+0.316,z, 0.279,0,sides,detail == 0 and enamel or iron)
    if detail == 0 then k:tube(x,y+0.114,z, x,y+0.143,z, 0.29,0.269,sides,brass) end
end

function Lamps.draw(k, p)
    fitting(k, k.detail, position(k.b, p.w, p.d))
end

-- Hang below the continuous awning used by the quay's simpler street fronts.
function Lamps.drawQuay(g, store, detail)
    if detail < 2 then fitting(g, detail, store.x, reach, quay) end
end

-- The light sits just below the glass, in the clear gap between the two awnings.
local function entrance(renderer, x, y, z, lamp, power)
    renderer:light(x, y+lamp.y-0.08, z, lamp.radius, lamp.color, lamp.power*power, lamp ~= quay)
end

-- Both the fitted café and the painted shops have two rows of three pendants.
function Lamps.quay(renderer, cell, power)
    local inside = 0.46 + 0.36*power*power*(3-2*power)
    for _, store in ipairs(cell.shops) do
        local x = store.door.x
        if power > 0 then entrance(renderer, x, 0, cell.z+reach, quay, power) end
        local y = store.fitted and 2.4 or 2.3
        local color = store.fitted and 0xfff6dc or 0xffdf8a
        for dx = -3.75, 3.75, 3.75 do
            renderer:light(x+dx, y, cell.z-2.85, 4, color, inside)
            renderer:light(x+dx, y, cell.z-6.85, 4, color, inside)
        end
    end
end

-- Each frontage has exactly one owning tile, even when its light falls across the next.
function Lamps.light(renderer, cell, power)
    if not cell.buildings or power <= 0 then return end
    for _, b in ipairs(cell.buildings) do
        if b.kind == "terrace" and b.name then
            local x, z, lamp = position(b, Frame.size(b))
            if b.yaw == 90 then x, z = Frame.place(x, z) end
            entrance(renderer, cell.x+b.x+b.facing*x, b.y, cell.z+b.z+b.facing*z, lamp, power)
        end
    end
end

return Lamps
