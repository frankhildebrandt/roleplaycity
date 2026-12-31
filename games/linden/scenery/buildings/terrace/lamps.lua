local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Store = require("games.linden.scenery.buildings.coastline.store")
local Lamps = {}
local iron, brass = 0x263839, 0xb38548
local reach = 0.96
local quay = {y = 2.47, color = 0xffce8c, radius = 4.7, power = 0.72}
local shop = {y = 2.69, color = 0xffd294, radius = 5.45, power = 0.84}
local office = {y = 2.69, color = 0xd5e7ee, radius = 5.25, power = 0.75}

local function position(b, w, d)
    local business = b.style == "kontor" or b.style == "warehouse"
    return Store.entrance(b, w), d/2 + reach, business and office or shop
end

-- A hooded strip marks the counting houses. The shops have brass-rimmed enamel shades.
local function fitting(k, detail, x, z, lamp)
    local y, glass = lamp.y, 0x18000000 + lamp.color
    local stem = 3.107 - (y+0.19)
    k:box(x, 3.107, z-0.47, 0.068, 0.067, 1.01, iron)
    k:box(x, 3.107-stem/2, z, 0.057, stem, 0.057, iron)
    if detail == 0 then k:box(x, 3.078, z-0.706, 0.153, 0.14, 0.307, iron) end
    if lamp == office then
        k:box(x, y+0.152, z, 0.711, 0.134, 0.324, iron)
        k:box(x, y+0.052, z, 0.596, 0.104, 0.228, glass)
        if detail == 0 then
            for s = -1, 1, 2 do k:box(x+s*0.306, y+0.06, z, 0.04, 0.154, 0.267, 0x778686) end
        end
    else
        local sides = detail == 0 and 8 or 5
        k:tube(x,y,z, x,y+0.133,z, 0.106,0.193,sides,glass)
        k:tube(x,y+0.125,z, x,y+0.258,z, 0.279,0.084,sides,iron)
        if detail == 0 then k:tube(x,y+0.114,z, x,y+0.143,z, 0.29,0.269,sides,brass) end
    end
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
