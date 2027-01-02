local Body = require("games.linden.vehicles.coachwork.body")
local Cabin = require("games.linden.vehicles.transit.bus.cabin")
local Cast = require("games.linden.vehicles.coachwork.cast")
local Display = require("games.linden.vehicles.transit.bus.display")
local Doors = require("games.linden.vehicles.transit.bus.doors")
local Flank = require("games.linden.vehicles.transit.bus.flank")
local Half = require("games.linden.vehicles.transit.bus.half")
local Light = require("games.linden.vehicles.transit.bus.light")
local Nose = require("games.linden.vehicles.transit.bus.nose")
local Rails = require("games.linden.vehicles.transit.bus.rails")
local Roof = require("games.linden.vehicles.transit.bus.roof")
local Saloon = require("games.linden.vehicles.transit.bus.saloon")
local Seats = require("games.linden.vehicles.transit.bus.seats")
local Tail = require("games.linden.vehicles.transit.bus.tail")
local far = require("games.linden.vehicles.transit.bus.far")
local mirrors = require("games.linden.vehicles.transit.bus.mirrors")
-- The island bus. Its entrances are on the right only, so each side is built on its own.
local bus = {
    name = "Dünensprung 86", category = "Linienbus", smooth = 34,
    halfWidth = 1.365, halfLength = 4.3, height = 3.04,
    axle = 2.18, track = 0.94, radius = 0.415,
    seatX = -0.63, seatY = 0.49, seatZ = -3.15,
    plateY = 0.4, plateRear = 0.43, third = {2.405,4.137,0.5,0.03},
    paint = 0x07828a, accent = 0xfaecd3,
    roofZ = -2.539, saloon = {{0,2.4,-0.7}, {0,2.45,2.5}},
    stripeX = 1.165, stripeY = 0.73, stripeZ = -0.75, stripeLength = 1.62,
    signs = {{0, 0.79, -4.212, 0.13}, {0.0, 1.345, 4.2, 0.075}},
    coach = require("games.linden.vehicles.transit.bus.shape"),
}
local casts, lit = {}, {}

-- Mounts of the lamps, the plates and the light bar follow the hull.
local function mount(s)
    local hull, shape = Body.hull(s), s.coach
    local function at(sign, x, y, out)
        local p = hull:at("wall", hull:across(sign, x), y, -out)
        return p[1], p[2], p[3]
    end
    local lamp, red, amber = shape.headlamp.units[1], shape.taillamp.red, shape.taillamp.amber
    s.lightX, s.lightY, s.lightZ = at(-1, lamp[1], lamp[2], 0)
    s.tailX, s.tailY, s.tailZ = at(1, (red[1]+red[3])/2, (red[2]+red[4])/2, 0.006)
    s.frontZ, s.rearZ = select(3, at(-1, 0, s.plateY, 0.006)), select(3, at(1, 0, s.plateRear, 0.006))
    s.roofY = hull:deck(0, s.roofZ)[2]
    local function turn(sign, field)
        local x, y, z = at(sign, (field[1]+field[3])/2, (field[2]+field[4])/2, 0)
        return {x, y, z, field[3]-field[1], field[4]-field[2]}
    end
    s.indicators = {turn(-1, {0.91,0.75,1.09,0.83}), turn(1, amber)}
end

local function sides(body)
    local s = body.shape
    Flank.build(Half.new(body, -1), bus.axle, s.panels.left, s.left)
    local right = Half.new(body, 1)
    Flank.build(right, bus.axle, s.panels.right, s.right)
    Doors.build(right)
end

local function shape(level)
    local cast = Cast.new()
    local body = Body.new(cast, bus, level, Cast.paint, Cast.roof)
    if level == 2 then
        far(body)
        return cast
    end
    mirrors(body)
    Nose.build(body)
    Tail.build(body)
    sides(body)
    Roof.build(body)
    Saloon.build(body)
    Seats.build(Half.new(body, 1))
    Rails.build(body)
    Cabin.build(body)
    return cast
end

-- The finished shape is kept, a new line or coat of paint changes only the boards and the colours. "saloon" switches the
-- lamps of the saloon on.
function bus.build(g, level, paint, accent, display, saloon)
    casts[level] = casts[level] or shape(level)
    if saloon then lit[level] = lit[level] or Light.on(casts[level]) end
    local cast = saloon and lit[level] or casts[level]
    cast:pour(g, paint or bus.paint, accent or bus.accent)
    Display.build(g, {hull = Body.hull(bus), shape = bus.coach}, level, display)
end

mount(bus)
return bus
