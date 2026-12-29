local Frame = require("games.linden.scenery.city.frame")
local Mesh = require("games.linden.scenery.streets.mesh")
local Borders = require("games.linden.scenery.gardens.borders")
local Planting = require("games.linden.scenery.gardens.planting")
local Gardens = {}
local draw = {
    tree = Planting.tree, bed = Planting.bed, roses = Planting.border,
    hedge = require("games.linden.scenery.gardens.hedge"),
    fence = Borders.run, rail = Borders.run, wall = Borders.run, gate = Borders.gate,
    garage = require("games.linden.scenery.gardens.garage"),
}

function Gardens.draw(g, cell, detail)
    if not cell.gardens then return end
    local mesh = Mesh.new(g, cell, detail)
    for _, site in ipairs(cell.gardens) do
        local frame = Frame.new(g, cell, site, detail)
        draw[site.kind](frame, site, mesh.ground, mesh)
    end
end

return Gardens
