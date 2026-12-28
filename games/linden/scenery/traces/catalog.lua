local catalog = {}

local function group(name, module, wall)
    local models = require("games.linden.scenery.traces.models." .. module)
    for key, draw in pairs(models) do
        local id = "spur_" .. key
        assert(not catalog[id], "Duplicate trace " .. id)
        catalog[id] = {group = name, module = module, draw = draw, wall = wall}
    end
end

group("Fugen und Kanten", "joints")
group("Flecken", "spills")
group("Ausbesserungen", "repairs")
group("Zettel und Plakate", "posters", true)
group("Aufkleber und Patina", "patina", true)
group("Leergut", "returns")
group("Verpackungen", "wrappers")
group("Kaffeepause", "coffee")
group("Fundstücke", "lost")
group("Sperrmüll", "bulk")
group("Hinterhof", "yard")
group("Werkzeug", "tools")
group("Werkstatt", "garage")
group("Fracht", "cargo")
group("Tau und Netz", "rigging")
group("Fischerei", "fishery")
group("Küstengarten", "garden")
group("Balkon", "balcony")
group("Gartenarbeit", "gardening")
group("Strand", "beach")
group("Nach dem Auftritt", "live")
group("Sperrstunde", "lastcall")
group("Wandbilder und Beschläge", "ink", true)

return catalog
