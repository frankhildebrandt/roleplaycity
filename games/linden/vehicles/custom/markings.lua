local Tiles = require("games.linden.vehicles.custom.tiles")
local Panel = require("games.linden.vehicles.custom.panel")
local Wraps = require("games.linden.vehicles.custom.wraps")
local lettering = require("games.linden.vehicles.custom.lettering")
local night, paper, sea, lime = 0x102435, 0xf9f6e8, 0x087d99, 0xdeef53
local amber, gold = 0xff8a30, 0xffcc3d

local function patrol(p)
    p:base(sea)
    p:bar(lime, 0,0.11,1,0.3)
    p:patch(paper, 0,0.48, 0.41,0.48, 0.535,0.883, 0,0.692)
    p:patch(paper, 0.45,0.48, 1,0.48, 1,0.692, 0.59,0.883)
end

local function taxi(p)
    Tiles.checks(p, gold, night)
end

local function trade(p)
    p:base(amber)
    local n = math.min(12, math.ceil(p.width/0.13))
    for i = 0, n-1 do
        p:bar(night, i/n,0,(i+0.37)/n,1,0.63/n)
    end
end

local labels = {
    [2] = {text = "POLIZEI", width = 0.775, fill = 0x12356a, ink = paper, edge = lime, trim = patrol},
    [3] = {text = "TAXI", width = 0.495, fill = gold, ink = night, edge = night, trim = taxi},
    [4] = {text = "WERKDIENST", width = 0.961, fill = night, ink = paper, edge = amber, trim = trade},
}

-- Reserve the centre for the job. A custom finish replaces the two end motifs only.
local function badge(g, spec, label, wrap, colour)
    local width = math.min(spec.stripeLength, label.width)
    local p = Panel.doors(g, spec, width)
    p:base(label.fill)
    lettering(p, label.text, label.ink, 0.755)
    for _, x in ipairs({0.009, 0.902}) do
        p:bar(label.edge, x,0.16,x+0.034,0.84,0.054)
    end
    local wing = (spec.stripeLength-width)/2
    if wing < 0.001 then return end
    for s = -1, 1, 2 do
        local strip = Panel.doors(g, spec, wing, s*(width+wing)/2)
        if wrap == 1 then label.trim(strip) else Wraps.draw(strip, wrap, colour) end
    end
end

return function(g, spec, level, wrap, service, colour)
    if wrap == 1 and service == 1 then return end
    if wrap > 1 and spec.decal then spec.decal(g, level, colour) end
    local label = labels[service]
    if level == 0 and label then return badge(g, spec, label, wrap, colour) end
    local p = Panel.doors(g, spec, spec.stripeLength)
    if level == 0 then return Wraps.draw(p, wrap, colour) end
    if level == 1 and label then
        p:bar(label.fill, 0,0,1,0.74)
        p:bar(label.edge, 0,0.74,1,1)
    else
        p:bar(label and label.fill or colour, 0,0,1,1)
    end
end
