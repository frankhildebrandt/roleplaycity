package.path = "./?.lua;./?/init.lua;" .. package.path

local cycles = require("games.linden.vehicles.cycles")
local Probe = require("tests.cycles_probe")
local clearance = require("tests.cycles_clearance")
local types = {bike = "Fahrrad", scooter = "E-Scooter", moped = "Motorroller", motorbike = "Motorrad"}
local paint, accent = 0x608aba, 0xfdce01

local function close(a, b)
    assert(math.abs(a - b) < 1e-6, ("Expected %.4f, got %.4f"):format(b, a))
end

local function bounds(v, part, y, z)
    assert(part.width <= v.halfWidth, v.name .. " too wide")
    assert(part.low+y > 0 and part.high+y <= v.height, v.name .. " outside height limits")
    assert(part.front+z >= -v.halfLength and part.rear+z <= v.halfLength, v.name .. " too long")
end

local function wheel(v, level, front)
    local g = Probe.build(v.wheel, level, front)
    close(g.low, -v.radius)
    close(g.high, v.radius)
    close(g.front, -v.radius)
    close(g.rear, v.radius)
    assert(g.width > 0 and g.width < v.halfWidth)
    return g.faces
end

-- Check the platform with the crank at both dead centres, then at full fore/aft reach.
local function pedals(v, level)
    local crank = Probe.build(v.crank, level)
    local pedal = Probe.build(v.pedal, level)
    bounds(v, crank, v.crankY, v.crankZ)
    close(pedal.high, 0.012)
    assert(v.pedalX + pedal.width < v.halfWidth and v.pedalX - pedal.width < crank.width)
    assert(crank.high >= v.crankRadius and crank.low <= -v.crankRadius)
    for s = -1, 1, 2 do
        bounds(v, pedal, v.crankY+s*v.crankRadius, v.crankZ)
        bounds(v, pedal, v.crankY, v.crankZ+s*v.crankRadius)
    end
    return crank.faces + 2*pedal.faces
end

local function model(v, level)
    local body = Probe.build(v.build, level, paint, accent)
    local bar = Probe.build(v.handlebar, level, paint, accent)
    bounds(v, body, 0, 0)
    bounds(v, bar, v.handleY, v.handleZ)
    assert(bar.sweep <= v.halfWidth, v.name .. " turns outside the collision width")
    assert(body.colors[paint] and (level ~= 0 or body.colors[accent]))
    assert(bar.width > v.gripX and bar.high+v.handleY > v.gripY)
    assert(bar.low+v.handleY < v.radius and bar.rear+v.handleZ > v.gripZ)
    local count = body.faces + bar.faces + wheel(v, level, true) + wheel(v, level, false)
    return count + (v.crank and pedals(v, level) or 0)
end

for key, category in pairs(types) do
    local v = assert(cycles[key])
    assert(type(v.name) == "string" and v.name ~= "" and v.category == category and v.cycle)
    assert(v.track == 0 and v.seatX == 0 and v.lightX == 0 and v.tailX == 0)
    assert(type(v.paint) == "number" and type(v.accent) == "number" and v.paint ~= v.accent)
    assert(v.seatY > 0 and math.abs(v.seatZ) < v.axle)
    assert(v.radius < v.axle and v.axle+v.radius <= v.halfLength)
    close(v.handleZ, -v.axle)
    assert((key == "bike") == (v.crank ~= nil and v.pedal ~= nil))
    local head, tail = Probe.build(v.headlight), Probe.build(v.lights)
    bounds(v, head, v.handleY, v.handleZ)
    bounds(v, tail, 0, 0)
    close((head.low+head.high)/2 + v.handleY, v.lightY)
    close(head.rear+v.handleZ, v.lightZ)
    close((tail.low+tail.high)/2, v.tailY)
    assert(tail.front <= v.tailZ and tail.rear > v.tailZ)
    local near, mid, far = model(v, 0), model(v, 1), model(v, 2)
    print(("%s | LOD %d / %d / %d triangles"):format(v.name, near, mid, far))
    assert(mid < near/2 and far < mid/2)
    clearance(v)
end
print("PASS cycles | geometry, wheels, steering, pedals, lamps, paint and LODs")
