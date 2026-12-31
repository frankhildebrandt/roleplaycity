local Mesh = require("games.linden.scenery.streets.mesh")
local Paving = require("games.linden.scenery.streets.paving")
local markings = require("games.linden.scenery.streets.markings")
local Trees = require("games.linden.scenery.nature.trees")
local Iron = require("games.linden.scenery.streets.iron")
local Streets = {}

local function avenue(m, tree)
    Trees.broadleaf(m.g, tree.x - m.x, tree.y, tree.z - m.z, tree, m.detail)
    Iron.grille(m, tree)
end

local draw = {
    walk = Paving.walk, corner = Paving.corner, setts = Paving.setts,
    avenue = avenue,
    refuge = require("games.linden.scenery.streets.refuge").draw,
}

function Streets.draw(g, cell, detail)
    if not cell.streets then return end
    local mesh = Mesh.new(g, cell, detail)
    for _, item in ipairs(cell.streets) do draw[item.kind](mesh, item) end
    markings(mesh)
end

return Streets
