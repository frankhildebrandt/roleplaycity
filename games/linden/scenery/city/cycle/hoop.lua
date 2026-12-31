local Loft = require("games.linden.scenery.city.cycle.loft")
local Stamp = require("games.linden.scenery.city.cycle.stamp")
local M = require("games.linden.scenery.materials")
local cos, sin, pi = math.cos, math.sin, math.pi
local Hoop = {}
local dye = {
    tube = M.iron + 0x48585a, plate = M.iron + 0x86867a, bolt = M.lacquer + 0x9ca7a2, band = 0xd3c394,
    shackle = M.lacquer + 0x2a2e30, body = M.lacquer + 0xb6873b,
}

-- One bent tube in the local XY plane. More steps round its two upper corners.
local function bent(k, half, foot, top, radius, sides, steps)
    local path, bend = {-half,foot,0}, 0.15
    for corner = 0, 1 do
        for i = 0, steps do
            local a, n = (1-corner*0.5)*pi - i*pi/2/steps, #path
            path[n+1], path[n+2], path[n+3] = (corner*2-1)*(half-bend)+bend*cos(a), top-bend+bend*sin(a), 0
        end
    end
    local n = #path
    path[n+1], path[n+2], path[n+3] = half, foot, 0
    Loft.tube(k, path, radius, "tube", sides)
end

-- A flange holds each foot on the pavement, with two bolts where the hoop is not cast in.
local function anchors(k, half, radius, bolted)
    for s = -1, 1, 2 do
        local x = s*half
        Loft.tube(k, {x,-0.01,0, x,0.011,0}, radius+0.036, "plate", 8, "tip")
        for t = -1, bolted and 1 or -2, 2 do
            Loft.tube(k, {x,0.009,t*(radius+0.018), x,0.021,t*(radius+0.018)}, 0.009, "bolt", 6, "tip")
        end
    end
end

local function rack(k)
    bent(k, 0.58, -0.065, 0.848, 0.024, 8, 3)
    anchors(k, 0.58, 0.024)
end

-- The street rail has a lower bar for locks and pale bands that show its ends at night.
local function rail(k)
    bent(k, 0.58, -0.02, 1.018, 0.03, 10, 5)
    Loft.tube(k, {-0.58,0.617,0, 0.58,0.617,0}, 0.019, "tube", 8)
    anchors(k, 0.58, 0.03, true)
    for s = -1, 1, 2 do Loft.tube(k, {s*0.58,0.754,0, s*0.58,0.847,0}, 0.0315, "band", 10, true) end
end

-- The long shackle encloses the lower bar and the top tube of a bicycle 0.153 in front of it.
local function lock(k)
    local x, y, z, path = 0.05, 0.692, 0.0765, {}
    local function add(along, across)
        local n, q = #path, math.sqrt(0.5)
        path[n+1], path[n+2], path[n+3] = x, y+(along+across)*q, z+(along-across)*q
    end
    add(-0.165,-0.048)
    for i = 0, 6 do add(0.115+0.048*sin(i*pi/6), -0.048*cos(i*pi/6)) end
    add(-0.165,0.048)
    Loft.tube(k, path, 0.0075, "shackle", 6)
    path = {}
    add(-0.165,-0.073)
    add(-0.165,0.073)
    Loft.tube(k, path, 0.0165, "body", 8, true)
end

local racks = {[0] = Stamp.new(rack), Stamp.new(function(k) bent(k, 0.58, -0.065, 0.848, 0.026, 3, 1) end)}
local rails = {[0] = Stamp.new(rail), Stamp.new(function(k)
    bent(k, 0.58, -0.02, 1.018, 0.032, 4, 2)
    Loft.tube(k, {-0.58,0.617,0, 0.58,0.617,0}, 0.021, "tube", 3)
end)}
local security = Stamp.new(lock)

-- All hoops lie in the local XY plane, centred on their own frame.
function Hoop.rack(k)
    Loft.round(k, function() racks[k.detail]:draw(k, dye) end)
end

function Hoop.rail(k)
    Loft.round(k, function()
        rails[k.detail]:draw(k, dye)
        if k.detail == 0 then security:draw(k, dye) end
    end)
end

return Hoop
