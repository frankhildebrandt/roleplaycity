local Chassis = require("games.linden.vehicles.chassis")
local Interior = require("games.linden.vehicles.interior")
local Materials = require("games.linden.scenery.materials")
local Wheels = require("games.linden.vehicles.wheels")
local coachwork = require("games.linden.vehicles.coachwork")
local coats = Materials.palette(Materials.lacquer, {
    {0x168083, 0xf3e7c7}, {0xcc5032, 0xeee2be}, {0xeaa53d, 0x284651}, {0x415b9a, 0xd8ded2},
})

-- The island hatchback in one of its four factory finishes or in the colours of its owner.
return function(g, model, level, colour, contrast, custom)
    coachwork(g, Chassis, level, colour or coats[model][1], contrast or coats[model][2])
    if level < 2 then Interior.build(g, level == 0) end
    if level > 0 and not custom then Wheels.fixed(g, level == 2) end
end
