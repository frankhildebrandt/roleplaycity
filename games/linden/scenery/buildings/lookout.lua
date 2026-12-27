local Materials = require("games.linden.scenery.materials")
local Lookout = require("games.linden.island.lookout")
local oak, pine = Materials.planks + 0x694633, Materials.planks + 0xb07c4d
local colors = {foot = Materials.concrete + 0x938776, leg = oak, post = oak, beam = oak, floor = pine, roof = oak}

-- Sloping rails follow the centre of each tread, with posts at both ends of a flight.
local function railing(k, x, y, z, w, h, d, climb)
    local length = math.sqrt(d*d + climb*climb)
    local pitch = -math.atan(climb / d)
    k:box(x, y + h/2 - 0.06, z, w, 0.12, length, oak, 0, pitch)
    if k.detail > 0 then return end
    k:box(x, y, z, w, 0.09, length, pine, 0, pitch)
    local count = math.ceil(math.max(w, d) / 1.4)
    for i = 0, count do
        local t = i/count - 0.5
        k:box(x + t*(w - 0.1), y + t*climb, z + t*(d - 0.1), 0.1, h, 0.1, oak)
    end
end

local function brace(k, x, y, z, w, h, d, climb)
    local dx, dz = w > d and w/2 or 0, d > w and d/2 or 0
    k:tube(x-dx, y-climb/2, z-dz, x+dx, y+climb/2, z+dz, h/2, h/2, 4, pine)
end

return function(k, b)
    Lookout.parts(b, function(kind, x, y, z, w, h, d, climb)
        if kind == "rail" then
            if k.detail <= 1 then railing(k, x, y, z, w, h, d, climb or 0) end
        elseif kind == "brace" then
            if k.detail <= 2 then brace(k, x, y, z, w, h, d, climb) end
        elseif kind == "ramp" then
            k:box(x, y, z, w, h, math.sqrt(d*d + climb*climb), oak, 0, -math.atan(climb/d))
        elseif kind == "tread" then
            k:box(x, y + (h-0.1)/2, z, w, 0.1, d, pine)
            k:box(x, y - 0.05, z, w - 0.06, h - 0.1, d, oak)
        else
            k:box(x, y, z, w, h, d, colors[kind])
        end
    end, k.detail > 0)
    k:spire(b.w, b.d, b.h * 0.92, b.h, 0x3a645b)
end
