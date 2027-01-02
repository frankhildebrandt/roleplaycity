local Mesh = require("tests.transit_mesh")
local Saloon = require("games.linden.vehicles.saloon")
local bus = require("games.linden.vehicles.transit").bus
local day, night = {sun = {0, 0.6, 0}}, {sun = {0, -0.4, 0}}

local function glowing(mesh)
    local count = 0
    for color in pairs(mesh.colors) do count = count + (math.floor(color / 0x1000000) == 1 and 1 or 0) end
    return count
end

-- The lamps follow the driver, the ignition and the sun, and change neither the shape nor the paint.
return function()
    assert(Saloon.lit({spec = bus, driver = 1}, night))
    assert(not Saloon.lit({spec = bus, driver = 1}, day), "Lit by day")
    assert(not Saloon.lit({spec = bus}, night) and not Saloon.lit({spec = bus, driver = 1, off = true}, night), "Lit without the ignition")
    assert(not Saloon.lit({spec = {}, driver = 1}, night) and not Saloon.lit({spec = bus, driver = 1}, nil))
    for level = 0, 2 do
        local dark, lit = Mesh.new(bus, level), Mesh.new(bus, level, nil, nil, nil, true)
        assert(dark.faces == lit.faces and lit.colors[bus.paint] and lit.colors[bus.accent])
        assert(glowing(lit) > glowing(dark), "The saloon stays dark")
        assert(glowing(Mesh.new(bus, level)) == glowing(dark), "The lit saloon leaked into the day")
    end
end
