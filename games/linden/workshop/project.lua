local Document = require("games.linden.workshop.document")
local World = require("engine.world")
local Project = {}
Project.__index = Project
local titles = {
    seehaus = "Seehaus", stuhl = "Stuhl", bank = "Bank", kiefer = "Kiefer", pavillon = "Pavillon",
    cafe_linde = "Café · Ladenhülle", schild_linde = "Café · Schild Linde", markise = "Markise",
    ausleger = "Café · Ausleger", aufsteller = "Café · Aufsteller", speisekarte = "Speisekarte",
    bistrotisch = "Bistrotisch", bugholzstuhl = "Bugholzstuhl", pendelleuchte = "Pendelleuchte",
    tresenmodul = "Tresenmodul", bogenschrank = "Bogenschrank", tortenvitrine = "Tortenvitrine",
    bild_lindenkai = "Bild · Lindenkai", bild_silbersee = "Bild · Silbersee", wanduhr = "Wanduhr",
    kaffeemuehle = "Kaffeemühle", siebtraeger = "Siebträger", kasse = "Kasse", kaffeedose = "Kaffeedose",
    kaffeepaket = "Kaffeepaket", cappuccino = "Cappuccino", dessertteller = "Dessertteller",
    croissant = "Croissant", beerentarte = "Beerentarte", pflanzkuebel = "Pflanzkübel",
    zitrusbaum = "Zitrusbaum", blumenvase = "Blumenvase", tulpen = "Tulpen",
}

local function inventory(objects)
    for _, id in ipairs(storage.folders("assets/objects")) do
        if id:match("^[a-z][a-z0-9_]*$") and not objects.library[id]
           and overlay.file("assets/objects/" .. id .. "/manifest.lua") then
            objects:define(id, {})
        end
    end
    local items = {}
    for id, shape in pairs(objects.library) do
        if shape.levels then assert(overlay.file(shape.file), "Datei fehlt: " .. shape.file) end
        items[#items + 1] = {
            id = id, name = titles[id] or id, draft = not shape.levels,
            triangles = shape.levels and shape.levels[1].triangles or #shape.blocks * 12,
            colliders = #shape.colliders,
        }
    end
    table.sort(items, function(a, b) return a.name < b.name end)
    return items
end

-- Refresh only authoring modules. The active project remains usable after a failed reload.
function Project.load(layout, current, filename)
    local doc = Document.open(current and current.doc, filename)
    for module in pairs(package.loaded) do
        if module:match("^games%.linden%.placements") or module:match("^assets%.objects%.") then
            package.loaded[module] = nil
        end
    end
    local self = setmetatable({layout = layout, doc = doc, build = require("games.linden.placements")}, Project)
    self:rebuild()
    self.items = inventory(self.objects)
    return self
end

function Project:rebuild()
    local layout = self.layout
    local objects = self.build(self.doc.rows, self.objects and self.objects.library)
    self.world = World.new(layout.withObjects(objects))
    self.objects, self.origin = objects, objects:group({x = 0, z = 0})
    return self.world
end

return Project
